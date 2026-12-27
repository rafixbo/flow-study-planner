import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../data/curriculum.dart';
import '../models/study_session.dart';
import '../models/routine_block.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import 'common_widgets.dart';

String newId() => DateTime.now().microsecondsSinceEpoch.toString();

Future<TimeOfDay?> pickTime(BuildContext context, int minuteOfDay) {
  return showTimePicker(
    context: context,
    initialTime: TimeOfDay(hour: minuteOfDay ~/ 60, minute: minuteOfDay % 60),
    builder: (context, child) => Theme(
      data: Theme.of(context).copyWith(
        colorScheme: Theme.of(context).colorScheme.copyWith(
              primary: AppColors.primary,
              surface: Theme.of(context).cardColor,
            ),
      ),
      child: child!,
    ),
  );
}

String timeLabel(int minuteOfDay) {
  final h = ((minuteOfDay ~/ 60) % 24).toString().padLeft(2, '0');
  final m = (minuteOfDay % 60).toString().padLeft(2, '0');
  return '$h:$m';
}

// ------------------------------------------------------------ session form
Future<void> showSessionSheet(
  BuildContext context, {
  StudySession? existing,
  String? presetSubjectId,
  String? presetChapterId,
  DateTime? presetDate,
}) {
  final ctrl = AppController.instance;
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _SessionFormSheet(
      ctrl: ctrl,
      existing: existing,
      presetSubjectId: presetSubjectId,
      presetChapterId: presetChapterId,
      presetDate: presetDate,
    ),
  );
}

class _SessionFormSheet extends StatefulWidget {
  final AppController ctrl;
  final StudySession? existing;
  final String? presetSubjectId;
  final String? presetChapterId;
  final DateTime? presetDate;
  const _SessionFormSheet({
    required this.ctrl,
    this.existing,
    this.presetSubjectId,
    this.presetChapterId,
    this.presetDate,
  });

  @override
  State<_SessionFormSheet> createState() => _SessionFormSheetState();
}

