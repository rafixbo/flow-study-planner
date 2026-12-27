import 'package:flutter/material.dart';
import '../data/curriculum.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import '../widgets/forms.dart';

class RoutineBuilderScreen extends StatefulWidget {
  const RoutineBuilderScreen({super.key});

  @override
  State<RoutineBuilderScreen> createState() => _RoutineBuilderScreenState();
}

class _RoutineBuilderScreenState extends State<RoutineBuilderScreen> {
  final _ctrl = AppController.instance;
  late int _day;
  static const _dayNames = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
  static const _short = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  @override
  void initState() {
    super.initState();
    _day = DateTime.now().weekday;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Routine Builder', style: TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          PopupMenuButton<String>(
            tooltip: 'Quick actions',
            onSelected: (v) async {
              if (v == 'copy_today') {
                final src = _ctrl.routineOn(DateTime.now().weekday);
                if (src.isEmpty) {
                  showAppSnack(context, 'Today has no blocks to copy yet', error: true);
                  return;
                }
                for (final b in src) {
                  await _ctrl.upsertRoutine(b.copyWith(dayOfWeek: _day));
                }
                if (context.mounted) showAppSnack(context, "Copied today's routine here");
              } else if (v == 'clear_day') {
                final blocks = _ctrl.routineOn(_day);
                for (final b in blocks) {
                  await _ctrl.deleteRoutine(b.id);
                }
                if (context.mounted) showAppSnack(context, 'Day cleared');
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'copy_today', child: Text("Copy today's routine to this day")),
              PopupMenuItem(
                value: 'clear_day',
                child: Text('Clear this day', style: TextStyle(color: Color(0xFFF87171))),
              ),
            ],
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: _ctrl,
        builder: (context, _) {
          final blocks = _ctrl.routineOn(_day);
          final muted = Theme.of(context).colorScheme.onSurface.withOpacity(0.55);
          return Column(
            children: [
              // Sticky day selector
              Container(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: List.generate(7, (i) {
                      final day = i + 1;
                      final selected = _day == day;
                      final count = _ctrl.routineOn(day).length;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text('${_short[i]}${count > 0 ? ' · $count' : ''}'),
                          selected: selected,
                          onSelected: (_) => setState(() => _day = day),
                        ),
                      );
                    }),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 2, 20, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(_dayNames[_day - 1],
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
                    ),
                    Text('${blocks.length} blocks', style: TextStyle(fontSize: 12.5, color: muted)),
                  ],
                ),
              ),
              Expanded(
                child: blocks.isEmpty
                    ? EmptyState(
                        icon: Icons.event_repeat_rounded,
                        title: 'No routine for ${_dayNames[_day - 1]}',
                        subtitle: 'Add your repeating blocks — wake up, meals, classes, study slots. They appear on Today automatically.',
                        action: FilledButton.icon(
                          onPressed: () => showRoutineSheet(context, presetDay: _day),
                          icon: const Icon(Icons.add_rounded),
                          label: const Text('Add block'),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
                        itemCount: blocks.length,
                        itemBuilder: (context, i) {
                          final b = blocks[i];
                          final subj = Curriculum.subjectById(b.subjectId);
                          final chap = Curriculum.chapterById(b.chapterId);
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Dismissible(
                              key: Key(b.id),
                              direction: DismissDirection.endToStart,
                              background: Container(
                                alignment: Alignment.centerRight,
                                padding: const EdgeInsets.only(right: 20),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF87171).withOpacity(0.16),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: const Icon(Icons.delete_rounded, color: Color(0xFFF87171)),
                              ),
                              confirmDismiss: (_) async {
                                return showDialog<bool>(
                                  context: context,
                                  builder: (ctx) => AlertDialog(
                                    title: const Text('Delete this block?'),
                                    content: Text('"${b.title}" will be removed from ${_dayNames[_day - 1]}.'),
                                    actions: [
                                      TextButton(
                                        onPressed: () => Navigator.pop(ctx, false),
                                        child: const Text('Cancel'),
                                      ),
                                      FilledButton(
                                        onPressed: () => Navigator.pop(ctx, true),
                                        child: const Text('Delete'),
                                      ),
                                    ],
                                  ),
                                );
                              },
                              onDismissed: (_) => _ctrl.deleteRoutine(b.id),
                              child: GloomyCard(
                                padding: const EdgeInsets.all(16),
                                onTap: () => showRoutineSheet(context, existing: b),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 46,
                                      height: 46,
                                      decoration: BoxDecoration(
                                        color: subjectColor(subj).withOpacity(0.16),
                                        borderRadius: BorderRadius.circular(15),
                                      ),
                                      child: Icon(
                                        b.type == 'study'
                                            ? Icons.menu_book_rounded
                                            : Icons.event_repeat_rounded,
                                        color: subjectColor(subj),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(b.title,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
                                          const SizedBox(height: 2),
                                          Text(
                                            [
                                              b.rangeLabel,
                                              if (subj != null) subj.name,
                                              if (chap != null) 'Ch ${chap.number}: ${chap.name}',
                                              b.type == 'study' ? 'Study' : 'Routine',
                                            ].join('  •  '),
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(fontSize: 12, color: muted),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const Icon(Icons.drag_handle_rounded, size: 18),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
          child: FilledButton.icon(
            onPressed: () => showRoutineSheet(context, presetDay: _day),
            icon: const Icon(Icons.add_rounded),
            label: const Text('Add routine block'),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(54),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
            ),
          ),
        ),
      ),
    );
  }
}
