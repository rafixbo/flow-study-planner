import 'package:flutter/material.dart';
import '../services/storage_service.dart';
import '../models/study_session.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<AppData>(
      future: StorageService().loadAll(),
      builder: (context, snap) {
        if (!snap.hasData) return const Scaffold(body: Center(child: CircularProgressIndicator()));
        final data = snap.data!;
        final sessions = data.sessions;
        final totalMinutes = sessions.fold(0, (sum, s) => sum + s.durationMinutes);
        final completed = sessions.where((s) => s.isCompleted).length;

        return Scaffold(
          backgroundColor: const Color(0xFF0F172A),
          appBar: AppBar(title: const Text('Stats', style: TextStyle(fontWeight: FontWeight.w800, color: Colors.white)), backgroundColor: Colors.transparent, elevation: 0),
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _statCard('Total Study', '${(totalMinutes / 60).toStringAsFixed(1)} hrs', Icons.access_time),
                const SizedBox(height: 12),
                _statCard('Sessions Completed', '$completed / ${sessions.length}', Icons.check_circle, color: const Color(0xFF22C55E)),
                const SizedBox(height: 12),
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(color: const Color(0xFF1E293B), borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.white12)),
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('Study Breakdown', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white)),
                        const SizedBox(height: 16),
                        Expanded(
                          child: ListView.builder(
                            itemCount: data.subjects.length,
                            itemBuilder: (context, i) {
                              final s = data.subjects[i];
                              final subSessions = sessions.where((x) => x.subjectId == s.id).toList();
                              final subMinutes = subSessions.fold(0, (sum, x) => sum + x.durationMinutes);
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: Row(
                                  children: [
                                    Container(width: 10, height: 10, decoration: BoxDecoration(color: Color(int.parse('0xFF${s.color}')), shape: BoxShape.circle)),
                                    const SizedBox(width: 12),
                                    Expanded(child: Text(s.name, style: const TextStyle(color: Colors.white))),
                                    Text('${subMinutes} min', style: const TextStyle(color: Colors.white54)),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _statCard(String title, String value, IconData icon, {Color? color}) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: const Color(0xFF1E293B), borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.white12)),
      child: Row(
        children: [
          Container(
            width: 52, height: 52,
            decoration: BoxDecoration(color: (color ?? const Color(0xFF6366F1)).withOpacity(0.2), borderRadius: BorderRadius.circular(14)),
            child: Icon(icon, color: color ?? const Color(0xFF6366F1)),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 13, color: Colors.white54)),
                const SizedBox(height: 4),
                Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: color ?? Colors.white)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

