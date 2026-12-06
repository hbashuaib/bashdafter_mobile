class RegisterRequest {
  final String shopName;
  final String ownerName;
  final String username;
  final String email;
  final String phoneNumber;
  final String password;

  const RegisterRequest({
    required this.shopName,
    required this.ownerName,
    required this.username,
    required this.email,
    required this.phoneNumber,
    required this.password,
  });

  Map<String, dynamic> toJson() {
    return {
      'shop_name': shopName,
      'owner_name': ownerName,
      'username': username,
      'email': email,
      'phone_number': phoneNumber,
      'password': password,
    };
  }
}