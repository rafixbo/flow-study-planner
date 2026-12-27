import 'package:flutter/material.dart';
import '../services/storage_service.dart';
import 'onboarding_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _export(BuildContext context) async {
    try {
      final data = await StorageService().loadAll();
      final path = await StorageService().exportBackup(data);
      await StorageService().shareBackup(path);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Backup exported & shared')));
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Export failed: $e')));
      }
    }
  }

  Future<void> _import(BuildContext context) async {
    try {
      await StorageService().importBackup();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Backup imported successfully')));
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Import failed: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(title: const Text('Settings', style: TextStyle(fontWeight: FontWeight.w800, color: Colors.white)), backgroundColor: Colors.transparent, elevation: 0),
      body: ListView(
        children: [
          const SizedBox(height: 16),
          _sectionTitle('Exam & Profile'),
          _listTile(Icons.event, 'Exam Date', 'Set or change your exam date', onTap: () {}),
          _listTile(Icons.person, 'Student Profile', 'SSC / HSC & stream', onTap: () {
            Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const OnboardingScreen()), (_) => false);
          }),
          const Divider(color: Colors.white12, height: 1),
          _sectionTitle('Backup & Restore'),
          _listTile(Icons.upload, 'Export Backup', 'Save your data as JSON file', onTap: () => _export(context)),
          _listTile(Icons.download, 'Import Backup', 'Restore from a JSON backup file', onTap: () => _import(context)),
          const Divider(color: Colors.white12, height: 1),
          _sectionTitle('Appearance'),
          _listTile(Icons.dark_mode, 'Dark Mode', 'Toggle dark / light theme', onTap: () {}),
          _listTile(Icons.notifications, 'Notifications', 'Exam & session reminders', onTap: () {}),
          const SizedBox(height: 40),
          Center(
            child: Column(
              children: [
                const Text('Flow v1.0.0', style: TextStyle(color: Colors.white54, fontSize: 12)),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () {},
                  child: const Text('Privacy Policy', style: TextStyle(color: Colors.white38, fontSize: 12)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String t) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      child: Text(t, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.white54, letterSpacing: 1)),
    );
  }

  Widget _listTile(IconData icon, String title, String sub, {VoidCallback? onTap}) {
    return ListTile(
      leading: Icon(icon, color: const Color(0xFF6366F1)),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700, color: Colors.white)),
      subtitle: Text(sub, style: const TextStyle(fontSize: 12, color: Colors.white54)),
      trailing: const Icon(Icons.chevron_right, color: Colors.white38),
      onTap: onTap,
    );
  }
}
