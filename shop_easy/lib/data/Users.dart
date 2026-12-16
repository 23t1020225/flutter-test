class Users {
  final String id;
  final String username;
  final String firstName;
  final String lastName;
  final String gender;
  final String birthDate;
  final String email;
  final String image;

  String get tenHienThi {
    final hoTen = '${firstName.trim()} ${lastName.trim()}'.trim();
    if (hoTen.isNotEmpty) return hoTen;
    if (username.trim().isNotEmpty) return username.trim();
    return email;
  }

  Users({
    required this.id,
    required this.username,
    required this.firstName,
    required this.lastName,
    required this.gender,
    required this.birthDate,
    required this.email,
    required this.image,
  });

  factory Users.fromJson(Map<String, dynamic> json) {
    return Users(
      id: json['id'] as String,
      username: json['username'] as String? ?? '',
      firstName: json['first_name'] as String? ?? '',
      lastName: json['last_name'] as String? ?? '',
      gender: json['gender'] as String? ?? '',
      birthDate: json['birth_date'] as String? ?? '',
      email: json['email'] as String? ?? '',
      image: json['avatar_url'] as String? ?? '',
    );
  }
}
