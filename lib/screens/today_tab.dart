import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../data/curriculum.dart';
import '../models/routine_block.dart';
import '../models/study_session.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import '../widgets/forms.dart';
import 'focus_timer_screen.dart';

class TodayTab extends StatefulWidget {
  final VoidCallback onMenu;
  final void Function(int tab) goTab;
  const TodayTab({super.key, required this.onMenu, required this.goTab});

  @override
  State<TodayTab> createState() => _TodayTabState();
}

class _TodayItem {
  final int startMinute;
  final String title;
  final String subtitle;
  final Color color;
  final bool done;
  final bool isStudy;
  final VoidCallback onToggle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onFocus;
  _TodayItem({
    required this.startMinute,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.done,
    required this.isStudy,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
    required this.onFocus,
  });
}

class _TodayTabState extends State<TodayTab> {
  final _ctrl = AppController.instance;
  late DateTime _selected;
  int _weekOffset = 0;
  Timer? _ticker;
  DateTime _now = DateTime.now();

  @override
  void initState() {
    super.initState();
    final n = DateTime.now();
    _selected = DateTime(n.year, n.month, n.day);
    _ticker = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  DateTime get _weekMonday {
    final base = _selected.add(Duration(days: _weekOffset * 7));
    return DateTime(base.year, base.month, base.day)
        .subtract(Duration(days: base.weekday - 1));
  }

  bool get _isToday {
    final n = DateTime.now();
    return _selected.year == n.year && _selected.month == n.month && _selected.day == n.day;
  }

  List<_TodayItem> _itemsFor(DateTime day) {
    final items = <_TodayItem>[];
    for (final b in _ctrl.routineOn(day.weekday)) {
      final subj = Curriculum.subjectById(b.subjectId);
      final chap = Curriculum.chapterById(b.chapterId);
      items.add(_TodayItem(
        startMinute: b.startMinute,
        title: b.title,
        subtitle: [
          b.rangeLabel,
          if (subj != null) subj.name,
          if (chap != null) 'Ch ${chap.number}: ${chap.name}',
          b.type == 'study' ? 'Study' : 'Routine',
        ].join('  •  '),
        color: subjectColor(subj),
        done: _ctrl.isRoutineDoneOn(b.id, day),
        isStudy: b.type == 'study',
        onToggle: () => _ctrl.toggleRoutineDone(b.id, day),
        onEdit: () => showRoutineSheet(context, existing: b),
        onDelete: () => _ctrl.deleteRoutine(b.id),
        onFocus: () {},
      ));
    }
    for (final s in _ctrl.sessionsOn(day)) {
      // Focus timer for a session needs the session object; the
      // onFocus closure below captures it directly.
      final subj = Curriculum.subjectById(s.subjectId);
      final chap = Curriculum.chapterById(s.chapterId);
      items.add(_TodayItem(
        startMinute: s.startMinute,
        title: s.title,
        subtitle: [
          '${s.startLabel} – ${s.endLabel}',
          minutesLabel(s.durationMinutes),
          if (subj != null) subj.name,
          if (chap != null) 'Ch ${chap.number}',
        ].join('  •  '),
        color: subjectColor(subj),
        done: s.isCompleted,
        isStudy: true,
        onToggle: () => _ctrl.toggleSession(s.id),
        onEdit: () => showSessionSheet(context, existing: s),
        onDelete: () => _ctrl.deleteSession(s.id),
        onFocus: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => FocusTimerScreen(session: s)),
        ),
      ));
    }
    items.sort((a, b) => a.startMinute.compareTo(b.startMinute));
    return items;
  }

  String get _greeting {
    final h = _now.hour;
    if (h < 12) return 'Good morning';
    if (h < 17) return 'Good afternoon';
    return 'Good evening';
  }

  Future<void> _pickExamDate(BuildContext context) async {
    final profile = _ctrl.profile;
    final picked = await showDatePicker(
      context: context,
      initialDate: profile?.examDate ?? DateTime.now().add(const Duration(days: 60)),
      firstDate: DateTime.now().subtract(const Duration(days: 7)),
      lastDate: DateTime.now().add(const Duration(days: 365 * 3)),
    );
    if (picked != null) {
      await _ctrl.setExamDate(picked);
      if (context.mounted) showAppSnack(context, 'Exam date saved');
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _ctrl,
      builder: (context, _) {
        final profile = _ctrl.profile;
        final items = _itemsFor(_selected);
        final dark = Theme.of(context).brightness == Brightness.dark;

        return RefreshIndicator(
          onRefresh: () async => _ctrl.load(),
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverAppBar(
                pinned: true,
                expandedHeight: 158,
                backgroundColor: Theme.of(context).scaffoldBackgroundColor,
                surfaceTintColor: Colors.transparent,
                leading: IconButton(
                  icon: const Icon(Icons.menu_rounded),
                  onPressed: widget.onMenu,
                  tooltip: 'Menu',
                ),
                flexibleSpace: FlexibleSpaceBar(
                  titlePadding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
                  title: const Text('Today',
                      style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900)),
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      Positioned(
                        top: -90,
                        right: -60,
                        child: Container(
                          width: 220,
                          height: 220,
                          decoration: BoxDecoration(
                            color: AppColors.primary.withOpacity(dark ? 0.16 : 0.10),
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 64, 20, 0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              profile?.studentName != null && profile!.studentName!.isNotEmpty
                                  ? '$_greeting, ${profile.studentName}'
                                  : _greeting,
                              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              DateFormat('EEEE, d MMMM yyyy').format(_selected),
                              style: TextStyle(
                                fontSize: 13,
                                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.55),
                              ),
                            ),
                            const SizedBox(height: 8),
                            if (profile != null)
                              Chip(
                                avatar: const Icon(Icons.school_rounded, size: 15),
                                label: Text([
                                  profile.levelLabel,
                                  if (profile.board != null) profile.board!,
                                ].join('  •  ')),
                                visualDensity: VisualDensity.compact,
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(child: _countdownCard(context, profileExamDate: profile?.examDate)),
              SliverPersistentHeader(
                pinned: true,
                delegate: StickyHeaderDelegate(height: 92, child: _weekStrip(context)),
              ),
              if (_isToday) ...[
                SliverToBoxAdapter(child: _nowNextCard(context, items)),
              ],
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 2),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          _isToday
                              ? 'Your schedule'
                              : DateFormat('EEEE, d MMM').format(_selected),
                          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                        ),
                      ),
                      TextButton.icon(
                        onPressed: _isToday
                            ? null
                            : () => setState(() {
                                  final n = DateTime.now();
                                  _selected = DateTime(n.year, n.month, n.day);
                                  _weekOffset = 0;
                                }),
                        icon: const Icon(Icons.today_rounded, size: 17),
                        label: const Text('Today'),
                      ),
                    ],
                  ),
                ),
              ),
              if (items.isEmpty)
                SliverToBoxAdapter(
                  child: EmptyState(
                    icon: Icons.event_busy_rounded,
                    title: 'Nothing scheduled',
                    subtitle: 'Add a study session or a routine block for this day and it will show up here instantly.',
                    action: Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      alignment: WrapAlignment.center,
                      children: [
                        FilledButton.icon(
                          onPressed: () => showSessionSheet(context, presetDate: _selected),
                          icon: const Icon(Icons.menu_book_rounded),
                          label: const Text('Plan study'),
                        ),
                        FilledButton.tonalIcon(
                          onPressed: () => showRoutineSheet(context, presetDay: _selected.weekday),
                          icon: const Icon(Icons.repeat_rounded),
                          label: const Text('Add routine'),
                        ),
                      ],
                    ),
                  ),
                )
              else
                SliverList.list(
                  children: [
                    for (var i = 0; i < items.length; i++)
                      Entrance(index: i, child: _itemCard(context, items[i])),
                  ],
                ),
              const SliverToBoxAdapter(child: SizedBox(height: 120)),
            ],
          ),
        );
      },
    );
  }

  Widget _countdownCard(BuildContext context, {required DateTime? profileExamDate}) {
    final exam = profileExamDate;
    final created = _ctrl.profile?.createdAt ?? DateTime.now();
    Widget inner;
    if (exam == null) {
      inner = Row(
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.16),
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Icon(Icons.event_rounded, color: Colors.white, size: 26),
          ),
          const SizedBox(width: 16),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Exam countdown', style: TextStyle(fontWeight: FontWeight.w700, color: Colors.white70)),
                SizedBox(height: 2),
                Text('Set your exam date', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900, color: Colors.white)),
                Text('Tap here to pick the day', style: TextStyle(fontSize: 12.5, color: Colors.white70)),
              ],
            ),
          ),
          const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white70, size: 17),
        ],
      );
    } else {
      final today = DateTime(_now.year, _now.month, _now.day);
      final examDay = DateTime(exam.year, exam.month, exam.day);
      final days = examDay.difference(today).inDays;
      final total = examDay.difference(DateTime(created.year, created.month, created.day)).inDays;
      final done = total > 0 ? (1 - days / total).clamp(0.0, 1.0) : 1.0;
      inner = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.16),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Icon(Icons.hourglass_top_rounded, color: Colors.white, size: 26),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Exam countdown', style: TextStyle(fontWeight: FontWeight.w700, color: Colors.white70)),
                    const SizedBox(height: 2),
                    Text(
                      days < 0 ? 'Exam started — good luck!' : days == 0 ? 'Exam is today!' : '$days days left',
                      style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w900, color: Colors.white),
                    ),
                    Text(
                      DateFormat('EEEE, d MMMM yyyy').format(exam),
                      style: const TextStyle(fontSize: 12.5, color: Colors.white70),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Change exam date',
                icon: const Icon(Icons.edit_calendar_rounded, color: Colors.white),
                onPressed: () => _pickExamDate(context),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: done),
              duration: const Duration(milliseconds: 800),
              curve: Curves.easeOutCubic,
              builder: (context, v, _) => LinearProgressIndicator(
                value: v,
                minHeight: 7,
                backgroundColor: Colors.white.withOpacity(0.25),
                valueColor: const AlwaysStoppedAnimation(Colors.white),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            days <= 30 && days >= 0
                ? 'Final stretch — revise weak chapters first.'
                : done < 0.5
                    ? 'Build the habit now; consistency beats cramming.'
                    : 'More than halfway — keep the streak alive.',
            style: const TextStyle(fontSize: 12, color: Colors.white70),
          ),
        ],
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 6),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(26),
          onTap: exam == null ? () => _pickExamDate(context) : null,
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF5B63D6), Color(0xFF8B5CF6)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(26),
              boxShadow: [
                BoxShadow(color: const Color(0xFF5B63D6).withOpacity(0.35), blurRadius: 24, offset: const Offset(0, 10)),
              ],
            ),
            child: inner,
          ),
        ),
      ),
    );
  }

  Widget _weekStrip(BuildContext context) {
    final monday = _weekMonday;
    final today = DateTime.now();
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.07),
          ),
        ),
      ),
      child: Row(
        children: [
          IconButton(
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.chevron_left_rounded),
            onPressed: () => setState(() => _weekOffset--),
          ),
          Expanded(
            child: Row(
              children: List.generate(7, (i) {
                final day = monday.add(Duration(days: i));
                final isSel = day.year == _selected.year &&
                    day.month == _selected.month &&
                    day.day == _selected.day;
                final isToday =
                    day.year == today.year && day.month == today.month && day.day == today.day;
                final hasItems = _ctrl.sessionsOn(day).isNotEmpty ||
                    _ctrl.routineOn(day.weekday).isNotEmpty;
                return Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _selected = day),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOutCubic,
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      padding: const EdgeInsets.symmetric(vertical: 9),
                      decoration: BoxDecoration(
                        color: isSel ? AppColors.primary : Colors.transparent,
                        borderRadius: BorderRadius.circular(16),
                        border: isToday && !isSel
                            ? Border.all(color: AppColors.primary.withOpacity(0.5))
                            : null,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            DateFormat('EEE').format(day),
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: isSel
                                  ? Colors.white
                                  : Theme.of(context).colorScheme.onSurface.withOpacity(0.55),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${day.day}',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                              color: isSel
                                  ? Colors.white
                                  : Theme.of(context).colorScheme.onSurface,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Container(
                            width: 5,
                            height: 5,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: hasItems
                                  ? (isSel ? Colors.white : AppColors.primary)
                                  : Colors.transparent,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.chevron_right_rounded),
            onPressed: () => setState(() => _weekOffset++),
          ),
        ],
      ),
    );
  }

  Widget _nowNextCard(BuildContext context, List<_TodayItem> items) {
    final nowMin = _now.hour * 60 + _now.minute;
    _TodayItem? current;
    _TodayItem? next;
    for (final it in items) {
      if (it.done) continue;
      if (it.startMinute <= nowMin && (current == null)) current = it;
      if (it.startMinute > nowMin && next == null) next = it;
    }
    final focus = current ?? next;
    if (focus == null) return const SizedBox.shrink();
    final isCurrent = current != null;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 2),
      child: GloomyCard(
        padding: const EdgeInsets.all(16),
        onTap: focus.onEdit,
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: (isCurrent ? const Color(0xFFF87171) : AppColors.primary).withOpacity(0.16),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                isCurrent ? Icons.play_circle_filled_rounded : Icons.upcoming_rounded,
                color: isCurrent ? const Color(0xFFF87171) : AppColors.primary,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isCurrent ? 'Happening now' : 'Up next',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.4,
                      color: isCurrent ? const Color(0xFFF87171) : AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(focus.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
                  Text(focus.subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        color: Theme.of(context).colorScheme.onSurface.withOpacity(0.55),
                      )),
                ],
              ),
            ),
            if (focus.isStudy)
              FilledButton.icon(
                onPressed: focus.onFocus,
                icon: const Icon(Icons.timer_rounded, size: 17),
                label: const Text('Focus'),
                style: FilledButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _itemCard(BuildContext context, _TodayItem it) {
    final muted = Theme.of(context).colorScheme.onSurface.withOpacity(0.55);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 6, 20, 6),
      child: GloomyCard(
        padding: const EdgeInsets.all(14),
        onTap: it.onEdit,
        child: Row(
          children: [
            // time rail
            SizedBox(
              width: 52,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(timeLabel(it.startMinute),
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w900)),
                ],
              ),
            ),
            Container(width: 3, height: 44, decoration: BoxDecoration(color: it.color, borderRadius: BorderRadius.circular(99))),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    it.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      decoration: it.done ? TextDecoration.lineThrough : null,
                      color: it.done ? muted : null,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(it.subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 12, color: muted)),
                ],
              ),
            ),
            if (it.isStudy)
              IconButton(
                tooltip: 'Start focus timer',
                icon: const Icon(Icons.timer_outlined, color: AppColors.primary),
                onPressed: it.onFocus,
              ),
            PopupMenuButton<String>(
              tooltip: 'More',
              onSelected: (v) async {
                if (v == 'focus' && it.isStudy) {
                  it.onFocus();
                } else if (v == 'edit') {
                  it.onEdit();
                } else if (v == 'delete') {
                  await it.onDelete();
                  if (context.mounted) showAppSnack(context, 'Deleted');
                }
              },
              itemBuilder: (_) => [
                if (it.isStudy)
                  const PopupMenuItem(value: 'focus', child: Text('Start focus timer')),
                const PopupMenuItem(value: 'edit', child: Text('Edit')),
                const PopupMenuItem(
                  value: 'delete',
                  child: Text('Delete', style: TextStyle(color: Color(0xFFF87171))),
                ),
              ],
            ),
            Checkbox(
              value: it.done,
              onChanged: (_) => it.onToggle(),
              activeColor: AppColors.primary,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(7)),
            ),
          ],
        ),
      ),
    );
  }
}
