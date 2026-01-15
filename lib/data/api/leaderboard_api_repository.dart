import 'package:mobile_app/data/api/api_client.dart';
import 'package:mobile_app/data/api/utils.dart';
import 'package:mobile_app/schema/leaderboard_user.dart';

class LeaderboardApiRepository {
  final ApiClient apiClient;

  LeaderboardApiRepository(this.apiClient);

  Future<List<LeaderboardUser>> getLeaderboard(int year, int month) async {
    final headers = await getHeaders();
    final response = await apiClient.get(
      '/leaderboard?year=$year&month=$month',
      headers: headers,
    );
    // The ApiClient returns the decoded JSON directly, not a Response object
    // If it's a list, we can map it directly.
    if (response is List) {
      return response.map((json) => LeaderboardUser.fromJson(json)).toList();
    } else if (response is Map && response.containsKey('data')) {
      // Handle case where API might wrap the list in a 'data' field
      final List<dynamic> data = response['data'];
      return data.map((json) => LeaderboardUser.fromJson(json)).toList();
    } else {
      // If response is null or unexpected format, return empty list or throw
      return [];
    }
  }
}
