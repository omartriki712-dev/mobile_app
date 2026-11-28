import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:mobile_app/dashboard/plugins/human_resources/schema/employee.dart';
import 'package:mobile_app/dashboard/plugins/human_resources/schema/employee_create_request.dart';
import 'package:mobile_app/data/api/api_client.dart';
import 'package:mobile_app/data/api/paginated_post_type_crud_manager.dart';

class EmployeeApiRepository extends PaginatedPostTypeCrudManager<Employee> {
  EmployeeApiRepository(ApiClient apiClient)
    : super(
        api: apiClient,
        baseUrl: '/employees',
        contentType: 'application/json',
        fieldsMapper: const {},
        fromJson: Employee.fromJson,
        toJson: _employeeToJson,
      );

  Future<List<Employee>> getEmployees() async {
    const pageSize = 100;
    final employees = <Employee>[];
    var page = 1;
    while (true) {
      final result = await paginatedList(pageSize: pageSize, currentPage: page);
      employees.addAll(result.instances);
      final total = int.tryParse(result.totals['total']?.toString() ?? '');
      if (result.instances.isEmpty ||
          result.instances.length < pageSize ||
          (total != null && employees.length >= total)) {
        return employees;
      }
      page++;
    }
  }

  Future<Employee> updateEmployee(Employee employee) =>
      update(employee.id, employee);

  Future<Employee> createEmployee(EmployeeCreateRequest employee) async {
    final request = http.MultipartRequest(
      'POST',
      Uri.parse('${api.baseUrl}$baseUrl'),
    )..headers.addAll(await headersProvider());
    request.headers.remove('Content-Type');
    request.fields.addAll({
      'username': employee.username,
      'email': employee.email,
      'password': employee.password,
      'firstname': employee.firstName,
      'lastname': employee.lastName,
      'phone': employee.phone,
      'department': employee.departmentId.toString(),
      'role': 'employee',
      'has_access_to_mobile_app': employee.hasAccessToMobileApp ? '1' : '0',
      // The server's create service expects the optional image key to be present.
      'image': '',
    });

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException(
        statusCode: response.statusCode,
        message: response.body.isEmpty ? 'Unknown error' : response.body,
      );
    }
    final decoded = jsonDecode(response.body);
    if (decoded is! Map) {
      throw const FormatException('Expected employee create response object.');
    }
    return Employee.fromJson(Map<String, dynamic>.from(decoded));
  }

  Future<void> deleteEmployee(int employeeId) => delete(employeeId);
}

Map<String, dynamic> _employeeToJson(Employee employee) => {
  'firstname': employee.firstName,
  'lastname': employee.lastName,
  'phone': employee.phone,
  'has_access_to_mobile_app': employee.hasAccessToMobileApp,
};