class _SessionFormSheetState extends State<_SessionFormSheet> {
  late final TextEditingController _title;
  late String _subjectId;
  late String _chapterId; // '' = whole subject
  late DateTime _date;
  late int _startMinute;
  late int _duration;
  late String _priority;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    final subjects = widget.ctrl.subjects;
    _subjectId = e?.subjectId ??
        widget.presetSubjectId ??
        (subjects.isNotEmpty ? subjects.first.id : '');
    _chapterId = e?.chapterId ?? widget.presetChapterId ?? '';
    _date = e?.date ??
        widget.presetDate ??
        DateTime.now();
    _startMinute = e?.startMinute ?? 9 * 60;
    _duration = e?.durationMinutes ?? 60;
    _priority = e?.priority ?? 'medium';
    _title = TextEditingController(text: e?.title ?? _suggestedTitle());
  }

  String _suggestedTitle() {
    final subj = Curriculum.subjectById(_subjectId);
    final chap = Curriculum.chapterById(_chapterId.isEmpty ? null : _chapterId);
    if (chap != null && subj != null) return '${subj.name} — Ch ${chap.number}';
    if (subj != null) return 'Study ${subj.name}';
    return 'Study session';
  }

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final subjects = widget.ctrl.subjects;
    final chapters = Curriculum.chaptersForSubject(_subjectId);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 8, 20, 20 + bottomInset),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.existing == null ? 'Plan a study session' : 'Edit session',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 4),
            const Text('Pick subject, chapter and time — it appears on Today immediately.',
                style: TextStyle(fontSize: 13)),
            const SizedBox(height: 18),
            TextField(
              controller: _title,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Title',
                hintText: 'e.g. Physics — Vectors practice',
                prefixIcon: Icon(Icons.edit_note_rounded),
              ),
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              value: _subjectId.isEmpty ? null : _subjectId,
              decoration: const InputDecoration(
                labelText: 'Subject',
                prefixIcon: Icon(Icons.menu_book_rounded),
              ),
              items: subjects
                  .map((s) => DropdownMenuItem(value: s.id, child: Text(s.name)))
                  .toList(),
              onChanged: (v) {
                if (v == null) return;
                setState(() {
                  _subjectId = v;
                  _chapterId = '';
                  if (_title.text.trim().isEmpty ||
                      _title.text == _suggestedTitle()) {
                    _title.text = _suggestedTitle();
                  }
                });
              },
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              value: _chapterId,
              decoration: const InputDecoration(
                labelText: 'Chapter (optional)',
                prefixIcon: Icon(Icons.format_list_numbered_rounded),
              ),
              items: [
                const DropdownMenuItem(value: '', child: Text('Whole subject / general revision')),
                ...chapters.map(
                  (c) => DropdownMenuItem(
                    value: c.id,
                    child: Text('Ch ${c.number}: ${c.name}', overflow: TextOverflow.ellipsis),
                  ),
                ),
              ],
              onChanged: (v) => setState(() => _chapterId = v ?? ''),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: _PickerTile(
                    icon: Icons.calendar_month_rounded,
                    label: 'Date',
                    value: DateFormat('EEE, d MMM yyyy').format(_date),
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: _date,
                        firstDate: DateTime.now().subtract(const Duration(days: 365)),
                        lastDate: DateTime.now().add(const Duration(days: 365 * 3)),
                      );
                      if (picked != null) setState(() => _date = picked);
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _PickerTile(
                    icon: Icons.schedule_rounded,
                    label: 'Starts at',
                    value: timeLabel(_startMinute),
                    onTap: () async {
                      final t = await pickTime(context, _startMinute);
                      if (t != null) {
                        setState(() => _startMinute = t.hour * 60 + t.minute);
                      }
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Duration', style: TextStyle(fontWeight: FontWeight.w700)),
                Chip(label: Text(minutesLabel(_duration))),
              ],
            ),
            Wrap(
              spacing: 8,
              children: [25, 45, 60, 90, 120]
                  .map(
                    (d) => ChoiceChip(
                      label: Text('${d}m'),
                      selected: _duration == d,
                      onSelected: (_) => setState(() => _duration = d),
                    ),
                  )
                  .toList(),
            ),
            Slider(
              value: _duration.toDouble(),
              min: 10,
              max: 240,
              divisions: 46,
              label: minutesLabel(_duration),
              onChanged: (v) => setState(() => _duration = v.round()),
            ),
            const SizedBox(height: 6),
            const Text('Priority', style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'low', label: Text('Low'), icon: Icon(Icons.flag_outlined)),
                ButtonSegment(value: 'medium', label: Text('Medium'), icon: Icon(Icons.flag_rounded)),
                ButtonSegment(value: 'high', label: Text('High'), icon: Icon(Icons.priority_high_rounded)),
              ],
              selected: {_priority},
              onSelectionChanged: (s) => setState(() => _priority = s.first),
            ),
            const SizedBox(height: 22),
            FilledButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.check_rounded),
              label: Text(widget.existing == null ? 'Add session' : 'Save changes'),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _save() async {
    final title = _title.text.trim().isEmpty ? _suggestedTitle() : _title.text.trim();
    final session = StudySession(
      id: widget.existing?.id ?? newId(),
      subjectId: _subjectId,
      chapterId: _chapterId.isEmpty ? null : _chapterId,
      title: title,
      date: DateTime(_date.year, _date.month, _date.day),
      startMinute: _startMinute,
      durationMinutes: _duration,
      priority: _priority,
      isCompleted: widget.existing?.isCompleted ?? false,
      actualMinutes: widget.existing?.actualMinutes,
      completedAt: widget.existing?.completedAt,
    );
    await widget.ctrl.upsertSession(session);
    if (!mounted) return;
    Navigator.pop(context);
    showAppSnack(context, 'Session saved');
  }
}

// ------------------------------------------------------------ routine form
Future<void> showRoutineSheet(
  BuildContext context, {
  RoutineBlock? existing,
  int? presetDay,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _RoutineFormSheet(
      ctrl: AppController.instance,
      existing: existing,
      presetDay: presetDay,
    ),
  );
}

class _RoutineFormSheet extends StatefulWidget {
  final AppController ctrl;
  final RoutineBlock? existing;
  final int? presetDay;
  const _RoutineFormSheet({required this.ctrl, this.existing, this.presetDay});

  @override
  State<_RoutineFormSheet> createState() => _RoutineFormSheetState();
}

