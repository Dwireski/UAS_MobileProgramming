import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';

import '../theme/app_theme.dart';

/// Kurva pegas berbasis simulasi fisika [SpringSimulation] untuk gerakan
/// editorial yang responsif tanpa pantulan berlebihan.
class SpringCurve extends Curve {
  const SpringCurve({
    required this.description,
    this.durationSeconds = 0.36,
  }) : assert(durationSeconds > 0);

  final SpringDescription description;
  final double durationSeconds;

  @override
  double transformInternal(double t) {
    final simulation = SpringSimulation(description, 0.0, 1.0, 0.0);
    final endValue = simulation.x(durationSeconds);
    if (endValue == 0) return t;
    return simulation.x(t * durationSeconds) / endValue;
  }
}

/// Konstanta kurva dan parameter pegas terpusat untuk dial `MOTION 1`.
abstract final class CulinaryMotion {
  /// Pegas taktil dengan sedikit ayunan halus (~2.6%) untuk skala tombol & ikon.
  static const SpringDescription tactileSpring = SpringDescription(
    mass: 1.0,
    stiffness: 420,
    damping: 31,
  );

  /// Pegas teredam kritis (tanpa overshoot) untuk segmen, ukuran, dan tata letak.
  static const SpringDescription segmentSpring = SpringDescription(
    mass: 1.0,
    stiffness: 460,
    damping: 43,
  );

  static const Tolerance scaleTolerance = Tolerance(
    distance: 0.001,
    velocity: 0.01,
  );

  static const Curve tactileCurve = SpringCurve(
    description: tactileSpring,
    durationSeconds: 0.42,
  );

  static const Curve segmentCurve = SpringCurve(
    description: segmentSpring,
    durationSeconds: 0.36,
  );
}

/// Transisi rute halus (fade + sedikit geser vertikal) agar animasi [Hero]
/// selaras dengan gaya Warm Culinary Editorial dan menghormati pengaturan
/// pengurangan gerak perangkat.
class EditorialPageRoute<T> extends PageRouteBuilder<T> {
  EditorialPageRoute({required WidgetBuilder builder})
      : super(
          transitionDuration: const Duration(milliseconds: 280),
          reverseTransitionDuration: const Duration(milliseconds: 220),
          pageBuilder: (context, animation, secondaryAnimation) =>
              builder(context),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            if (MediaQuery.disableAnimationsOf(context)) {
              return child;
            }
            final curved = CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
              reverseCurve: Curves.easeInCubic,
            );
            return FadeTransition(
              opacity: curved,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 0.025),
                  end: Offset.zero,
                ).animate(curved),
                child: child,
              ),
            );
          },
        );
}

/// Pembungkus [Hero] untuk foto hidangan yang menginterpolasi [borderRadius]
/// secara halus saat berpindah rute dan menghormati pengurangan gerak.
class MealHero extends StatelessWidget {
  const MealHero({
    super.key,
    required this.tag,
    required this.borderRadius,
    required this.child,
  });

  final String? tag;
  final BorderRadius borderRadius;
  final Widget child;

  static _HeroClipFrame? _extractClip(BuildContext heroContext) {
    final widget = heroContext.widget;
    if (widget is Hero && widget.child is _HeroClipFrame) {
      return widget.child as _HeroClipFrame;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final framed = _HeroClipFrame(borderRadius: borderRadius, child: child);
    final heroTag = tag;
    if (heroTag == null) return framed;

    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return HeroMode(
      enabled: !reduceMotion,
      child: Hero(
        tag: heroTag,
        curve: Curves.easeOutCubic,
        createRectTween: (begin, end) =>
            MaterialRectArcTween(begin: begin, end: end),
        flightShuttleBuilder: (
          flightContext,
          animation,
          flightDirection,
          fromHeroContext,
          toHeroContext,
        ) {
          final fromClip = _extractClip(fromHeroContext);
          final toClip = _extractClip(toHeroContext);
          final fromRadius = fromClip?.borderRadius ?? borderRadius;
          final toRadius = toClip?.borderRadius ?? borderRadius;
          final bottomRadius = flightDirection == HeroFlightDirection.push
              ? fromRadius
              : toRadius;
          final topRadius = flightDirection == HeroFlightDirection.push
              ? toRadius
              : fromRadius;
          final shuttleChild = (toClip ?? fromClip)?.child ?? child;

          return AnimatedBuilder(
            animation: animation,
            builder: (context, _) {
              final radius = BorderRadius.lerp(
                    bottomRadius,
                    topRadius,
                    animation.value.clamp(0.0, 1.0),
                  ) ??
                  borderRadius;
              return ClipRRect(
                borderRadius: radius,
                child: shuttleChild,
              );
            },
          );
        },
        child: framed,
      ),
    );
  }
}

class _HeroClipFrame extends StatelessWidget {
  const _HeroClipFrame({required this.borderRadius, required this.child});

