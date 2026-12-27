import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import '../widgets/backup_actions.dart';
import 'onboarding_screen.dart';

class SettingsTab extends StatelessWidget {
  final VoidCallback onMenu;
  const SettingsTab({super.key, required this.onMenu});

  @override
  Widget build(BuildContext context) {
    final ctrl = AppController.instance;
    return ListenableBuilder(
      listenable: ctrl,
      builder: (context, _) {
        final profile = ctrl.profile;
        final exam = profile?.examDate;
        final muted = Theme.of(context).colorScheme.onSurface.withOpacity(0.55);

        return Scaffold(
          appBar: AppBar(
            leading: IconButton(
              icon: const Icon(Icons.menu_rounded),
              onPressed: onMenu,
              tooltip: 'Menu',
            ),
            title: const Text('Settings', style: TextStyle(fontWeight: FontWeight.w800)),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 110),
            children: [
              // Profile card
              GloomyCard(
                padding: const EdgeInsets.all(18),
                child: Row(
                  children: [
                    Container(
                      width: 58,
                      height: 58,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF8B93F8), Color(0xFFB79CFF)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        (profile?.studentName?.isNotEmpty ?? false)
                            ? profile!.studentName![0].toUpperCase()
                            : (profile?.educationLevel.substring(0, 1) ?? '?'),
                        style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            profile?.studentName?.isNotEmpty == true
                                ? profile!.studentName!
                                : 'Student',
                            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900),
                          ),
                          Text(
                            [
                              if (profile != null) profile.levelLabel,
                              if (profile?.board != null) profile!.board!,
                            ].join('  •  '),
                            style: TextStyle(fontSize: 12.5, color: muted),
                          ),
                        ],
                      ),
                    ),
                    FilledButton.tonal(
                      onPressed: profile == null ? null : () => _confirmChangeProfile(context),
                      child: const Text('Change'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              const SectionHeader(title: 'Exam'),
              GloomyCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.event_rounded, color: AppColors.primary),
                      title: const Text('Exam date', style: TextStyle(fontWeight: FontWeight.w800)),
                      subtitle: Text(
                        exam == null
                            ? 'Not set — tap to add'
                            : '${DateFormat('EEEE, d MMM yyyy').format(exam)}  •  ${_daysLeft(exam)}',
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => _editExamDate(context, ctrl),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              const SectionHeader(title: 'Appearance'),
              GloomyCard(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text('Theme', style: TextStyle(fontWeight: FontWeight.w800)),
                    const SizedBox(height: 4),
                    Text('Gloomy dark is the Flow look. Light and system are available too.',
                        style: TextStyle(fontSize: 12.5, color: muted)),
                    const SizedBox(height: 14),
                    SegmentedButton<String>(
                      segments: const [
                        ButtonSegment(value: 'dark', icon: Icon(Icons.dark_mode_rounded), label: Text('Dark')),
                        ButtonSegment(value: 'light', icon: Icon(Icons.light_mode_rounded), label: Text('Light')),
                        ButtonSegment(value: 'system', icon: Icon(Icons.settings_suggest_rounded), label: Text('System')),
                      ],
                      selected: {ctrl.data?.themeMode ?? 'dark'},
                      onSelectionChanged: (s) => ctrl.setThemeMode(s.first),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              const SectionHeader(title: 'Focus timer'),
              GloomyCard(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text('Default quick-focus length',
                        style: TextStyle(fontWeight: FontWeight.w800)),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      children: [15, 25, 50, 90].map((m) {
                        return ChoiceChip(
                          label: Text('${m}m'),
                          selected: ctrl.pomoMin == m,
                          onSelected: (_) => ctrl.setPomoMin(m),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              const SectionHeader(title: 'Backup & restore'),
              GloomyCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.upload_rounded, color: AppColors.primary),
                      title: const Text('Export backup', style: TextStyle(fontWeight: FontWeight.w800)),
                      subtitle: const Text('Share a JSON file with everything: profile, sessions, routine, progress.'),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => exportBackupFlow(context),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.download_rounded, color: AppColors.primary),
                      title: const Text('Import backup', style: TextStyle(fontWeight: FontWeight.w800)),
                      subtitle: const Text('Restore from a Flow backup JSON file.'),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => importBackupFlow(context),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              const SectionHeader(title: 'Danger zone'),
              GloomyCard(
                padding: EdgeInsets.zero,
                child: ListTile(
                  leading: const Icon(Icons.delete_forever_rounded, color: Color(0xFFF87171)),
                  title: const Text('Reset all data',
                      style: TextStyle(fontWeight: FontWeight.w800, color: Color(0xFFF87171))),
                  subtitle: const Text('Deletes profile, sessions, routine and progress on this device.'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _confirmReset(context, ctrl),
                ),
              ),
              const SizedBox(height: 32),
              Center(
                child: Column(
                  children: [
                    Text('Flow 1.1.0', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: muted)),
                    const SizedBox(height: 4),
                    Text('Made for SSC & HSC students', style: TextStyle(fontSize: 12, color: muted)),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String _daysLeft(DateTime exam) {
    final today = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);
    final d = DateTime(exam.year, exam.month, exam.day).difference(today).inDays;
    if (d < 0) return 'passed';
    if (d == 0) return 'today!';
    return '$d days left';
  }

  Future<void> _editExamDate(BuildContext context, AppController ctrl) async {
    final action = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.calendar_month_rounded),
              title: const Text('Choose exam date'),
              onTap: () => Navigator.pop(ctx, 'pick'),
            ),
            ListTile(
              leading: const Icon(Icons.event_busy_rounded),
              title: const Text('Clear exam date'),
              onTap: () => Navigator.pop(ctx, 'clear'),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (!context.mounted) return;
    if (action == 'clear') {
      await ctrl.setExamDate(null);
      if (context.mounted) showAppSnack(context, 'Exam date cleared');
    } else if (action == 'pick') {
      final picked = await showDatePicker(
        context: context,
        initialDate: ctrl.profile?.examDate ?? DateTime.now().add(const Duration(days: 60)),
        firstDate: DateTime.now().subtract(const Duration(days: 7)),
        lastDate: DateTime.now().add(const Duration(days: 365 * 3)),
      );
      if (picked != null) {
        await ctrl.setExamDate(picked);
        if (context.mounted) showAppSnack(context, 'Exam date saved');
      }
    }
  }

  Future<void> _confirmChangeProfile(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: const Icon(Icons.switch_account_rounded),
        title: const Text('Change student profile?'),
        content: const Text(
          'Subjects and chapters will switch to your new SSC/HSC selection. Your saved sessions stay on this device but only show for their own level.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Continue'),
          ),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const OnboardingScreen(isEditingProfile: true)),
      );
    }
  }

  Future<void> _confirmReset(BuildContext context, AppController ctrl) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: const Icon(Icons.warning_amber_rounded, color: Color(0xFFF87171)),
        title: const Text('Reset everything?'),
        content: const Text(
          'This deletes your profile, routine, sessions and chapter progress on this device. This cannot be undone — export a backup first if you want to keep it.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Keep my data')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: const Color(0xFFF87171)),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Reset all'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await ctrl.resetAll();
      if (!context.mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const OnboardingScreen()),
        (_) => false,
      );
    }
  }
}
