import 'package:mobile_app/dashboard/plugins/human_resources/apis/employee_api_repository.dart';
import 'package:mobile_app/dashboard/plugins/human_resources/schema/employee.dart';
import 'package:mobile_app/dashboard/plugins/human_resources/schema/employee_create_request.dart';

class EmployeesActions {
  const EmployeesActions({required this.apiRepository});

  final EmployeeApiRepository apiRepository;

  Future<List<Employee>> getEmployees() async {
    final employees = await apiRepository.getEmployees();
    employees.sort(
      (left, right) => left.fullName.toLowerCase().compareTo(
        right.fullName.toLowerCase(),
      ),
    );
    return employees;
  }

  Future<Employee> updateEmployee(Employee employee) =>
      apiRepository.updateEmployee(employee);

  Future<Employee> createEmployee(EmployeeCreateRequest employee) =>
      apiRepository.createEmployee(employee);

  Future<void> deleteEmployee(int employeeId) =>
      apiRepository.deleteEmployee(employeeId);
}