  final BorderRadius borderRadius;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(borderRadius: borderRadius, child: child);
  }
}

/// Efek tekan taktil dengan pelepasan pegas halus tanpa mengganggu arena gestur
/// [InkWell] atau pengguliran daftar.
class PressableScale extends StatefulWidget {
  const PressableScale({
    super.key,
    required this.child,
    this.pressedScale = 0.97,
    this.duration = const Duration(milliseconds: 110),
  });

  final Widget child;
  final double pressedScale;
  final Duration duration;

  @override
  State<PressableScale> createState() => _PressableScaleState();
}

class _PressableScaleState extends State<PressableScale>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _pressed = false;
  Offset? _downPos;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController.unbounded(vsync: this, value: 1.0);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _pressed = false;
      _downPos = null;
      _controller.value = 1.0;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _press() {
    if (_pressed) return;
    _pressed = true;
    _controller.animateTo(
      widget.pressedScale,
      duration: widget.duration,
      curve: Curves.easeOutCubic,
    );
  }

  void _release() {
    if (!_pressed && _controller.value == 1.0) return;
    _pressed = false;
    _controller.animateWith(
      SpringSimulation(
        CulinaryMotion.tactileSpring,
        _controller.value,
        1.0,
        0.0,
        tolerance: CulinaryMotion.scaleTolerance,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) {
      return widget.child;
    }
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (event) {
        _downPos = event.position;
        _press();
      },
      onPointerMove: (event) {
        final start = _downPos;
        if (start != null && (event.position - start).distance > 12) {
          _release();
        }
      },
      onPointerUp: (_) {
        _downPos = null;
        _release();
      },
      onPointerCancel: (_) {
        _downPos = null;
        _release();
      },
      child: ScaleTransition(
        scale: _controller,
        child: widget.child,
      ),
    );
  }
}

/// Teks counter atau angka preset yang bergulir vertikal searah perubahan
/// [value], dan langsung menampilkan nilai akhir saat pengurangan gerak aktif.
class RollingNumber extends StatefulWidget {
  const RollingNumber({
    super.key,
    required this.value,
    required this.text,
    this.style,
    this.textAlign,
    this.alignment = Alignment.center,
    this.duration = const Duration(milliseconds: 190),
  });

  final int value;
  final String text;
  final TextStyle? style;
  final TextAlign? textAlign;
  final AlignmentGeometry alignment;
  final Duration duration;

  @override
  State<RollingNumber> createState() => _RollingNumberState();
}

class _RollingNumberState extends State<RollingNumber> {
  int _direction = 1;

  @override
  void didUpdateWidget(covariant RollingNumber oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != oldWidget.value) {
      _direction = widget.value >= oldWidget.value ? 1 : -1;
    }
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final baseStyle = widget.style ?? DefaultTextStyle.of(context).style;
    final features = <FontFeature>[
      ...?baseStyle.fontFeatures,
      const FontFeature.tabularFigures(),
    ];
    final effectiveStyle = baseStyle.copyWith(fontFeatures: features);

    return ClipRect(
      child: AnimatedSwitcher(
        duration: reduceMotion ? Duration.zero : widget.duration,
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        layoutBuilder: (currentChild, previousChildren) => Stack(
          alignment: widget.alignment,
          children: [
            ...previousChildren,
            if (currentChild != null) currentChild,
          ],
        ),
        transitionBuilder: (child, animation) {
          if (reduceMotion) return child;
          final isIncoming = child.key == ValueKey<int>(widget.value);
          final beginOffset = isIncoming
              ? Offset(0, _direction * 0.55)
              : Offset(0, -_direction * 0.55);
          return SlideTransition(
            position: Tween<Offset>(
              begin: beginOffset,
              end: Offset.zero,
            ).animate(animation),
            child: FadeTransition(opacity: animation, child: child),
          );
        },
        child: Text(
          widget.text,
          key: ValueKey<int>(widget.value),
          textAlign: widget.textAlign,
          style: effectiveStyle,
        ),
      ),
    );
  }
}

