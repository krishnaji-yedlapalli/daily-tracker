class CreateUserRequest {
  final String email;
  final String password;
  final String name;
  final String token;

  const CreateUserRequest({
    required this.email,
    required this.password,
    required this.name,
    this.token = '',
  });

  Map<String, dynamic> toMap() {
    return {
      'email': email,
      'password': password,
      'name': name,
      'token': token,
    };
  }
}
