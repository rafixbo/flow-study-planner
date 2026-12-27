import 'package:flutter/material.dart';
import '../services/storage_service.dart';
import '../models/subject.dart';
import '../models/chapter.dart';
import 'chapters_screen.dart';

class SubjectsScreen extends StatelessWidget {
  const SubjectsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<AppData>(
      future: StorageService().loadAll(),
      builder: (context, snap) {
        if (!snap.hasData) {
          return Scaffold(
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            body: const Center(child: CircularProgressIndicator()),
          );
        }
        final data = snap.data!;
        final subjects = data.subjects;

        return Scaffold(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          appBar: AppBar(
            title: const Text('Subjects', style: TextStyle(fontWeight: FontWeight.w800)),
            backgroundColor: Colors.transparent,
            elevation: 0,
          ),
          body: subjects.isEmpty
              ? const Center(child: Text('No subjects found.'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: subjects.length,
                  itemBuilder: (context, i) {
                    final s = subjects[i];
                    final chaptersForSubject = data.chapters.where((c) => c.subjectId == s.id).toList();
                    final completed = chaptersForSubject.where((c) => c.isCompleted).length;
                    final total = chaptersForSubject.length;
                    final pct = total == 0 ? 0.0 : completed / total;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Theme.of(context).cardColor,
                          border: Border.all(color: Colors.white12),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: ListTile(
                          leading: Container(
                            width: 52,
                            height: 52,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [Color(int.parse('0xFF${s.color}')), Color(int.parse('0xFF${s.color}')).withOpacity(0.6)],
                              ),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Center(child: Text(s.name.substring(0, 1), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 18))),
                          ),
                          title: Text(s.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                          subtitle: Text(
                            '${s.level} ${s.stream != null ? '• ${s.stream}' : ''}  •  $completed/$total chapters',
                            style: const TextStyle(fontSize: 12),
                          ),
                          trailing: SizedBox(
                            width: 56,
                            height: 56,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                CircularProgressIndicator(
                                  value: pct,
                                  strokeWidth: 6,
                                  backgroundColor: Colors.white10,
                                  valueColor: const AlwaysStoppedAnimation(Color(0xFF818CF8)),
                                ),
                                Text('${(pct * 100).toInt()}%', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800)),
                              ],
                            ),
                          ),
                          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ChaptersScreen(subject: s, allChapters: data.chapters))),
                        ),
                      ),
                    );
                  },
                ),
        );
      },
    );
  }
}
