import 'package:mobile_app/dashboard/plugins/human_resources/apis/department_api_repository.dart';
import 'package:mobile_app/dashboard/plugins/human_resources/schema/department.dart';

class DepartmentsActions {
  const DepartmentsActions({required this.apiRepository});

  final DepartmentApiRepository apiRepository;

  Future<List<Department>> getDepartments() async {
    final departments = await apiRepository.getDepartments();
    departments.sort(
      (left, right) =>
          left.name.toLowerCase().compareTo(right.name.toLowerCase()),
    );
    return departments;
  }

  Future<Department> updateDepartment(Department department) =>
      apiRepository.updateDepartment(department);

  Future<Department> createDepartment(String name) =>
      apiRepository.createDepartment(name);

  Future<void> deleteDepartment(int departmentId) =>
      apiRepository.deleteDepartment(departmentId);
}
