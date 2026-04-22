class BookModel {
  final String id;
  final String title;
  final String author;
  final String isbn;
  final int quantity;
  final int issuedCount;
  final DateTime createdAt;
  final DateTime updatedAt;

  BookModel({
    required this.id,
    required this.title,
    required this.author,
    required this.isbn,
    required this.quantity,
    this.issuedCount = 0,
    required this.createdAt,
    required this.updatedAt,
  });

  bool get isAvailable => (quantity - issuedCount) > 0;
  int get availableCount => quantity - issuedCount;

  BookModel copyWith({
    String? id, String? title, String? author, String? isbn,
    int? quantity, int? issuedCount, DateTime? createdAt, DateTime? updatedAt,
  }) => BookModel(
    id: id ?? this.id, title: title ?? this.title,
    author: author ?? this.author, isbn: isbn ?? this.isbn,
    quantity: quantity ?? this.quantity, issuedCount: issuedCount ?? this.issuedCount,
    createdAt: createdAt ?? this.createdAt, updatedAt: updatedAt ?? this.updatedAt,
  );

  Map<String, dynamic> toJson() => {
    'id': id, 'title': title, 'author': author, 'isbn': isbn,
    'quantity': quantity, 'issuedCount': issuedCount,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
  };

  factory BookModel.fromJson(Map<String, dynamic> j) => BookModel(
    id: j['id'] as String, title: j['title'] as String,
    author: j['author'] as String, isbn: j['isbn'] as String,
    quantity: j['quantity'] as int,
    issuedCount: (j['issuedCount'] as int?) ?? 0,
    createdAt: DateTime.parse(j['createdAt'] as String),
    updatedAt: DateTime.parse(j['updatedAt'] as String),
  );
}
