class SaaSOnboardingRequest {
  final String companyName;
  final String adminName;
  final String email;
  final String password;

  SaaSOnboardingRequest({
    required this.companyName,
    required this.adminName,
    required this.email,
    required this.password,
  });

  Map<String, dynamic> toJson() {
    return {
      'companyName': companyName,
      'adminName': adminName,
      'email': email,
      'password': password,
    };
  }
}
