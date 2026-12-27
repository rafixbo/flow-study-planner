import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import '../state/app_controller.dart';
import '../models/app_data.dart';
import 'common_widgets.dart';

Future<void> exportBackupFlow(BuildContext context) async {
  final ctrl = AppController.instance;
  try {
    final path = await ctrl.exportBackup();
    await Share.shareXFiles([XFile(path)], text: 'Flow study planner backup');
    if (context.mounted) showAppSnack(context, 'Backup ready — share or save it somewhere safe.');
  } catch (e) {
    if (context.mounted) showAppSnack(context, 'Export failed. Please try again.', error: true);
  }
}

Future<void> importBackupFlow(BuildContext context) async {
  final ctrl = AppController.instance;
  try {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['json'],
    );
    if (result == null || result.files.isEmpty) return;
    final path = result.files.single.path;
    if (path == null) {
      if (context.mounted) showAppSnack(context, 'Could not read that file.', error: true);
      return;
    }
    final imported = await ctrl.parseImport(path);
    if (!context.mounted) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => _ImportPreviewDialog(data: imported),
    );
    if (ok == true) {
      await ctrl.replaceData(imported);
      if (context.mounted) showAppSnack(context, 'Backup restored successfully.');
    }
  } catch (e) {
    if (context.mounted) {
      showAppSnack(context, 'That file is not a valid Flow backup.', error: true);
    }
  }
}

class _ImportPreviewDialog extends StatelessWidget {
  final UserData data;
  const _ImportPreviewDialog({required this.data});

  @override
  Widget build(BuildContext context) {
    final p = data.profile;
    String row(String label, String value) =>
        '$label: $value';
    final lines = <String>[
      row('Student', p == null ? '—' : p.levelLabel),
      if (p?.board != null) row('Board', p!.board!),
      if (p?.examDate != null)
        row('Exam date', DateFormat('d MMM yyyy').format(p!.examDate!)),
      row('Study sessions', '${data.sessions.length}'),
      row('Routine blocks', '${data.routine.length}'),
      row('Completed chapters', '${data.chapterDone.length}'),
    ];
    return AlertDialog(
      icon: const Icon(Icons.upload_file_rounded),
      title: const Text('Restore this backup?'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('This file contains:'),
          const SizedBox(height: 10),
          ...lines.map(
            (l) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Text('•  $l', style: const TextStyle(fontWeight: FontWeight.w600)),
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Restoring will replace everything currently in the app.',
            style: TextStyle(fontSize: 13),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Restore'),
        ),
      ],
    );
  }
}
