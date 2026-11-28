class EmployeeCreateRequest {
  const EmployeeCreateRequest({
    required this.username,
    required this.email,
    required this.password,
    required this.firstName,
    required this.lastName,
    required this.phone,
    required this.departmentId,
    required this.hasAccessToMobileApp,
  });

  final String username;
  final String email;
  final String password;
  final String firstName;
  final String lastName;
  final String phone;
  final int departmentId;
  final bool hasAccessToMobileApp;
}
