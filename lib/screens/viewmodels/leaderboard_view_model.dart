import 'package:mobile_app/schema/leaderboard_user.dart';
import 'package:mobile_app/services/leaderboard_service.dart';
import 'package:mobile_app/viewmodels/base_view_model.dart';

/// ViewModel loading and formatting ranked leaderboard entries.
class LeaderboardViewModel extends BaseViewModel {
  LeaderboardViewModel({required LeaderboardService leaderboardService})
    : _leaderboardService = leaderboardService;

  final LeaderboardService _leaderboardService;

  bool _isLoading = true;
  String? _errorMessage;
  List<LeaderboardUser> _users = const [];

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<LeaderboardUser> get users => _users;

  Future<void> loadLeaderboard() async {
    _isLoading = true;
    _errorMessage = null;
    notifyStateChanged();

    try {
      _users = await _leaderboardService.getLeaderboard();
    } catch (error) {
      _errorMessage = error.toString();
    } finally {
      _isLoading = false;
      notifyStateChanged();
    }
  }

  String rankLabel(int rank) {
    if (rank == 1) return '1st';
    if (rank == 2) return '2nd';
    if (rank == 3) return '3rd';
    return '${rank}th';
  }
}
