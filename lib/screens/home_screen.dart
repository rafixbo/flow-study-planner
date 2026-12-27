import 'package:flutter/material.dart';
import '../services/storage_service.dart';
import '../models/student_profile.dart';
import '../models/subject.dart';
import '../models/study_session.dart';
import '../models/routine_block.dart';
import 'subjects_screen.dart';
import 'chapters_screen.dart';
import 'routine_builder_screen.dart';
import 'focus_timer_screen.dart';
import 'stats_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _nav = 0;
  late AppData _data;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    _data = await StorageService().loadAll();
    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    Widget body;
    switch (_nav) {
      case 0: body = _todayView(); break;
      case 1: body = const SubjectsScreen(); break;
      case 2: body = const ChaptersScreen(subject: null, allChapters: const []); break;
      case 3: body = const StatsScreen(); break;
      case 4: body = const SettingsScreen(); break;
      default: body = _todayView();
    }

    return Scaffold(
      body: body,
      floatingActionButton: _nav == 0
          ? FloatingActionButton.extended(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RoutineBuilderScreen())),
              backgroundColor: const Color(0xFF6366F1),
              icon: const Icon(Icons.add),
              label: const Text('Add'),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _nav,
        onDestinationSelected: (i) => setState(() => _nav = i),
        backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.white,
        indicatorColor: const Color(0xFF6366F1).withOpacity(0.2),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home_filled, color: Color(0xFF6366F1)), label: 'Today'),
          NavigationDestination(icon: Icon(Icons.book_outlined), selectedIcon: Icon(Icons.book, color: Color(0xFF6366F1)), label: 'Subjects'),
          NavigationDestination(icon: Icon(Icons.menu_book_outlined), selectedIcon: Icon(Icons.menu_book, color: Color(0xFF6366F1)), label: 'Chapters'),
          NavigationDestination(icon: Icon(Icons.bar_chart_outlined), selectedIcon: Icon(Icons.bar_chart, color: Color(0xFF6366F1)), label: 'Stats'),
          NavigationDestination(icon: Icon(Icons.settings_outlined), selectedIcon: Icon(Icons.settings, color: Color(0xFF6366F1)), label: 'Settings'),
        ],
      ),
    );
  }

  Widget _todayView() {
    final profile = _data.profile;
    final today = DateTime.now();
    final weekday = today.weekday; // 1=Mon ... 7=Sun

    int daysLeft = 0;
    if (profile.examDate != null) {
      daysLeft = profile.examDate!.difference(today).inDays;
    }

    final todayRoutine = _data.routine.where((b) => b.dayOfWeek == weekday && b.isActive).toList()
      ..sort((a, b) => (a.startHour * 60 + a.startMinute).compareTo(b.startHour * 60 + b.startMinute));
    final todaySessions = _data.sessions.where((s) {
      final d = s.date;
      return d.year == today.year && d.month == today.month && d.day == today.day;
    }).toList()..sort((a, b) => (a.startHour * 60 + a.startMinute).compareTo(b.startHour * 60 + b.startMinute));

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
            child: Row(
              children: [
                const Text('Good morning', style: TextStyle(fontSize: 16, color: Colors.white70)),
                const SizedBox(width: 8),
                Text(
                  profile.educationLevel == 'HSC' ? '${profile.stream} HSC' : 'SSC',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF6366F1)),
                ),
              ],
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [Color(0xFF6366F1), Color(0xFFA855F7)]),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(color: const Color(0xFF6366F1).withOpacity(0.35), blurRadius: 24, spreadRadius: 0),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Exam Countdown', style: TextStyle(fontSize: 13, color: Colors.white70)),
                        const SizedBox(height: 6),
                        Text(
                          daysLeft >= 0 ? '$daysLeft days left' : 'Exam started',
                          style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w900, color: Colors.white),
                        ),
                        Text(
                          profile.examDate == null ? 'Set your exam date in Settings' : '${profile.examDate?.day}/${profile.examDate?.month}/${profile.examDate?.year}',
                          style: const TextStyle(fontSize: 13, color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: 64, height: 64,
                    decoration: BoxDecoration(color: Colors.white.withOpacity(0.15), borderRadius: BorderRadius.circular(16)),
                    child: const Icon(Icons.event, color: Colors.white, size: 30),
                  ),
                ],
              ),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Today', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Colors.white)),
                TextButton.icon(
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RoutineBuilderScreen())),
                  icon: const Icon(Icons.edit_calendar, size: 18),
                  label: const Text('Routine'),
                  style: TextButton.styleFrom(foregroundColor: const Color(0xFF6366F1)),
                ),
              ],
            ),
          ),
        ),
        if (todayRoutine.isEmpty && todaySessions.isEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Center(
                child: Column(
                  children: [
                    Icon(Icons.event_busy, size: 64, color: Colors.white24),
                    const SizedBox(height: 16),
                    Text('No blocks scheduled for today', style: TextStyle(color: Colors.white54, fontSize: 16)),
                    const SizedBox(height: 8),
                    Text('Add your first routine or study session.', style: TextStyle(color: Colors.white38, fontSize: 14)),
                  ],
                ),
              ),
            ),
          ),
        ...todayRoutine.map((b) => _blockCard(b)),
        ...todaySessions.map((s) => _sessionCard(s)),
      ],
    );
  }

  Widget _blockCard(RoutineBlock b) {
    final subject = _data.subjects.firstWhere((s) => s.id == b.subjectId, orElse: () => Subject(id: '', name: 'Routine', level: 'SSC', color: '#6366f1'));
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF1E293B),
          border: Border.all(color: Colors.white12),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: Color(int.parse('0xFF${subject.color}')).withOpacity(0.2),
              child: Text(b.icon.isNotEmpty ? b.icon.substring(0, 1) : 'A', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(b.title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Colors.white)),
                  const SizedBox(height: 2),
                  Text(
                    '${b.startHour.toString().padLeft(2, '0')}:${b.startMinute.toString().padLeft(2, '0')} - ${b.endHour.toString().padLeft(2, '0')}:${b.endMinute.toString().padLeft(2, '0')}  •  ${subject.name}',
                    style: TextStyle(fontSize: 12, color: Colors.grey[400]),
                  ),
                ],
              ),
            ),
            Checkbox(value: false, onChanged: (_) {}, activeColor: const Color(0xFF6366F1)),
          ],
        ),
      ),
    );
  }

  Widget _sessionCard(StudySession s) {
    final subject = _data.subjects.firstWhere((sub) => sub.id == s.subjectId, orElse: () => Subject(id: '', name: 'Study', level: 'SSC', color: '#6366f1'));
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF1E293B),
          border: Border.all(color: Colors.white12),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: Color(int.parse('0xFF${subject.color}')).withOpacity(0.2),
              child: Text(s.chapterId != null ? 'C' : 'S', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(s.title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Colors.white)),
                  const SizedBox(height: 2),
                  Text(
                    '${s.startHour.toString().padLeft(2, '0')}:${s.startMinute.toString().padLeft(2, '0')} • ${s.durationMinutes} min • ${subject.name}',
                    style: TextStyle(fontSize: 12, color: Colors.grey[400]),
                  ),
                ],
              ),
            ),
            Checkbox(value: s.isCompleted, onChanged: (_) {}, activeColor: const Color(0xFF6366F1)),
            const SizedBox(width: 8),
            IconButton(
              icon: const Icon(Icons.timer, size: 20, color: Color(0xFF6366F1)),
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => FocusTimerScreen(session: s))),
            ),
          ],
        ),
      ),
    );
  }
}
