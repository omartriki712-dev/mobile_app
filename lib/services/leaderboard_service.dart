import 'package:mobile_app/dashboard/plugins/human_resources/schema/employee.dart';
import 'package:mobile_app/data/api/leaderboard_api_repository.dart';

class LeaderboardService {
  final LeaderboardApiRepository apiRepo;

  LeaderboardService({required this.apiRepo});

  Future<List<Employee>> getLeaderboard() {
    return apiRepo.getLeaderboard();
  }
}
