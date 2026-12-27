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

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  int _nav = 0;
  late AppData _data;
  bool _loading = true;
  bool _showBottomNav = true;
  ScrollController? _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _scrollController!.addListener(() {
      if (_scrollController!.position.userScrollDirection == ScrollDirection.reverse) {
        setState(() => _showBottomNav = false);
      } else if (_scrollController!.position.userScrollDirection == ScrollDirection.forward) {
        setState(() => _showBottomNav = true);
      }
    });
    _load();
  }

  Future<void> _load() async {
    _data = await StorageService().loadAll();
    setState(() => _loading = false);
  }

  @override
  void dispose() {
    _scrollController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      body: _todayView(),
      floatingActionButton: _nav == 0
          ? FloatingActionButton.extended(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RoutineBuilderScreen())),
              backgroundColor: const Color(0xFF818CF8),
              icon: const Icon(Icons.add),
              label: const Text('Add'),
              shape: const StadiumBorder(),
            )
          : null,
      bottomNavigationBar: _showBottomNav
          ? NavigationBar(
              selectedIndex: _nav,
              onDestinationSelected: (i) => setState(() => _nav = i),
              backgroundColor: Theme.of(context).scaffoldBackgroundColor.withOpacity(0.9),
              indicatorColor: const Color(0xFF818CF8).withOpacity(0.2),
              elevation: 0,
              destinations: const [
                NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home_filled, color: Color(0xFF818CF8)), label: 'Today'),
                NavigationDestination(icon: Icon(Icons.book_outlined), selectedIcon: Icon(Icons.book, color: Color(0xFF818CF8)), label: 'Subjects'),
                NavigationDestination(icon: Icon(Icons.menu_book_outlined), selectedIcon: Icon(Icons.menu_book, color: Color(0xFF818CF8)), label: 'Chapters'),
                NavigationDestination(icon: Icon(Icons.bar_chart_outlined), selectedIcon: Icon(Icons.bar_chart, color: Color(0xFF818CF8)), label: 'Stats'),
                NavigationDestination(icon: Icon(Icons.settings_outlined), selectedIcon: Icon(Icons.settings, color: Color(0xFF818CF8)), label: 'Settings'),
              ],
            )
          : null,
    );
  }

  Widget _todayView() {
    final profile = _data.profile;
    final today = DateTime.now();
    final weekday = today.weekday;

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
      controller: _scrollController,
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
            child: Row(
              children: [
                const Text('Good morning', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
                const SizedBox(width: 8),
                Text(
                  profile.educationLevel == 'HSC' ? '${profile.stream} HSC' : 'SSC',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF818CF8)),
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
                gradient: const LinearGradient(colors: [Color(0xFF818CF8), Color(0xFFA855F7)]),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(color: const Color(0xFF818CF8).withOpacity(0.35), blurRadius: 24, spreadRadius: 0),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Exam Countdown', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                        const SizedBox(height: 6),
                        Text(
                          daysLeft >= 0 ? '$daysLeft days left' : 'Exam started',
                          style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w900),
                        ),
                        Text(
                          profile.examDate == null ? 'Set your exam date in Settings' : '${profile.examDate?.day}/${profile.examDate?.month}/${profile.examDate?.year}',
                          style: const TextStyle(fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: 64,
                    height: 64,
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
                const Text('Today', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                TextButton.icon(
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RoutineBuilderScreen())),
                  icon: const Icon(Icons.edit_calendar, size: 18),
                  label: const Text('Routine'),
                  style: TextButton.styleFrom(foregroundColor: const Color(0xFF818CF8)),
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
                    Icon(Icons.event_busy, size: 64, color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.3)),
                    const SizedBox(height: 16),
                    Text('No blocks scheduled for today', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    Text('Add your first routine or study session.', style: TextStyle(fontSize: 14, color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.5))),
                  ],
                ),
              ),
            ),
          ),
        ...todayRoutine.map((b) => _blockCard(b)),
        ...todaySessions.map((s) => _sessionCard(s)),
        const SliverToBoxAdapter(child: SizedBox(height: 100)),
      ],
    );
  }

  Widget _blockCard(RoutineBlock b) {
    final subject = _data.subjects.firstWhere((s) => s.id == b.subjectId, orElse: () => Subject(id: '', name: 'Routine', level: 'SSC', color: '#818cf8'));
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          border: Border.all(color: Colors.white12),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: Color(int.parse('0xFF${subject.color}')).withOpacity(0.2),
              child: Text(b.icon.isNotEmpty ? b.icon.substring(0, 1) : 'A', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(b.title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 2),
                  Text(
                    '${b.startHour.toString().padLeft(2, '0')}:${b.startMinute.toString().padLeft(2, '0')} - ${b.endHour.toString().padLeft(2, '0')}:${b.endMinute.toString().padLeft(2, '0')}  •  ${subject.name}',
                    style: const TextStyle(fontSize: 12),
                  ),
                ],
              ),
            ),
            Checkbox(value: false, onChanged: (_) {}, activeColor: const Color(0xFF818CF8)),
          ],
        ),
      ),
    );
  }

  Widget _sessionCard(StudySession s) {
    final subject = _data.subjects.firstWhere((sub) => sub.id == s.subjectId, orElse: () => Subject(id: '', name: 'Study', level: 'SSC', color: '#818cf8'));
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          border: Border.all(color: Colors.white12),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: Color(int.parse('0xFF${subject.color}')).withOpacity(0.2),
              child: Text(s.chapterId != null ? 'C' : 'S', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(s.title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 2),
                  Text(
                    '${s.startHour.toString().padLeft(2, '0')}:${s.startMinute.toString().padLeft(2, '0')} • ${s.durationMinutes} min • ${subject.name}',
                    style: const TextStyle(fontSize: 12),
                  ),
                ],
              ),
            ),
            Checkbox(value: s.isCompleted, onChanged: (_) {}, activeColor: const Color(0xFF818CF8)),
            const SizedBox(width: 8),
            IconButton(
              icon: const Icon(Icons.timer, size: 20, color: Color(0xFF818CF8)),
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => FocusTimerScreen(session: s))),
            ),
          ],
        ),
      ),
    );
  }
}
