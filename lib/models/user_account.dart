class UserAccount {
  final String fullName;
  final String email;
  final String password;
  final String createdAt;

  UserAccount({
    required this.fullName,
    required this.email,
    required this.password,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'fullName': fullName,
      'email': email,
      'password': password,
      'createdAt': createdAt,
    };
  }

  factory UserAccount.fromJson(Map<String, dynamic> json) {
    return UserAccount(
      fullName: json['fullName'],
      email: json['email'],
      password: json['password'],
      createdAt: json['createdAt'],
    );
  }
}