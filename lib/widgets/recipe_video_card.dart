import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

import '../theme/app_theme.dart';
import 'meal_image.dart';
import 'motion_widgets.dart';

/// Mengekstrak ID video YouTube (11 karakter) dari berbagai format URL
/// (`watch?v=...`, `youtu.be/...`, `/embed/...`, `/shorts/...`).
String? extractYoutubeVideoId(String rawUrl) {
  final trimmed = rawUrl.trim();
  if (trimmed.isEmpty) return null;
  final uri = Uri.tryParse(trimmed);
  if (uri == null) return null;

  final host = uri.host.toLowerCase();
  String? candidate;
  if (host.contains('youtu.be')) {
    candidate = uri.pathSegments.isNotEmpty ? uri.pathSegments.first : null;
  } else if (host.contains('youtube.com') ||
      host.contains('youtube-nocookie.com')) {
    if (uri.queryParameters['v'] != null) {
      candidate = uri.queryParameters['v'];
    } else if (uri.pathSegments.length >= 2 &&
        (uri.pathSegments.first == 'embed' ||
            uri.pathSegments.first == 'shorts' ||
            uri.pathSegments.first == 'live')) {
      candidate = uri.pathSegments[1];
    }
  }

  if (candidate == null) return null;
  final clean = candidate.trim();
  if (RegExp(r'^[a-zA-Z0-9_-]{11}$').hasMatch(clean)) {
    return clean;
  }
  return null;
}

/// Kartu Video Tutorial Hybrid (Tap-to-Play di dalam app + cadangan buka di YouTube).
///
/// Menampilkan thumbnail video terlebih dahulu agar halaman detail tetap ringan;
/// [YoutubePlayerController] hanya dibuat saat pengguna menekan tombol putar.
class RecipeVideoCard extends StatefulWidget {
  const RecipeVideoCard({super.key, required this.youtubeUrl});

  final String youtubeUrl;

  @override
  State<RecipeVideoCard> createState() => _RecipeVideoCardState();
}

class _RecipeVideoCardState extends State<RecipeVideoCard> {
  YoutubePlayerController? _controller;
  StreamSubscription<YoutubePlayerValue>? _subscription;
  YoutubeError _playerError = YoutubeError.none;
  bool _isPlayingInApp = false;

  String? get _videoId => extractYoutubeVideoId(widget.youtubeUrl);

  bool get _supportsInAppPlayer {
    if (kIsWeb) return true;
    return defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.macOS;
  }

