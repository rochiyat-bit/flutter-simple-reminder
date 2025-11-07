import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/reminder_provider.dart';
import '../widgets/reminder_card.dart';
import 'add_reminder_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pengingat Saya'),
        elevation: 2,
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) async {
              final provider = context.read<ReminderProvider>();
              if (value == 'clear_completed') {
                final confirm = await _showConfirmDialog(
                  context,
                  'Hapus Selesai',
                  'Hapus semua pengingat yang sudah selesai?',
                );
                if (confirm == true) {
                  await provider.clearCompleted();
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Pengingat selesai telah dihapus'),
                      ),
                    );
                  }
                }
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'clear_completed',
                child: Row(
                  children: [
                    Icon(Icons.delete_sweep),
                    SizedBox(width: 8),
                    Text('Hapus Selesai'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: Consumer<ReminderProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (provider.reminders.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.notifications_none,
                    size: 100,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Belum ada pengingat',
                    style: TextStyle(
                      fontSize: 20,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Tap tombol + untuk menambah',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[500],
                    ),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              await provider.loadReminders();
            },
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Today's Reminders
                if (provider.todayReminders.isNotEmpty) ...[
                  _buildSectionHeader('Hari Ini', Icons.today),
                  ...provider.todayReminders.map(
                    (reminder) => ReminderCard(
                      reminder: reminder,
                      onTap: () => _navigateToEditScreen(context, reminder.id),
                      onToggle: () => provider.toggleCompletion(reminder.id),
                      onDelete: () => _deleteReminder(context, reminder.id),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],

                // Upcoming Reminders
                if (provider.upcomingReminders.isNotEmpty) ...[
                  _buildSectionHeader('Akan Datang', Icons.upcoming),
                  ...provider.upcomingReminders.map(
                    (reminder) => ReminderCard(
                      reminder: reminder,
                      onTap: () => _navigateToEditScreen(context, reminder.id),
                      onToggle: () => provider.toggleCompletion(reminder.id),
                      onDelete: () => _deleteReminder(context, reminder.id),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],

                // Past Reminders
                if (provider.pastReminders.isNotEmpty) ...[
                  _buildSectionHeader('Terlewat', Icons.history),
                  ...provider.pastReminders.map(
                    (reminder) => ReminderCard(
                      reminder: reminder,
                      onTap: () => _navigateToEditScreen(context, reminder.id),
                      onToggle: () => provider.toggleCompletion(reminder.id),
                      onDelete: () => _deleteReminder(context, reminder.id),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],

                // Completed Reminders
                if (provider.completedReminders.isNotEmpty) ...[
                  _buildSectionHeader('Selesai', Icons.check_circle),
                  ...provider.completedReminders.map(
                    (reminder) => ReminderCard(
                      reminder: reminder,
                      onTap: () => _navigateToEditScreen(context, reminder.id),
                      onToggle: () => provider.toggleCompletion(reminder.id),
                      onDelete: () => _deleteReminder(context, reminder.id),
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _navigateToAddScreen(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, top: 8),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.blue),
          const SizedBox(width: 8),
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.blue,
            ),
          ),
        ],
      ),
    );
  }

  void _navigateToAddScreen(BuildContext context) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AddReminderScreen(),
      ),
    );
  }

  void _navigateToEditScreen(BuildContext context, String reminderId) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddReminderScreen(reminderId: reminderId),
      ),
    );
  }

  Future<void> _deleteReminder(BuildContext context, String reminderId) async {
    final confirm = await _showConfirmDialog(
      context,
      'Hapus Pengingat',
      'Apakah Anda yakin ingin menghapus pengingat ini?',
    );

    if (confirm == true && context.mounted) {
      await context.read<ReminderProvider>().deleteReminder(reminderId);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Pengingat telah dihapus')),
        );
      }
    }
  }

  Future<bool?> _showConfirmDialog(
    BuildContext context,
    String title,
    String content,
  ) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(content),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }
}
