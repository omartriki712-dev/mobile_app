import 'package:mobile_app/data/api/api_client.dart';
import 'package:mobile_app/data/api/post_type_crud_manager.dart';
import 'package:mobile_app/dashboard/plugins/human_resources/schema/department.dart';

class DepartmentApiRepository extends PostTypeCrudManager<Department> {
  DepartmentApiRepository(ApiClient apiClient)
    : super(
        api: apiClient,
        baseUrl: '/departments',
        contentType: 'application/json',
        fieldsMapper: const {},
        fromJson: Department.fromJson,
        toJson: _departmentToJson,
      );

  Future<List<Department>> getDepartments() => list();

  Future<Department> createDepartment(String name) =>
      create(Department(id: 0, name: name));

  Future<Department> updateDepartment(Department department) =>
      update(department.id, department);
}

Map<String, dynamic> _departmentToJson(Department department) => {
  'name': department.name,
};
