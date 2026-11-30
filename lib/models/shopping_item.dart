/// Satu item pada daftar belanja.
///
/// Item dapat berasal dari bahan sebuah resep ([mealId] dan [mealName] terisi)
/// atau ditambahkan manual oleh pengguna (keduanya null).
class ShoppingItem {
  final String id;
  final String name;
  final String measure;
  final String? mealId;
  final String? mealName;
  final bool bought;

  const ShoppingItem({
    required this.id,
    required this.name,
    this.measure = '',
    this.mealId,
    this.mealName,
    this.bought = false,
  });

  ShoppingItem copyWith({bool? bought}) {
    return ShoppingItem(
      id: id,
      name: name,
      measure: measure,
      mealId: mealId,
      mealName: mealName,
      bought: bought ?? this.bought,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'measure': measure,
        'mealId': mealId,
        'mealName': mealName,
        'bought': bought,
      };

  factory ShoppingItem.fromJson(Map<String, dynamic> json) {
    return ShoppingItem(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      measure: (json['measure'] ?? '').toString(),
      mealId: json['mealId'] as String?,
      mealName: json['mealName'] as String?,
      bought: json['bought'] == true,
    );
  }
}
