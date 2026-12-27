import 'package:flutter/material.dart';
import '../services/storage_service.dart';
import '../models/student_profile.dart';
import '../models/subject.dart';
import 'home_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  int _page = 0;
  String? _level;
  String? _stream;
  String? _board;
  DateTime? _examDate;
  final PageController _pc = PageController();

  final List<Map<String, dynamic>> _pages = [
    {'title': 'Welcome to Flow', 'subtitle': 'Build your daily routine and master SSC / HSC subjects.', 'icon': Icons.school},
    {'title': 'Which exam?', 'subtitle': 'Choose SSC or HSC.', 'icon': Icons.assignment},
    {'title': 'Select Stream', 'subtitle': 'HSC students pick their stream.', 'icon': Icons.science},
    {'title': 'Board (Optional)', 'subtitle': 'Enter your education board.', 'icon': Icons.location_city},
    {'title': 'Exam Date', 'subtitle': 'Pick your exam start date.', 'icon': Icons.event},
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView(
                controller: _pc,
                onPageChanged: (i) => setState(() => _page = i),
                children: [
                  _welcomePage(theme),
                  _levelPage(theme),
                  _streamPage(theme),
                  _boardPage(theme),
                  _examDatePage(theme),
                ],
              ),
            ),
            _navBar(theme),
          ],
        ),
      ),
    );
  }

  Widget _welcomePage(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 110,
            height: 110,
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFF818CF8), Color(0xFFA855F7)]),
              borderRadius: BorderRadius.circular(30),
              boxShadow: [
                BoxShadow(color: const Color(0xFF818CF8).withOpacity(0.4), blurRadius: 30, spreadRadius: 2),
              ],
            ),
            child: const Icon(Icons.study_filled, size: 56, color: Colors.white),
          ),
          const SizedBox(height: 28),
          const Text('Flow', style: TextStyle(fontSize: 40, fontWeight: FontWeight.w900, letterSpacing: -1)),
          const SizedBox(height: 12),
          Text(
            'Build your daily routine and master SSC / HSC subjects.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16, color: theme.textTheme.bodyMedium?.color?.withOpacity(0.6)),
          ),
        ],
      ),
    );
  }

  Widget _levelPage(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const SizedBox(height: 40),
          Text('Which exam are you preparing for?', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
          const SizedBox(height: 24),
          Expanded(
            child: Row(
              children: [
                _choiceCard(theme, 'SSC', 'Secondary School', Icons.school, 'SSC'),
                const SizedBox(width: 12),
                _choiceCard(theme, 'HSC', 'Higher Secondary', Icons.school_outlined, 'HSC'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _choiceCard(ThemeData theme, String label, String sub, IconData icon, String value) {
    final selected = _level == value;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _level = value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: selected ? const Color(0xFF818CF8).withOpacity(0.15) : theme.cardColor,
            border: Border.all(color: selected ? const Color(0xFF818CF8) : Colors.white12, width: 2),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 40, color: selected ? const Color(0xFF818CF8) : theme.textTheme.bodyMedium?.color?.withOpacity(0.5)),
              const SizedBox(height: 12),
              Text(label, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: selected ? const Color(0xFF818CF8) : Colors.white)),
              Text(sub, style: TextStyle(fontSize: 12, color: theme.textTheme.bodyMedium?.color?.withOpacity(0.5))),
            ],
          ),
        ),
      ),
    );
  }

  Widget _streamPage(ThemeData theme) {
    if (_level != 'HSC') {
      WidgetsBinding.instance.addPostFrameCallback((_) => _pc.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.ease));
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const SizedBox(height: 40),
          const Text('Select your stream', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
          const SizedBox(height: 24),
          Expanded(
            child: ListView(
              children: [
                _streamTile(theme, 'Science', 'Physics, Chemistry, Biology / Higher Math', Icons.science, 'Science'),
                _streamTile(theme, 'Commerce', 'Accounting, Finance, Business, Economics', Icons.business, 'Commerce'),
                _streamTile(theme, 'Arts / Humanities', 'History, Geography, Civics, Economics', Icons.people, 'Arts'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _streamTile(ThemeData theme, String title, String sub, IconData icon, String value) {
    final selected = _stream == value;
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 8),
      leading: Container(
        width: 52,
        height: 52,
        decoration: BoxDecoration(color: selected ? const Color(0xFF818CF8) : theme.cardColor, borderRadius: BorderRadius.circular(14)),
        child: Icon(icon, color: selected ? Colors.white : theme.textTheme.bodyMedium?.color?.withOpacity(0.5)),
      ),
      title: Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
      subtitle: Text(sub, style: TextStyle(color: theme.textTheme.bodyMedium?.color?.withOpacity(0.5))),
      trailing: selected ? const Icon(Icons.check_circle, color: Color(0xFF818CF8)) : null,
      onTap: () => setState(() => _stream = value),
    );
  }

  Widget _boardPage(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 40),
          const Text('Education board (optional)', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
          const SizedBox(height: 16),
          TextField(
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: 'e.g. Dhaka, Rajshahi, CBSE, FBISE',
              hintStyle: TextStyle(color: theme.textTheme.bodyMedium?.color?.withOpacity(0.5)),
              filled: true,
              fillColor: theme.cardColor,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            ),
            onChanged: (v) => setState(() => _board = v.isEmpty ? null : v),
          ),
          const Spacer(),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: _level != null ? () => _pc.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.ease) : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: _level != null ? const Color(0xFF818CF8) : Colors.white12,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                elevation: 0,
              ),
              child: const Text('Continue', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _examDatePage(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 40),
          const Text('When is your exam?', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          Text('Pick your exam start date manually.', style: TextStyle(fontSize: 14, color: theme.textTheme.bodyMedium?.color?.withOpacity(0.5))),
          const SizedBox(height: 24),
          Center(
            child: Column(
              children: [
                Icon(Icons.event, size: 64, color: const Color(0xFF818CF8).withOpacity(0.3)),
                const SizedBox(height: 16),
                Text(
                  _examDate == null ? 'Not set' : '${_examDate!.day}/${_examDate!.month}/${_examDate!.year}',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: _examDate == null ? theme.textTheme.bodyMedium?.color?.withOpacity(0.5) : Colors.white),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: OutlinedButton(
                    onPressed: () async {
                      final picked = await showDatePicker(
                        context: context,
                        firstDate: DateTime.now(),
                        lastDate: DateTime.now().add(const Duration(days: 730)),
                        initialDate: DateTime.now().add(const Duration(days: 90)),
                        builder: (context, child) => Theme(data: ThemeData.dark(), child: child!),
                      );
                      if (picked != null) setState(() => _examDate = picked);
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: BorderSide(color: Colors.white24),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    child: const Text('Choose date'),
                  ),
                ),
              ],
            ),
          ),
          const Spacer(),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: _finish,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF818CF8),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                elevation: 0,
              ),
              child: const Text('Start Flow', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Future<void> _finish() async {
    final profile = StudentProfile(
      educationLevel: _level!,
      stream: _level == 'HSC' ? _stream : null,
      board: _board,
      examDate: _examDate,
      createdAt: DateTime.now(),
    );
    await StorageService().saveAll(
      profile: profile,
      subjects: _defaultSubjects(),
      chapters: [],
      formulas: [],
      sessions: [],
      routine: [],
    );
    if (!mounted) return;
    Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const HomeScreen()));
  }

  List<Subject> _defaultSubjects() {
    if (_level == 'HSC') {
      if (_stream == 'Commerce') {
        return [
          const Subject(id: 'hsc_bangla', name: 'Bangla', level: 'HSC', stream: 'Commerce', color: '#ef4444', isCompulsory: true),
          const Subject(id: 'hsc_english', name: 'English', level: 'HSC', stream: 'Commerce', color: '#3b82f6', isCompulsory: true),
          const Subject(id: 'hsc_ict', name: 'ICT', level: 'HSC', stream: 'Commerce', color: '#64748b', isCompulsory: true),
          const Subject(id: 'hsc_accounting', name: 'Accounting', level: 'HSC', stream: 'Commerce', color: '#a855f7', isCompulsory: true),
          const Subject(id: 'hsc_finance', name: 'Finance', level: 'HSC', stream: 'Commerce', color: '#f97316', isCompulsory: true),
          const Subject(id: 'hsc_business', name: 'Business Management', level: 'HSC', stream: 'Commerce', color: '#14b8a6', isCompulsory: true),
          const Subject(id: 'hsc_economics', name: 'Economics', level: 'HSC', stream: 'Commerce', color: '#10b981', isCompulsory: true),
        ];
      } else if (_stream == 'Arts') {
        return [
          const Subject(id: 'hsc_bangla', name: 'Bangla', level: 'HSC', stream: 'Arts', color: '#ef4444', isCompulsory: true),
          const Subject(id: 'hsc_english', name: 'English', level: 'HSC', stream: 'Arts', color: '#3b82f6', isCompulsory: true),
          const Subject(id: 'hsc_ict', name: 'ICT', level: 'HSC', stream: 'Arts', color: '#64748b', isCompulsory: true),
          const Subject(id: 'hsc_history', name: 'History', level: 'HSC', stream: 'Arts', color: '#a855f7', isCompulsory: true),
          const Subject(id: 'hsc_geography', name: 'Geography', level: 'HSC', stream: 'Arts', color: '#f97316', isCompulsory: true),
          const Subject(id: 'hsc_civics', name: 'Civics', level: 'HSC', stream: 'Arts', color: '#14b8a6', isCompulsory: true),
          const Subject(id: 'hsc_economics', name: 'Economics', level: 'HSC', stream: 'Arts', color: '#10b981', isCompulsory: true),
          const Subject(id: 'hsc_socialwork', name: 'Social Work', level: 'HSC', stream: 'Arts', color: '#64748b', isCompulsory: true),
        ];
      } else {
        return [
          const Subject(id: 'hsc_bangla', name: 'Bangla', level: 'HSC', stream: 'Science', color: '#ef4444', isCompulsory: true),
          const Subject(id: 'hsc_english', name: 'English', level: 'HSC', stream: 'Science', color: '#3b82f6', isCompulsory: true),
          const Subject(id: 'hsc_ict', name: 'ICT', level: 'HSC', stream: 'Science', color: '#64748b', isCompulsory: true),
          const Subject(id: 'hsc_physics', name: 'Physics', level: 'HSC', stream: 'Science', color: '#a855f7', isCompulsory: true),
          const Subject(id: 'hsc_chemistry', name: 'Chemistry', level: 'HSC', stream: 'Science', color: '#f97316', isCompulsory: true),
          const Subject(id: 'hsc_biology', name: 'Biology', level: 'HSC', stream: 'Science', color: '#14b8a6', isCompulsory: true),
          const Subject(id: 'hsc_hmath', name: 'Higher Math', level: 'HSC', stream: 'Science', color: '#10b981', isCompulsory: true),
        ];
      }
    }
    return [
      const Subject(id: 'ssc_bangla1', name: 'Bangla 1st Paper', level: 'SSC', color: '#ef4444', isCompulsory: true),
      const Subject(id: 'ssc_bangla2', name: 'Bangla 2nd Paper', level: 'SSC', color: '#ef4444', isCompulsory: true),
      const Subject(id: 'ssc_english1', name: 'English 1st Paper', level: 'SSC', color: '#3b82f6', isCompulsory: true),
      const Subject(id: 'ssc_english2', name: 'English 2nd Paper', level: 'SSC', color: '#3b82f6', isCompulsory: true),
      const Subject(id: 'ssc_math', name: 'Mathematics', level: 'SSC', color: '#10b981', isCompulsory: true),
      const Subject(id: 'ssc_science', name: 'Science', level: 'SSC', color: '#f59e0b', isCompulsory: true),
      const Subject(id: 'ssc_bgs', name: 'Bangladesh & Global Studies', level: 'SSC', color: '#8b5cf6', isCompulsory: true),
      const Subject(id: 'ssc_religion', name: 'Religion', level: 'SSC', color: '#14b8a6', isCompulsory: true),
      const Subject(id: 'ssc_ict', name: 'ICT', level: 'SSC', color: '#64748b', isCompulsory: true),
      const Subject(id: 'ssc_peh', name: 'Physical Education & Health', level: 'SSC', color: '#f97316', isCompulsory: true),
    ];
  }

  Widget _navBar(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
      child: Row(
        children: [
          Text('Page ${_page + 1} / 5', style: TextStyle(color: theme.textTheme.bodyMedium?.color?.withOpacity(0.5), fontSize: 12)),
          const Spacer(),
          if (_page > 0)
            TextButton(
              onPressed: () => _pc.previousPage(duration: const Duration(milliseconds: 300), curve: Curves.ease),
              child: const Text('Back', style: TextStyle(color: Colors.white70)),
            ),
          const SizedBox(width: 12),
          ElevatedButton(
            onPressed: _page == 4 ? _finish : () => _pc.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.ease),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF818CF8),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: Text(_page == 4 ? 'Finish' : 'Next'),
          ),
        ],
      ),
    );
  }
}
