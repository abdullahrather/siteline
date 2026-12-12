/// The signed-in person, as the server describes them.
class User {
  const User({required this.id, required this.name, required this.email});

  factory User.fromJson(Map<String, dynamic> json) =>
      User(id: json['id'] as int, name: json['name'] as String, email: json['email'] as String);

  final int id;
  final String name;
  final String email;
}
