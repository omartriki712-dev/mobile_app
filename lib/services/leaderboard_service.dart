import 'package:mobile_app/data/api/leaderboard_api_repository.dart';
import 'package:mobile_app/schema/leaderboard_user.dart';

class LeaderboardService {
  final LeaderboardApiRepository apiRepo;

  LeaderboardService({required this.apiRepo});

  Future<List<LeaderboardUser>> getLeaderboard(int year, int month) {
    return apiRepo.getLeaderboard(year, month);
  }
}
