import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../data/curriculum.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import '../widgets/forms.dart';

class StatsTab extends StatelessWidget {
  final VoidCallback onMenu;
  const StatsTab({super.key, required this.onMenu});

  @override
  Widget build(BuildContext context) {
    final ctrl = AppController.instance;
    return ListenableBuilder(
      listenable: ctrl,
      builder: (context, _) {
        final totalMin = ctrl.totalStudiedMinutes;
        final week = ctrl.weekMinutes(DateTime.now());
        final weekTotal = week.fold<int>(0, (a, b) => a + b);
        final maxWeek = week.fold<int>(0, (a, b) => a > b ? a : b);
        final syllabus = (ctrl.syllabusProgress * 100).round();
        final weakest = ctrl.weakestSubject();
        final exam = ctrl.profile?.examDate;
        final hasAnything = totalMin > 0 || ctrl.doneChapters > 0 || ctrl.completedSessions > 0;
        final muted = Theme.of(context).colorScheme.onSurface.withOpacity(0.55);

        return Scaffold(
          appBar: AppBar(
            leading: IconButton(
              icon: const Icon(Icons.menu_rounded),
              onPressed: onMenu,
              tooltip: 'Menu',
            ),
            title: const Text('Stats', style: TextStyle(fontWeight: FontWeight.w800)),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 110),
            children: [
              Text(
                'Your progress at a glance',
                style: TextStyle(fontSize: 13.5, color: muted),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(child: _statCard(context, Icons.schedule_rounded, 'Studied', minutesLabel(totalMin), AppColors.primary)),
                  const SizedBox(width: 12),
                  Expanded(child: _statCard(context, Icons.local_fire_department_rounded, 'Day streak', '${ctrl.streakDays} days', const Color(0xFFF97316))),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: _statCard(context, Icons.check_circle_rounded, 'Sessions done', '${ctrl.completedSessions}', const Color(0xFF22C55E))),
                  const SizedBox(width: 12),
                  Expanded(child: _statCard(context, Icons.menu_book_rounded, 'Syllabus', '$syllabus%', const Color(0xFF38BDF8))),
                ],
              ),
              const SizedBox(height: 20),
              Entrance(
                child: GloomyCard(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Expanded(
                            child: Text('This week', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
                          ),
                          Chip(
                            avatar: const Icon(Icons.date_range_rounded, size: 15),
                            label: Text(minutesLabel(weekTotal)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text('Completed study minutes, Monday to Sunday.',
                          style: TextStyle(fontSize: 12.5, color: muted)),
                      const SizedBox(height: 22),
                      SizedBox(
                        height: 150,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: List.generate(7, (i) {
                            final v = week[i];
                            final h = maxWeek == 0 ? 6.0 : 10 + (v / maxWeek) * 104;
                            final isToday = i == DateTime.now().weekday - 1;
                            return Expanded(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  if (v > 0)
                                    Text(minutesLabel(v),
                                        style: TextStyle(
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w800,
                                          color: isToday ? AppColors.primary : muted,
                                        )),
                                  const SizedBox(height: 5),
                                  AnimatedContainer(
                                    duration: Duration(milliseconds: 500 + i * 70),
                                    curve: Curves.easeOutCubic,
                                    height: h,
                                    margin: const EdgeInsets.symmetric(horizontal: 5),
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [
                                          AppColors.primary,
                                          AppColors.secondary.withOpacity(0.75),
                                        ],
                                        begin: Alignment.bottomCenter,
                                        end: Alignment.topCenter,
                                      ),
                                      borderRadius: BorderRadius.circular(10),
                                      color: AppColors.primary.withOpacity(0.22),
                                    ),
                                  ),
                                  const SizedBox(height: 7),
                                  Text(
                                    DateFormat('EEE').format(DateTime(2024, 1, 1 + i)),
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: isToday ? FontWeight.w900 : FontWeight.w600,
                                      color: isToday ? AppColors.primary : muted,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const SectionHeader(
                title: 'Syllabus by subject',
                subtitle: 'Chapters you ticked off, per subject.',
              ),
              GloomyCard(
                padding: const EdgeInsets.all(18),
                child: Column(
                  children: [
                    for (var i = 0; i < ctrl.subjects.length; i++) ...[
                      _subjectRow(context, ctrl, ctrl.subjects[i]),
                      if (i != ctrl.subjects.length - 1) const SizedBox(height: 14),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 20),
              const SectionHeader(
                title: 'Study time by subject',
                subtitle: 'Minutes from completed sessions & focus timer.',
              ),
              GloomyCard(
                padding: const EdgeInsets.all(18),
                child: Column(
                  children: [
                    for (var i = 0; i < ctrl.subjects.length; i++) ...[
                      _timeRow(context, ctrl, ctrl.subjects[i]),
                      if (i != ctrl.subjects.length - 1) const SizedBox(height: 14),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 20),
              if (exam != null)
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF5B63D6), Color(0xFF8B5CF6)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.hourglass_top_rounded, color: Colors.white),
                          SizedBox(width: 10),
                          Text('Exam outlook',
                              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 16)),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        _examOutlook(ctrl, exam, weakest),
                        style: const TextStyle(color: Colors.white, fontSize: 14, height: 1.45),
                      ),
                    ],
                  ),
                )
              else
                GloomyCard(
                  onTap: () => _pickExamDate(context, ctrl),
                  child: Row(
                    children: [
                      const Icon(Icons.event_rounded, color: AppColors.primary),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Set your exam date', style: TextStyle(fontWeight: FontWeight.w800)),
                            Text('See a personalised outlook here.', style: TextStyle(fontSize: 12.5)),
                          ],
                        ),
                      ),
                      const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                    ],
                  ),
                ),
              if (!hasAnything) ...[
                const SizedBox(height: 20),
                EmptyState(
                  icon: Icons.insights_rounded,
                  title: 'No data yet',
                  subtitle: 'Complete a study session or tick off a chapter and your stats will light up here.',
                  action: FilledButton.icon(
                    onPressed: () => showSessionSheet(context, presetDate: DateTime.now()),
                    icon: const Icon(Icons.menu_book_rounded),
                    label: const Text('Plan first session'),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  String _examOutlook(AppController ctrl, DateTime exam, SubjectDef? weakest) {
    final today = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);
    final examDay = DateTime(exam.year, exam.month, exam.day);
    final days = examDay.difference(today).inDays;
    final syllabus = (ctrl.syllabusProgress * 100).round();
    final buffer = StringBuffer();
    if (days < 0) {
      buffer.write('Your exam date has passed. Update it in Settings if your schedule changed.');
    } else if (days == 0) {
      buffer.write('Exam is today — all the best!');
    } else {
      buffer.write('$days days left. Syllabus is $syllabus% done.');
    }
    if (weakest != null) {
      final chs = ctrl.chaptersFor(weakest.id);
      final done = chs.where((c) => ctrl.isChapterDone(c.id)).length;
      buffer.write(
        ' Weakest area: ${weakest.name} ($done/${chs.length} chapters). Give it extra slots this week.',
      );
    } else if (days > 0) {
      buffer.write(' Every subject is fully ticked off — switch to revision and mock tests.');
    }
    return buffer.toString();
  }

  Future<void> _pickExamDate(BuildContext context, AppController ctrl) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: ctrl.profile?.examDate ?? DateTime.now().add(const Duration(days: 60)),
      firstDate: DateTime.now().subtract(const Duration(days: 7)),
      lastDate: DateTime.now().add(const Duration(days: 365 * 3)),
    );
    if (picked != null) await ctrl.setExamDate(picked);
  }

  Widget _statCard(BuildContext context, IconData icon, String title, String value, Color color) {
    return GloomyCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(color: color.withOpacity(0.16), borderRadius: BorderRadius.circular(14)),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(height: 12),
          Text(title, style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.55))),
          const SizedBox(height: 2),
          Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
        ],
      ),
    );
  }

  Widget _subjectRow(BuildContext context, AppController ctrl, SubjectDef s) {
    final chs = ctrl.chaptersFor(s.id);
    final done = chs.where((c) => ctrl.isChapterDone(c.id)).length;
    final pct = chs.isEmpty ? 0.0 : done / chs.length;
    final color = subjectColor(s);
    return Row(
      children: [
        SubjectAvatar(subject: s, size: 38),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(s.name, maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800)),
              const SizedBox(height: 5),
              AnimatedBar(value: pct, color: color, height: 7),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Text('$done/${chs.length}',
            style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: color)),
      ],
    );
  }

  Widget _timeRow(BuildContext context, AppController ctrl, SubjectDef s) {
    final mins = ctrl.minutesBySubject(s.id);
    final total = ctrl.totalStudiedMinutes;
    final pct = total == 0 ? 0.0 : mins / total;
    final color = subjectColor(s);
    return Row(
      children: [
        SubjectAvatar(subject: s, size: 38),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(s.name, maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800)),
              const SizedBox(height: 5),
              AnimatedBar(value: pct, color: color, height: 7),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Text(minutesLabel(mins),
            style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: color)),
      ],
    );
  }
}
