import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../services/wish_service.dart';
import 'profile_screen.dart'; // <-- add this import

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final service = WishService.instance;

    final totalWishes = service.totalWishes;
    final fulfilled = service.fulfilledCount;
    final pending = service.pendingCount;
    final totalRequired = service.totalAmountRequired;
    final totalCollected = service.totalAmountCollected;

    // progress value for progress bar
    final double progress = totalRequired == 0
        ? 0
        : (totalCollected / totalRequired).clamp(0, 1);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const ProfileScreen(),
                ),
              );
            },
          ),
        ],
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text(
              'Admin Dashboard',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.teal,
              ),
            ),
            const SizedBox(height: 16),

            _statCard(
              title: 'Total Wishes',
              value: totalWishes.toString(),
              icon: Icons.favorite_border,
              color: Colors.teal,
            ),
            _statCard(
              title: 'Fulfilled Wishes',
              value: fulfilled.toString(),
              icon: Icons.check_circle_outline,
              color: Colors.green,
            ),
            _statCard(
              title: 'Pending Wishes',
              value: pending.toString(),
              icon: Icons.pending_actions_outlined,
              color: Colors.orange,
            ),
            _statCard(
              title: 'Total Amount Required (₹)',
              value: totalRequired.toStringAsFixed(2),
              icon: Icons.account_balance_wallet_outlined,
              color: Colors.blueGrey,
            ),
            _statCard(
              title: 'Total Donated (₹)',
              value: totalCollected.toStringAsFixed(2),
              icon: Icons.volunteer_activism_outlined,
              color: Colors.deepPurple,
            ),

            const SizedBox(height: 20),

            // 🔥 Funding Progress Bar (NEW FEATURE)
            const Text(
              "Funding Progress",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            LinearProgressIndicator(
              value: progress,
              minHeight: 10,
              borderRadius: BorderRadius.circular(10),
            ),
            const SizedBox(height: 8),
            Text(
              "₹${totalCollected.toStringAsFixed(0)} / ₹${totalRequired.toStringAsFixed(0)} funded",
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 20),

            if (totalWishes > 0)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Wishes Status Overview",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 220,
                    child: PieChart(
                      PieChartData(
                        sectionsSpace: 2,
                        centerSpaceRadius: 40,
                        sections: [
                          PieChartSectionData(
                            value: fulfilled.toDouble(),
                            title: 'Fulfilled',
                            radius: 60,
                            titleStyle: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                            color: Colors.green,
                          ),
                          PieChartSectionData(
                            value: pending.toDouble(),
                            title: 'Pending',
                            radius: 60,
                            titleStyle: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                            color: Colors.orange,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _statCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: ListTile(
        leading: Icon(icon, color: color, size: 30),
        title: Text(title),
        trailing: Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 18,
            color: color,
          ),
        ),
      ),
    );
  }
}
