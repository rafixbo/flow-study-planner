import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../models/student_profile.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import 'home_screen.dart';

class OnboardingScreen extends StatefulWidget {
  /// True when opened from Settings to change level/stream/board/date.
  final bool isEditingProfile;
  const OnboardingScreen({super.key, this.isEditingProfile = false});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pc = PageController();
  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _boardCtrl = TextEditingController();
  int _page = 0;
  String? _level;
  String? _stream;
  DateTime? _examDate;

  static const _boards = [
    'Dhaka', 'Chattogram', 'Rajshahi', 'Cumilla', 'Sylhet',
    'Barishal', 'Khulna', 'Mymensingh', 'Dinajpur', 'Jashore',
  ];

  List<String> get _steps {
    final steps = ['welcome', 'level'];
    if (_level == 'HSC') steps.add('stream');
    steps.addAll(['board', 'exam']);
    return steps;
  }

  String get _currentStep => _steps[_page.clamp(0, _steps.length - 1)];
  bool get _isLast => _page == _steps.length - 1;

  bool get _canContinue {
    switch (_currentStep) {
      case 'level':
        return _level != null;
      case 'stream':
        return _stream != null;
      default:
        return true;
    }
  }

  @override
  void initState() {
    super.initState();
    final p = AppController.instance.profile;
    if (widget.isEditingProfile && p != null) {
      _level = p.educationLevel;
      _stream = p.stream;
      _examDate = p.examDate;
      _nameCtrl.text = p.studentName ?? '';
      _boardCtrl.text = p.board ?? '';
      // Jump straight to the level step so the old choices can be reviewed.
      _page = 1;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _pc.jumpToPage(1);
      });
    }
  }

  @override
  void dispose() {
    _pc.dispose();
    _nameCtrl.dispose();
    _boardCtrl.dispose();
    super.dispose();
  }

  void _selectLevel(String v) {
    setState(() {
      _level = v;
      if (v != 'HSC') _stream = null;
    });
    HapticFeedback.selectionClick();
    // If the step list shrank under us, step back to safety.
    if (_page >= _steps.length) {
      _page = _steps.length - 1;
      _pc.jumpToPage(_page);
    }
  }

  void _next() {
    if (!_canContinue) return;
    HapticFeedback.selectionClick();
    if (_isLast) {
      _finish();
    } else {
      _pc.nextPage(duration: const Duration(milliseconds: 380), curve: Curves.easeOutCubic);
    }
  }

  void _back() {
    _pc.previousPage(duration: const Duration(milliseconds: 320), curve: Curves.easeOutCubic);
  }

  Future<void> _finish() async {
    if (_level == null) return;
    if (_level == 'HSC' && _stream == null) return;
    final ctrl = AppController.instance;
    final profile = StudentProfile(
      educationLevel: _level!,
      stream: _level == 'HSC' ? _stream : null,
      board: _boardCtrl.text.trim().isEmpty ? null : _boardCtrl.text.trim(),
      studentName: _nameCtrl.text.trim().isEmpty ? null : _nameCtrl.text.trim(),
      examDate: _examDate,
      createdAt: ctrl.profile?.createdAt ?? DateTime.now(),
    );
    if (widget.isEditingProfile) {
      await ctrl.updateProfile(profile);
      if (!mounted) return;
      Navigator.pop(context);
      showAppSnack(context, 'Profile updated');
    } else {
      await ctrl.completeOnboarding(profile);
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final steps = _steps;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: Row(
                children: [
                  const Icon(Icons.auto_stories_rounded, color: AppColors.primary),
                  const SizedBox(width: 8),
                  const Text('Flow', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
                  const Spacer(),
                  Text(
                    '${_page + 1} / ${steps.length}',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: List.generate(
                  steps.length,
                  (i) => Expanded(
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      height: 5,
                      margin: EdgeInsets.only(right: i == steps.length - 1 ? 0 : 6),
                      decoration: BoxDecoration(
                        color: i <= _page
                            ? AppColors.primary
                            : Theme.of(context).colorScheme.onSurface.withOpacity(0.14),
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: PageView(
                controller: _pc,
                onPageChanged: (i) => setState(() => _page = i),
                children: steps.map(_buildStep).toList(),
              ),
            ),
            _stickyFooter(),
          ],
        ),
      ),
    );
  }

  Widget _buildStep(String step) {
    switch (step) {
      case 'level':
        return _levelStep();
      case 'stream':
        return _streamStep();
      case 'board':
        return _boardStep();
      case 'exam':
        return _examStep();
      default:
        return _welcomeStep();
    }
  }

  Widget _stepShell({required String title, required String subtitle, required Widget child}) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900, height: 1.15)),
          const SizedBox(height: 8),
          Text(subtitle,
              style: TextStyle(
                fontSize: 14.5,
                height: 1.45,
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
              )),
          const SizedBox(height: 28),
          child,
        ],
      ),
    );
  }

  Widget _welcomeStep() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 104,
            height: 104,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF8B93F8), Color(0xFFB79CFF)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(30),
              boxShadow: [
                BoxShadow(color: AppColors.primary.withOpacity(0.4), blurRadius: 28, spreadRadius: 2),
              ],
            ),
            child: const Icon(Icons.auto_stories_rounded, size: 52, color: Colors.white),
          ),
          const SizedBox(height: 28),
          const Text('Your board-exam companion',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 27, fontWeight: FontWeight.w900, height: 1.15)),
          const SizedBox(height: 12),
          Text(
            'Build a daily routine, study chapter by chapter with formulas, track your countdown — all in one calm planner.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 15,
              height: 1.5,
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.62),
            ),
          ),
          const SizedBox(height: 26),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: const [
              Chip(avatar: Icon(Icons.schedule_rounded, size: 16), label: Text('Daily routine')),
              Chip(avatar: Icon(Icons.menu_book_rounded, size: 16), label: Text('Chapters & formulas')),
              Chip(avatar: Icon(Icons.timer_rounded, size: 16), label: Text('Focus timer')),
              Chip(avatar: Icon(Icons.event_rounded, size: 16), label: Text('Exam countdown')),
            ],
          ),
        ],
      ),
    );
  }

  Widget _levelStep() {
    return _stepShell(
      title: 'Which exam are\nyou preparing for?',
      subtitle: 'We will load only your subjects, chapters and formulas — SSC students see SSC content, HSC students see HSC content.',
      child: Row(
        children: [
          Expanded(child: _bigChoice('SSC', 'Classes 9–10', Icons.school_rounded, _level == 'SSC', () => _selectLevel('SSC'))),
          const SizedBox(width: 14),
          Expanded(child: _bigChoice('HSC', 'Classes 11–12', Icons.account_balance_rounded, _level == 'HSC', () => _selectLevel('HSC'))),
        ],
      ),
    );
  }

  Widget _bigChoice(String label, String sub, IconData icon, bool selected, VoidCallback onTap) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 14),
          decoration: BoxDecoration(
            color: selected
                ? AppColors.primary.withOpacity(0.16)
                : (dark ? AppColors.surface : Colors.white),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: selected ? AppColors.primary : (dark ? AppColors.outline : AppColors.outlineLight),
              width: selected ? 2 : 1,
            ),
          ),
          child: Column(
            children: [
              Icon(icon, size: 44, color: selected ? AppColors.primary : null),
              const SizedBox(height: 12),
              Text(label, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
              const SizedBox(height: 4),
              Text(sub, style: TextStyle(fontSize: 12.5, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.55))),
              const SizedBox(height: 10),
              AnimatedOpacity(
                opacity: selected ? 1 : 0,
                duration: const Duration(milliseconds: 200),
                child: const Icon(Icons.check_circle_rounded, color: AppColors.primary, size: 22),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _streamStep() {
    Widget tile(String value, String title, String sub, IconData icon) {
      final selected = _stream == value;
      final dark = Theme.of(context).brightness == Brightness.dark;
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () {
              setState(() => _stream = value);
              HapticFeedback.selectionClick();
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: selected
                    ? AppColors.primary.withOpacity(0.16)
                    : (dark ? AppColors.surface : Colors.white),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: selected ? AppColors.primary : (dark ? AppColors.outline : AppColors.outlineLight),
                  width: selected ? 2 : 1,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: selected ? AppColors.primary : AppColors.primary.withOpacity(0.14),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(icon, color: selected ? Colors.white : AppColors.primary),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                        Text(sub, style: TextStyle(fontSize: 12.5, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.55))),
                      ],
                    ),
                  ),
                  if (selected) const Icon(Icons.check_circle_rounded, color: AppColors.primary),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return _stepShell(
      title: 'Select your\nHSC stream',
      subtitle: 'Subjects will be loaded for this stream only.',
      child: Column(
        children: [
          tile('Science', 'Science', 'Physics · Chemistry · Biology / Higher Math', Icons.science_rounded),
          tile('Commerce', 'Commerce', 'Accounting · Finance · Business · Economics', Icons.storefront_rounded),
          tile('Arts', 'Arts / Humanities', 'History · Geography · Civics · Social Work', Icons.public_rounded),
        ],
      ),
    );
  }

  Widget _boardStep() {
    return _stepShell(
      title: 'Almost there',
      subtitle: 'Your name and board help personalise your planner. Both are optional.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _nameCtrl,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'Your name (optional)',
              hintText: 'e.g. Arif',
              prefixIcon: Icon(Icons.person_rounded),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _boardCtrl,
            decoration: const InputDecoration(
              labelText: 'Education board (optional)',
              hintText: 'Type or pick below',
              prefixIcon: Icon(Icons.location_city_rounded),
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _boards.map((b) {
              final selected = _boardCtrl.text.trim() == b;
              return ChoiceChip(
                label: Text(b),
                selected: selected,
                onSelected: (_) {
                  setState(() => _boardCtrl.text = selected ? '' : b);
                },
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _examStep() {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return _stepShell(
      title: 'When is your\nexam?',
      subtitle: 'Pick your exam start date. You will see a live countdown on the home screen — and you can change it anytime in Settings.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: dark ? AppColors.surface : Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: dark ? AppColors.outline : AppColors.outlineLight),
            ),
            child: Column(
              children: [
                Icon(Icons.event_rounded, size: 52, color: AppColors.primary.withOpacity(0.85)),
                const SizedBox(height: 14),
                if (_examDate == null) ...[
                  const Text('No date set yet', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 4),
                  Text('Tap below to choose your exam day.',
                      style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.55))),
                ] else ...[
                  Text(
                    DateFormat('d MMMM yyyy').format(_examDate!),
                    style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    DateFormat('EEEE').format(_examDate!),
                    style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.55)),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${_examDate!.difference(DateTime.now()).inDays} days to go',
                    style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w800),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.tonalIcon(
            onPressed: _pickExamDate,
            icon: const Icon(Icons.calendar_month_rounded),
            label: Text(_examDate == null ? 'Choose exam date' : 'Change date'),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
          ),
          if (_examDate != null)
            TextButton(
              onPressed: () => setState(() => _examDate = null),
              child: const Text('Clear date'),
            ),
        ],
      ),
    );
  }

  Future<void> _pickExamDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _examDate ?? DateTime.now().add(const Duration(days: 90)),
      firstDate: DateTime.now().subtract(const Duration(days: 7)),
      lastDate: DateTime.now().add(const Duration(days: 365 * 3)),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: Theme.of(context).colorScheme.copyWith(primary: AppColors.primary),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _examDate = picked);
  }

  Widget _stickyFooter() {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: EdgeInsets.fromLTRB(20, 12, 20, 14 + MediaQuery.of(context).padding.bottom),
      decoration: BoxDecoration(
        color: (dark ? AppColors.bg : AppColors.bgLight),
        border: Border(top: BorderSide(color: (dark ? AppColors.outline : AppColors.outlineLight).withOpacity(0.6))),
      ),
      child: Row(
        children: [
          if (_page > 0)
            TextButton.icon(
              onPressed: _back,
              icon: const Icon(Icons.arrow_back_rounded),
              label: const Text('Back'),
            )
          else
            const SizedBox(width: 8),
          const Spacer(),
          if (_currentStep == 'exam')
            TextButton(
              onPressed: _finish,
              child: const Text('Skip for now'),
            ),
          const SizedBox(width: 8),
          AnimatedOpacity(
            opacity: _canContinue ? 1 : 0.45,
            duration: const Duration(milliseconds: 200),
            child: FilledButton.icon(
              onPressed: _canContinue ? _next : null,
              icon: Icon(_isLast ? Icons.rocket_launch_rounded : Icons.arrow_forward_rounded),
              label: Text(_isLast ? 'Start Flow' : 'Continue'),
              style: FilledButton.styleFrom(
                minimumSize: const Size(150, 52),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
