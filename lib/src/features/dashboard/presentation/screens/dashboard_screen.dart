import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../auth/data/controllers/auth_controller.dart';
import 'package:badges/badges.dart' as badges;

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  void _showComingSoon(BuildContext context, String feature) {
    Get.snackbar(
      'Coming Soon',
      'The $feature feature will be available soon!',
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 2),
    );
  }

  Widget _buildActionCard(BuildContext context, {
    required IconData icon,
    required String label,
    required bool comingSoon,
    VoidCallback? onTap,
  }) {
    return Card(
      elevation: 2,
      child: InkWell(
        onTap: comingSoon ? () => _showComingSoon(context, label) : onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 32, color: Theme.of(context).colorScheme.primary),
              const SizedBox(height: 8),
              Text(
                label,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.labelSmall,
              ),
              if (comingSoon) ...[  
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.secondary,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '🔜 Coming Soon',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSecondary,
                      fontSize: 10,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authController = Get.find<AuthController>();
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          // Sync Status
          IconButton(
            onPressed: () => _showComingSoon(context, 'Sync'),
            icon: const Icon(Icons.sync),
          ),
          // Notifications
          IconButton(
            onPressed: () => _showComingSoon(context, 'Notifications'),
            icon: badges.Badge(
              badgeContent: const Text('3', style: TextStyle(color: Colors.white, fontSize: 12)),
              child: const Icon(Icons.notifications_outlined),
            ),
          ),
          // Profile
          IconButton(
            onPressed: () async {
              await authController.signOut();
            },
            icon: const Icon(Icons.person_outline),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Quick Actions Grid
            Text(
              'Quick Actions',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            GridView.count(
              crossAxisCount: 3,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              children: [
                _buildActionCard(
                  context,
                  icon: Icons.upload_file,
                  label: 'Load Students',
                  comingSoon: false,
                  onTap: () => Get.toNamed('/load-students'),
                ),
                _buildActionCard(
                  context,
                  icon: Icons.list_alt,
                  label: 'List Students',
                  comingSoon: false,
                  onTap: () => Get.toNamed('/list-students'),
                ),
                _buildActionCard(
                  context,
                  icon: Icons.science_outlined,
                  label: 'Lab Sessions',
                  comingSoon: false,
                  onTap: () => Get.toNamed('/lab-sessions'),
                ),
                _buildActionCard(
                  context,
                  icon: Icons.timer_outlined,
                  label: 'Mid Sessions',
                  comingSoon: false,
                  onTap: () => Get.toNamed('/mid-sessions'),
                ),
                _buildActionCard(
                  context,
                  icon: Icons.assignment_outlined,
                  label: 'Assignment Sessions',
                  comingSoon: false,
                  onTap: () => Get.toNamed('/assignment-sessions'),
                ),
                _buildActionCard(
                  context,
                  icon: Icons.track_changes_outlined,
                  label: 'Objective Sessions',
                  comingSoon: true,
                ),
                _buildActionCard(
                  context,
                  icon: Icons.record_voice_over_outlined,
                  label: 'Seminar Section',
                  comingSoon: true,
                ),
                _buildActionCard(
                  context,
                  icon: Icons.how_to_reg_outlined,
                  label: 'Attendance Entry',
                  comingSoon: true,
                ),
                _buildActionCard(
                  context,
                  icon: Icons.analytics_outlined,
                  label: 'View Analytics',
                  comingSoon: false,
                  onTap: () => Get.toNamed('/analytics'),
                ),
                _buildActionCard(
                  context,
                  icon: Icons.feedback_outlined,
                  label: 'Lab Feedback',
                  comingSoon: false,
                ),
                _buildActionCard(
                  context,
                  icon: Icons.calendar_today_outlined,
                  label: 'View Calendar',
                  comingSoon: false,
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Upcoming Events
            Text(
              'Upcoming Events',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            Card(
              child: ListTile(
                leading: const Icon(Icons.event_note_outlined),
                title: const Text('No upcoming events'),
                subtitle: const Text('Check back later for updates'),
                onTap: () => _showComingSoon(context, 'Events'),
              ),
            ),
            const SizedBox(height: 24),

            // Push Notifications
            Text(
              'Recent Notifications',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            Card(
              child: ListTile(
                leading: const Icon(Icons.notifications_none_outlined),
                title: const Text('No new notifications'),
                subtitle: const Text('You\'re all caught up!'),
                onTap: () => _showComingSoon(context, 'Notifications'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