/// Pembungkus [AnimatedSize] yang memakai kurva pegas teredam dan otomatis
/// menonaktifkan transisi saat pengurangan gerak aktif.
class EditorialAnimatedSize extends StatelessWidget {
  const EditorialAnimatedSize({
    super.key,
    required this.child,
    this.duration = const Duration(milliseconds: 220),
    this.alignment = Alignment.topCenter,
  });

  final Widget child;
  final Duration duration;
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return AnimatedSize(
      duration: reduceMotion ? Duration.zero : duration,
      curve: CulinaryMotion.segmentCurve,
      alignment: alignment,
      clipBehavior: Clip.hardEdge,
      child: child,
    );
  }
}

/// Pembungkus [AnimatedSwitcher] dengan perataan atas agar pergantian konten
/// dengan tinggi berbeda tidak melompat ke tengah.
class EditorialSwitcher extends StatelessWidget {
  const EditorialSwitcher({
    super.key,
    required this.child,
    this.duration = const Duration(milliseconds: 220),
    this.alignment = Alignment.topCenter,
  });

  final Widget child;
  final Duration duration;
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return AnimatedSwitcher(
      duration: reduceMotion ? Duration.zero : duration,
      switchInCurve: CulinaryMotion.segmentCurve,
      switchOutCurve: Curves.easeInCubic,
      layoutBuilder: (currentChild, previousChildren) => Stack(
        alignment: alignment,
        children: [
          ...previousChildren,
          if (currentChild != null) currentChild,
        ],
      ),
      child: child,
    );
  }
}

/// Tombol favorit bulat dengan area sentuh minimal 44x44px dan umpan balik haptik.
class AnimatedFavoriteButton extends StatelessWidget {
  const AnimatedFavoriteButton({
    super.key,
    required this.isFavorite,
    required this.onTap,
    this.iconSize = 18,
    this.padding = 7,
    this.elevation = 1,
    this.backgroundAlpha = 0.92,
  });

  final bool isFavorite;
  final VoidCallback onTap;
  final double iconSize;
  final double padding;
  final double elevation;
  final double backgroundAlpha;

  @override
  Widget build(BuildContext context) {
    final c = context.culinary;
    final scheme = Theme.of(context).colorScheme;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final label = isFavorite ? 'Hapus dari favorit' : 'Simpan ke favorit';

    return Semantics(
      button: true,
      toggled: isFavorite,
      label: label,
      child: Tooltip(
        message: label,
        child: PressableScale(
          pressedScale: 0.9,
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: () {
              HapticFeedback.lightImpact();
              onTap();
            },
            child: ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
              child: Center(
                child: Material(
                  color: c.card.withValues(alpha: backgroundAlpha),
                  shape: CircleBorder(
                    side: BorderSide(color: c.border.withValues(alpha: 0.8)),
                  ),
                  elevation: elevation,
                  child: Padding(
                    padding: EdgeInsets.all(padding),
                    child: AnimatedSwitcher(
                      duration: reduceMotion
                          ? Duration.zero
                          : const Duration(milliseconds: 260),
                      switchInCurve: CulinaryMotion.tactileCurve,
                      switchOutCurve: Curves.easeIn,
                      transitionBuilder: (child, anim) => ScaleTransition(
                        scale: anim,
                        child: child,
                      ),
                      child: Icon(
                        isFavorite
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                        key: ValueKey<bool>(isFavorite),
                        size: iconSize,
                        color: isFavorite ? scheme.error : c.textPrimary,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Kotak shimmer bernuansa krem hangat untuk status memuat gambar atau konten.
class ShimmerBox extends StatefulWidget {
  const ShimmerBox({
    super.key,
    this.width,
    this.height,
    this.borderRadius = 0,
  });

  final double? width;
  final double? height;
  final double borderRadius;

  @override
  State<ShimmerBox> createState() => _ShimmerBoxState();
}

class _ShimmerBoxState extends State<ShimmerBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1350),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.culinary;
    if (MediaQuery.disableAnimationsOf(context)) {
      return Container(
        width: widget.width,
        height: widget.height,
        decoration: BoxDecoration(
          color: c.surfaceContainer,
          borderRadius: BorderRadius.circular(widget.borderRadius),
        ),
      );
    }

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final shift = _controller.value * 2 - 1;
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.borderRadius),
            gradient: LinearGradient(
              begin: Alignment(-1.2 + shift, -0.2),
              end: Alignment(0.4 + shift, 0.2),
              colors: [
                c.surfaceContainer,
                c.surfaceLow,
                c.surfaceContainer,
              ],
            ),
          ),
        );
      },
    );
  }
}
