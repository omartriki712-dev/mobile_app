import 'package:material_ui/material_ui.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner_statistics/skeletons/leaderboard_skeleton.dart';
import 'package:mobile_app/screens/viewmodels/leaderboard_view_model.dart';
import 'package:mobile_app/services/leaderboard_service.dart';
import 'package:provider/provider.dart';

class Leaderboard extends StatelessWidget {
  const Leaderboard({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<LeaderboardViewModel>(
      create: (context) => LeaderboardViewModel(
        leaderboardService: context.read<LeaderboardService>(),
      )..loadLeaderboard(),
      child: const _LeaderboardView(),
    );
  }
}

class _LeaderboardView extends StatelessWidget {
  const _LeaderboardView();

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<LeaderboardViewModel>();

    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: Builder(
              builder: (context) {
                if (viewModel.isLoading) {
                  return const LeaderboardSkeleton();
                }
                if (viewModel.errorMessage != null) {
                  return Center(
                    child: Text('Error: ${viewModel.errorMessage}'),
                  );
                }
                final users = viewModel.users;
                if (users.isEmpty) {
                  return const Center(child: Text('No data found.'));
                }
                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  itemCount: users.length,
                  itemBuilder: (context, index) {
                    final user = users[index];
                    return _buildLeaderboardItem(
                      rank: viewModel.rankLabel(index + 1),
                      name: user.fullName,
                      metric: 'Most Receipts Entered',
                      value: (user.totalScans > 0 ? user.totalScans : user.invoiceCount).toString(),
                      avatarUrl:
                          user.imageUrl ??
                          'https://ui-avatars.com/api/?name=${user.firstName}+${user.lastName}',
                      totalScans: (user.totalScans > 0 ? user.totalScans : user.invoiceCount).toString(),
                      totalNetScanned: '\$${user.totalNet.toStringAsFixed(2)}',
                      totalVat: '\$${user.totalVat.toStringAsFixed(2)}',
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLeaderboardItem({
    required String rank,
    required String name,
    required String metric,
    required String value,
    required String avatarUrl,
    required String totalScans,
    required String totalNetScanned,
    required String totalVat,
  }) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    rank,
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    name,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    metric,
                    style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.grey[200],
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          value,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Total Scans: $totalScans',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[600],
                            ),
                          ),
                          Text(
                            'Total Net: $totalNetScanned',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[600],
                            ),
                          ),
                          Text(
                            'Total VAT: $totalVat',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                avatarUrl,
                width: 80,
                height: 80,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    width: 80,
                    height: 80,
                    color: Colors.grey[300],
                    child: const Icon(Icons.person, size: 40, color: Colors.grey),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