  @override
  void didUpdateWidget(covariant RecipeVideoCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.youtubeUrl != widget.youtubeUrl) {
      _disposeController();
      _isPlayingInApp = false;
      _playerError = YoutubeError.none;
    }
  }

  @override
  void dispose() {
    _disposeController();
    super.dispose();
  }

  void _disposeController() {
    _subscription?.cancel();
    _subscription = null;
    _controller?.close();
    _controller = null;
  }

  void _startInAppPlayer() {
    final id = _videoId;
    if (id == null) {
      _openExternalYoutube();
      return;
    }
    if (!_supportsInAppPlayer) {
      _openExternalYoutube();
      return;
    }

    HapticFeedback.lightImpact();
    _disposeController();
    final controller = YoutubePlayerController.fromVideoId(
      videoId: id,
      autoPlay: true,
      params: const YoutubePlayerParams(
        showControls: true,
        showFullscreenButton: true,
        strictRelatedVideos: true,
      ),
    );
    _subscription = controller.stream.listen((value) {
      if (!mounted) return;
      if (value.error != _playerError) {
        setState(() => _playerError = value.error);
      }
    });
    setState(() {
      _controller = controller;
      _playerError = YoutubeError.none;
      _isPlayingInApp = true;
    });
  }

  void _stopInAppPlayer() {
    HapticFeedback.selectionClick();
    _disposeController();
    setState(() {
      _isPlayingInApp = false;
      _playerError = YoutubeError.none;
    });
  }

  Future<void> _openExternalYoutube() async {
    HapticFeedback.selectionClick();
    final uri = Uri.tryParse(widget.youtubeUrl.trim());
    if (uri == null) return;
    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!launched && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tidak dapat membuka aplikasi YouTube.')),
      );
    }
  }

  Future<void> _copyLink() async {
    await Clipboard.setData(ClipboardData(text: widget.youtubeUrl));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Tautan video disalin.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.culinary;
    final theme = Theme.of(context);
    final videoId = _videoId;
    final hasEmbedError = _playerError != YoutubeError.none;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return Container(
      decoration: BoxDecoration(
        color: c.surfaceLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: c.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 10, 10),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: c.blushTint,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.play_circle_fill_rounded,
                    color: c.terracotta,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Video Tutorial',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        _isPlayingInApp
                            ? 'Memutar di dalam aplikasi'
                            : 'Ketuk untuk memutar langsung atau buka di YouTube',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: c.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                if (_isPlayingInApp)
                  IconButton(
                    tooltip: 'Tutup pemutar',
                    icon: Icon(Icons.close_rounded, color: c.textSecondary),
                    onPressed: _stopInAppPlayer,
                  )
                else
                  IconButton(
                    tooltip: 'Salin tautan',
                    icon: Icon(Icons.copy_rounded, color: c.terracotta),
                    onPressed: _copyLink,
                  ),
              ],
            ),
          ),
          if (videoId != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: AnimatedSwitcher(
                  duration: reduceMotion
                      ? Duration.zero
                      : const Duration(milliseconds: 220),
                  child: _isPlayingInApp && _controller != null
                      ? YoutubePlayer(
                          key: ValueKey('yt-player-$videoId'),
                          controller: _controller!,
                          aspectRatio: 16 / 9,
                          enableFullScreenOnVerticalDrag: false,
                        )
                      : _VideoPreviewPoster(
                          key: ValueKey('yt-preview-$videoId'),
                          videoId: videoId,
                          onPlayTap: _startInAppPlayer,
                          supportsInApp: _supportsInAppPlayer,
                        ),
                ),
              ),
            ),
          EditorialAnimatedSize(
            child: hasEmbedError
                ? Padding(
                    padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: c.blushTint,
                        borderRadius: BorderRadius.circular(12),
                        border:
                            Border.all(color: c.terracotta.withValues(alpha: 0.3)),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.info_outline_rounded,
                            size: 18,
                            color: c.onBlushTint,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Video ini tidak mendukung pemutaran embed. Gunakan tombol "Buka di YouTube" di bawah.',
                              style: TextStyle(
                                fontSize: 12,
                                color: c.onBlushTint,
                                height: 1.35,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : const SizedBox.shrink(),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
            child: EditorialAnimatedSize(
              child: Row(
                children: [
                  if (videoId != null &&
                      _supportsInAppPlayer &&
                      !_isPlayingInApp) ...[
                    Expanded(
                      child: PressableScale(
                        child: FilledButton.icon(
                          onPressed: _startInAppPlayer,
                          icon: const Icon(Icons.play_arrow_rounded, size: 18),
                          label: const Text('Putar di App'),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                  Expanded(
                    child: PressableScale(
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          backgroundColor:
                              hasEmbedError ? c.terracotta : c.card,
                          foregroundColor:
                              hasEmbedError ? c.onTerracotta : c.textPrimary,
                          side: BorderSide(
                            color: hasEmbedError ? c.terracotta : c.border,
                          ),
                        ),
                        onPressed: _openExternalYoutube,
                        icon: const Icon(Icons.open_in_new_rounded, size: 17),
                        label: const Text('Buka di YouTube'),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _VideoPreviewPoster extends StatelessWidget {
  const _VideoPreviewPoster({
    super.key,
    required this.videoId,
    required this.onPlayTap,
    required this.supportsInApp,
  });

  final String videoId;
  final VoidCallback onPlayTap;
  final bool supportsInApp;

  @override
  Widget build(BuildContext context) {
    final c = context.culinary;
    final thumbnailUrl = 'https://img.youtube.com/vi/$videoId/hqdefault.jpg';

    return PressableScale(
      child: AspectRatio(
        aspectRatio: 16 / 9,
        child: Material(
          color: c.surfaceContainer,
          child: InkWell(
            onTap: onPlayTap,
            child: Stack(
              fit: StackFit.expand,
              children: [
                MealImage(url: thumbnailUrl),
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black.withValues(alpha: 0.12),
                        Colors.black.withValues(alpha: 0.5),
                      ],
                    ),
                  ),
                ),
                Center(
                  child: Semantics(
                    button: true,
                    label: supportsInApp
                        ? 'Putar video tutorial di aplikasi'
                        : 'Buka video tutorial di YouTube',
                    child: Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: c.terracotta.withValues(alpha: 0.96),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.28),
                            blurRadius: 16,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Icon(
                        Icons.play_arrow_rounded,
                        color: c.onTerracotta,
                        size: 34,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 10,
                  bottom: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.72),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.smart_display_rounded,
                          size: 14,
                          color: Colors.white,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          supportsInApp
                              ? 'Ketuk untuk putar'
                              : 'Buka di YouTube',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