class _RoutineFormSheetState extends State<_RoutineFormSheet> {
  static const _dayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun', 'All days'];
  late final TextEditingController _title;
  late int _day; // 1..7, 0 = every day
  late String _type;
  late String _subjectId;
  late String _chapterId;
  late int _start;
  late int _end;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _title = TextEditingController(text: e?.title ?? '');
    _day = e?.dayOfWeek ?? widget.presetDay ?? DateTime.now().weekday;
    _type = e?.type ?? 'routine';
    _subjectId = e?.subjectId ?? '';
    _chapterId = e?.chapterId ?? '';
    _start = e?.startMinute ?? 7 * 60;
    _end = e?.endMinute ?? 8 * 60;
  }

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final subjects = widget.ctrl.subjects;
    final chapters = Curriculum.chaptersForSubject(_subjectId);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 8, 20, 20 + bottomInset),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(widget.existing == null ? 'Add routine block' : 'Edit routine block',
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
            const SizedBox(height: 18),
            TextField(
              controller: _title,
              decoration: const InputDecoration(
                labelText: 'What is this block?',
                hintText: 'e.g. Wake up & exercise, Physics revision',
                prefixIcon: Icon(Icons.event_repeat_rounded),
              ),
            ),
            const SizedBox(height: 16),
            const Text('Day', style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: List.generate(8, (i) {
                final day = i; // 0=all .. 7=Sun (map below)
                final actual = day == 0 ? 0 : day;
                final selected = _day == actual;
                return ChoiceChip(
                  label: Text(_dayNames[i]),
                  selected: selected,
                  onSelected: (_) => setState(() => _day = actual),
                );
              }),
            ),
            const SizedBox(height: 16),
            const Text('Type', style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'routine', label: Text('Routine'), icon: Icon(Icons.wb_sunny_outlined)),
                ButtonSegment(value: 'study', label: Text('Study'), icon: Icon(Icons.menu_book_rounded)),
              ],
              selected: {_type},
              onSelectionChanged: (s) => setState(() => _type = s.first),
            ),
            if (_type == 'study') ...[
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                value: _subjectId.isEmpty ? null : _subjectId,
                decoration: const InputDecoration(
                  labelText: 'Subject',
                  prefixIcon: Icon(Icons.menu_book_rounded),
                ),
                items: subjects
                    .map((s) => DropdownMenuItem(value: s.id, child: Text(s.name)))
                    .toList(),
                onChanged: (v) => setState(() {
                  _subjectId = v ?? '';
                  _chapterId = '';
                }),
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                value: _chapterId,
                decoration: const InputDecoration(
                  labelText: 'Chapter (optional)',
                  prefixIcon: Icon(Icons.format_list_numbered_rounded),
                ),
                items: [
                  const DropdownMenuItem(value: '', child: Text('General / whole subject')),
                  ...chapters.map(
                    (c) => DropdownMenuItem(
                      value: c.id,
                      child: Text('Ch ${c.number}: ${c.name}', overflow: TextOverflow.ellipsis),
                    ),
                  ),
                ],
                onChanged: (v) => setState(() => _chapterId = v ?? ''),
              ),
            ],
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _PickerTile(
                    icon: Icons.play_arrow_rounded,
                    label: 'Starts',
                    value: timeLabel(_start),
                    onTap: () async {
                      final t = await pickTime(context, _start);
                      if (t != null) setState(() => _start = t.hour * 60 + t.minute);
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _PickerTile(
                    icon: Icons.stop_rounded,
                    label: 'Ends',
                    value: timeLabel(_end),
                    onTap: () async {
                      final t = await pickTime(context, _end);
                      if (t != null) setState(() => _end = t.hour * 60 + t.minute);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),
            FilledButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.check_rounded),
              label: Text(widget.existing == null ? 'Add block' : 'Save changes'),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _save() async {
    final title = _title.text.trim();
    if (title.isEmpty) {
      showAppSnack(context, 'Please give this block a title', error: true);
      return;
    }
    final end = _end <= _start ? _end + 24 * 60 : _end;
    int count = 0;
    final days = _day == 0 ? [1, 2, 3, 4, 5, 6, 7] : [_day];
    for (final d in days) {
      // When editing a single block, keep its id only for its own day.
      final reuseId = widget.existing != null && d == widget.existing!.dayOfWeek;
      final block = RoutineBlock(
        id: reuseId ? widget.existing!.id : (count == 0 && widget.existing == null ? newId() : newId()),
        dayOfWeek: d,
        startMinute: _start,
        endMinute: end,
        title: title,
        type: _type,
        subjectId: _type == 'study' && _subjectId.isNotEmpty ? _subjectId : null,
        chapterId: _type == 'study' && _chapterId.isNotEmpty ? _chapterId : null,
      );
      await widget.ctrl.upsertRoutine(block);
      count++;
    }
    if (!mounted) return;
    Navigator.pop(context);
    showAppSnack(context, count > 1 ? 'Added to $count days' : 'Routine block saved');
  }
}

class _PickerTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onTap;
  const _PickerTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: dark ? AppColors.surface2.withOpacity(0.55) : AppColors.surface2Light,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: dark ? AppColors.outline : AppColors.outlineLight),
        ),
        child: Row(
          children: [
            Icon(icon, size: 20, color: AppColors.primary),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
                  Text(value,
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                      overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
            const Icon(Icons.unfold_more_rounded, size: 18),
          ],
        ),
      ),
    );
  }
}
