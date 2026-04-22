class UserModel {
  final String id;
  final String name;
  final String email;
  final String passwordHash;
  final DateTime createdAt;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.passwordHash,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
    'id': id, 'name': name, 'email': email,
    'passwordHash': passwordHash,
    'createdAt': createdAt.toIso8601String(),
  };

  factory UserModel.fromJson(Map<String, dynamic> j) => UserModel(
    id: j['id'] as String, name: j['name'] as String,
    email: j['email'] as String,
    passwordHash: (j['passwordHash'] as String?) ?? '',
    createdAt: DateTime.parse(j['createdAt'] as String),
  );
}
