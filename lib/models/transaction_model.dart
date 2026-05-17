enum TransactionType { income, expense }

class Category {
  final String name;
  final String icon;
  final int color;

  const Category(this.name, this.icon, this.color);

  Map<String, dynamic> toJson() => {'name': name, 'icon': icon, 'color': color};
  factory Category.fromJson(Map<String, dynamic> json) =>
      Category(json['name'], json['icon'], json['color']);
}

class Transaction {
  final String id;
  final double amount;
  final TransactionType type;
  final Category category;
  final String note;
  final DateTime date;

  Transaction({
    required this.id,
    required this.amount,
    required this.type,
    required this.category,
    required this.note,
    required this.date,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'amount': amount,
        'type': type.index,
        'category': category.toJson(),
        'note': note,
        'date': date.toIso8601String(),
      };

  factory Transaction.fromJson(Map<String, dynamic> json) => Transaction(
        id: json['id'],
        amount: (json['amount'] as num).toDouble(),
        type: TransactionType.values[json['type']],
        category: Category.fromJson(json['category']),
        note: json['note'] ?? '',
        date: DateTime.parse(json['date']),
      );
}

const List<Category> defaultCategories = [
  Category('餐饮', 'restaurant', 0xFFE91E63),
  Category('交通', 'directions_car', 0xFF2196F3),
  Category('购物', 'shopping_bag', 0xFFFF9800),
  Category('住房', 'home', 0xFF795548),
  Category('娱乐', 'sports_esports', 0xFF9C27B0),
  Category('医疗', 'local_hospital', 0xFF4CAF50),
  Category('教育', 'school', 0xFF00BCD4),
  Category('其他', 'more_horiz', 0xFF607D8B),
];
