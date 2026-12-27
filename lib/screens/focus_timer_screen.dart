import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data/curriculum.dart';
import '../models/study_session.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import '../widgets/forms.dart';

class FocusTimerScreen extends StatefulWidget {
  final StudySession? session;
  const FocusTimerScreen({super.key, this.session});

  @override
  State<FocusTimerScreen> createState() => _FocusTimerScreenState();
}

class _FocusTimerScreenState extends State<FocusTimerScreen> {
  final _ctrl = AppController.instance;
  Timer? _timer;
  late int _totalSeconds;
  int _remaining = 0;
  bool _running = false;
  bool _finished = false;
  String? _subjectId;
  String? _chapterId;

  @override
  void initState() {
    super.initState();
    final s = widget.session;
    _totalSeconds = (s?.durationMinutes ?? _ctrl.pomoMin) * 60;
    _remaining = _totalSeconds;
    _subjectId = s?.subjectId ?? (_ctrl.subjects.isNotEmpty ? _ctrl.subjects.first.id : null);
    _chapterId = s?.chapterId;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  int get _elapsed => _totalSeconds - _remaining;
  double get _progress => _totalSeconds == 0 ? 0 : _elapsed / _totalSeconds;

  void _toggle() {
    if (_finished) return;
    HapticFeedback.selectionClick();
    if (_running) {
      _timer?.cancel();
      setState(() => _running = false);
    } else {
      setState(() => _running = true);
      _timer = Timer.periodic(const Duration(seconds: 1), (t) {
        if (!mounted) return;
        setState(() {
          if (_remaining > 0) _remaining--;
        });
        if (_remaining <= 0) _onFinished();
      });
    }
  }

  void _reset() {
    _timer?.cancel();
    setState(() {
      _remaining = _totalSeconds;
      _running = false;
      _finished = false;
    });
  }

  void _addMinute() {
    setState(() {
      _totalSeconds += 60;
      _remaining += 60;
      _finished = false;
    });
  }

  Future<void> _onFinished() async {
    _timer?.cancel();
    HapticFeedback.heavyImpact();
    setState(() {
      _running = false;
      _finished = true;
    });
    await _saveCompletion();
    if (!mounted) return;
    showAppSnack(context, 'Session complete — well done!');
  }

  Future<void> _saveCompletion() async {
    final actualMin = (_elapsed / 60).ceil().clamp(1, 9999);
    final s = widget.session;
    if (s != null) {
      await _ctrl.completeSessionFromTimer(s.id, actualMin);
    } else if (_subjectId != null) {
      final now = DateTime.now();
      await _ctrl.upsertSession(StudySession(
        id: newId(),
        subjectId: _subjectId!,
        chapterId: _chapterId,
        title: 'Focus session',
        date: DateTime(now.year, now.month, now.day),
        startMinute: now.hour * 60 + now.minute - actualMin,
        durationMinutes: actualMin,
        priority: 'medium',
        isCompleted: true,
        actualMinutes: actualMin,
        completedAt: now,
      ));
    }
  }

  Future<void> _completeNow() async {
    _timer?.cancel();
    await _saveCompletion();
    if (!mounted) return;
    Navigator.pop(context);
  }

  String get _timeLabel {
    final m = (_remaining ~/ 60).toString().padLeft(2, '0');
    final s = (_remaining % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.session;
    final subject = Curriculum.subjectById(s?.subjectId ?? _subjectId);
    final chapter = Curriculum.chapterById(s?.chapterId ?? _chapterId);
    final dark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Focus Timer', style: TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 28),
          child: Column(
            children: [
              if (s != null) ...[
                Text(s.title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
                const SizedBox(height: 6),
                Text(
                  [
                    if (subject != null) subject.name,
                    if (chapter != null) 'Chapter ${chapter.number}: ${chapter.name}',
                    '${s.durationMinutes} min planned',
                  ].join('  •  '),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    color: Theme.of(context).colorScheme.onSurface.withOpacity(0.55),
                  ),
                ),
              ] else ...[
                const Text('Quick focus',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
                const SizedBox(height: 6),
                const Text('Pick a subject — finishing saves a completed session to your stats.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13)),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: _subjectId,
                  decoration: const InputDecoration(
                    labelText: 'Subject',
                    prefixIcon: Icon(Icons.menu_book_rounded),
                  ),
                  items: _ctrl.subjects
                      .map((e) => DropdownMenuItem(value: e.id, child: Text(e.name)))
                      .toList(),
                  onChanged: _running || _finished
                      ? null
                      : (v) => setState(() {
                            _subjectId = v;
                            _chapterId = null;
                          }),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: _chapterId ?? '',
                  decoration: const InputDecoration(
                    labelText: 'Chapter (optional)',
                    prefixIcon: Icon(Icons.format_list_numbered_rounded),
                  ),
                  items: [
                    const DropdownMenuItem(value: '', child: Text('General / whole subject')),
                    ...(_subjectId == null
                        ? <ChapterDef>[]
                        : Curriculum.chaptersForSubject(_subjectId!)).map(
                      (c) => DropdownMenuItem(
                        value: c.id,
                        child: Text('Ch ${c.number}: ${c.name}', overflow: TextOverflow.ellipsis),
                      ),
                    ),
                  ],
                  onChanged: _running || _finished
                      ? null
                      : (v) => setState(() => _chapterId = (v == null || v.isEmpty) ? null : v),
                ),
              ],
              const SizedBox(height: 34),
              // Ring
              SizedBox(
                width: 258,
                height: 258,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 258,
                      height: 258,
                      child: CircularProgressIndicator(
                        value: _progress.clamp(0, 1),
                        strokeWidth: 13,
                        backgroundColor: dark ? AppColors.surface2 : AppColors.surface2Light,
                        valueColor: const AlwaysStoppedAnimation(AppColors.primary),
                      ),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(_timeLabel,
                            style: const TextStyle(fontSize: 58, fontWeight: FontWeight.w900, letterSpacing: -2)),
                        Text(
                          _finished
                              ? 'Session complete'
                              : _running
                                  ? 'Stay focused…'
                                  : 'Ready when you are',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.55),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text('${minutesLabel((_elapsed / 60).round())} elapsed',
                            style: TextStyle(
                              fontSize: 12,
                              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.45),
                            )),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 26),
              if (s == null && !_running && !_finished) ...[
                Wrap(
                  spacing: 8,
                  alignment: WrapAlignment.center,
                  children: [15, 25, 50, 90].map((m) {
                    final selected = _totalSeconds == m * 60;
                    return ChoiceChip(
                      label: Text('${m}m'),
                      selected: selected,
                      onSelected: (_) => setState(() {
                        _totalSeconds = m * 60;
                        _remaining = _totalSeconds;
                      }),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 18),
              ],
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton.filledTonal(
                    tooltip: 'Restart',
                    icon: const Icon(Icons.refresh_rounded),
                    iconSize: 24,
                    style: IconButton.styleFrom(
                      minimumSize: const Size(54, 54),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                    ),
                    onPressed: _elapsed == 0 && !_finished ? null : _reset,
                  ),
                  const SizedBox(width: 16),
                  FilledButton.icon(
                    onPressed: _finished ? null : _toggle,
                    icon: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      child: Icon(_running ? Icons.pause_rounded : Icons.play_arrow_rounded,
                          key: ValueKey(_running), size: 24),
                    ),
                    label: Text(_finished ? 'Done' : _running ? 'Pause' : 'Start'),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(156, 58),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                    ),
                  ),
                  const SizedBox(width: 16),
                  IconButton.filledTonal(
                    tooltip: 'Add 1 minute',
                    icon: const Icon(Icons.add_rounded),
                    iconSize: 24,
                    style: IconButton.styleFrom(
                      minimumSize: const Size(54, 54),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                    ),
                    onPressed: _finished ? null : _addMinute,
                  ),
                ],
              ),
              const SizedBox(height: 22),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton.tonalIcon(
                  onPressed: _elapsed == 0 ? null : _completeNow,
                  icon: const Icon(Icons.check_rounded),
                  label: const Text('Complete session now'),
                  style: FilledButton.styleFrom(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                ),
              ),
              if (_elapsed > 0)
                TextButton(
                  onPressed: () {
                    _timer?.cancel();
                    Navigator.pop(context);
                  },
                  child: const Text('Discard and exit'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
