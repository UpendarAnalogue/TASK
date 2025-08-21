class User {
  final String id;
  final String email;
  final String firstName;
  final String lastName;
  final String avatar;

  User({
    required this.id,
    required this.email,
    required this.firstName,
    required this.lastName,
    required this.avatar,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'].toString(),
      email: json['email'] ?? json['email'] ?? "",
      firstName: json['first_name'] ?? json['name'] ?? "",
      lastName: json['last_name'] ?? json['job'] ?? "",
      avatar: json['avatar'] ?? "",
    );
  }
}
