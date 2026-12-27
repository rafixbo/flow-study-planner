import 'package:flutter/material.dart';
import '../data/curriculum.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import '../widgets/forms.dart';
import 'chapters_screen.dart';
import 'formula_viewer_screen.dart';

enum _SubjectFilter { all, inProgress, notStarted, done }

class SubjectsTab extends StatefulWidget {
  final VoidCallback onMenu;
  const SubjectsTab({super.key, required this.onMenu});

  @override
  State<SubjectsTab> createState() => _SubjectsTabState();
}

class _SubjectsTabState extends State<SubjectsTab> {
  final _ctrl = AppController.instance;
  final _searchCtrl = TextEditingController();
  String _query = '';
  _SubjectFilter _filter = _SubjectFilter.all;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  bool _matches(SubjectDef s) {
    if (_query.isNotEmpty && !s.name.toLowerCase().contains(_query.toLowerCase())) {
      return false;
    }
    final chs = _ctrl.chaptersFor(s.id);
    final done = chs.where((c) => _ctrl.isChapterDone(c.id)).length;
    final pct = chs.isEmpty ? 0.0 : done / chs.length;
    return switch (_filter) {
      _SubjectFilter.all => true,
      _SubjectFilter.inProgress => pct > 0 && pct < 1,
      _SubjectFilter.notStarted => pct == 0,
      _SubjectFilter.done => pct == 1 && chs.isNotEmpty,
    };
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _ctrl,
      builder: (context, _) {
        final profile = _ctrl.profile;
        final subjects = _ctrl.subjects.where(_matches).toList();
        final weakest = _ctrl.weakestSubject();

        return CustomScrollView(
          slivers: [
            SliverAppBar(
              pinned: true,
              expandedHeight: 132,
              backgroundColor: Theme.of(context).scaffoldBackgroundColor,
              surfaceTintColor: Colors.transparent,
              leading: IconButton(
                icon: const Icon(Icons.menu_rounded),
                onPressed: widget.onMenu,
                tooltip: 'Menu',
              ),
              flexibleSpace: FlexibleSpaceBar(
                titlePadding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
                title: const Text('Subjects',
                    style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900)),
                background: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 66, 20, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        profile == null ? 'My subjects' : 'Your ${profile.levelLabel} subjects',
                        style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w900),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${_ctrl.doneChapters}/${_ctrl.totalChapters} chapters completed overall',
                        style: TextStyle(
                          fontSize: 13,
                          color: Theme.of(context).colorScheme.onSurface.withOpacity(0.55),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SliverPersistentHeader(
              pinned: true,
              delegate: StickyHeaderDelegate(
                height: 118,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 8),
                  child: Column(
                    children: [
                      TextField(
                        controller: _searchCtrl,
                        onChanged: (v) => setState(() => _query = v),
                        decoration: InputDecoration(
                          hintText: 'Search subjects…',
                          prefixIcon: const Icon(Icons.search_rounded),
                          suffixIcon: _query.isEmpty
                              ? null
                              : IconButton(
                                  icon: const Icon(Icons.clear_rounded),
                                  onPressed: () {
                                    _searchCtrl.clear();
                                    setState(() => _query = '');
                                  },
                                ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _filterChip('All', _SubjectFilter.all),
                            _filterChip('In progress', _SubjectFilter.inProgress),
                            _filterChip('Not started', _SubjectFilter.notStarted),
                            _filterChip('Completed', _SubjectFilter.done),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (weakest != null && _filter == _SubjectFilter.all && _query.isEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 4),
                  child: Entrance(
                    child: GloomyCard(
                      padding: const EdgeInsets.all(16),
                      onTap: () => _openSubject(weakest),
                      child: Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: const Color(0xFFF59E0B).withOpacity(0.16),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Icon(Icons.warning_amber_rounded, color: Color(0xFFF59E0B)),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Needs attention',
                                    style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: Color(0xFFF59E0B))),
                                Text(weakest.name,
                                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
                                Text('Lowest syllabus progress — start here today.',
                                    style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.55))),
                              ],
                            ),
                          ),
                          const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            if (subjects.isEmpty)
              SliverToBoxAdapter(
                child: EmptyState(
                  icon: Icons.search_off_rounded,
                  title: 'No subjects match',
                  subtitle: 'Try a different search or clear the filter.',
                  action: TextButton(
                    onPressed: () => setState(() {
                      _query = '';
                      _searchCtrl.clear();
                      _filter = _SubjectFilter.all;
                    }),
                    child: const Text('Clear search & filters'),
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 120),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 460,
                    mainAxisExtent: 146,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, i) => Entrance(index: i, child: _subjectCard(context, subjects[i])),
                    childCount: subjects.length,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _filterChip(String label, _SubjectFilter value) {
    final selected = _filter == value;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => setState(() => _filter = value),
      ),
    );
  }

  void _openSubject(SubjectDef s) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => SubjectDetailScreen(subject: s)),
    );
  }

  Widget _subjectCard(BuildContext context, SubjectDef s) {
    final chs = _ctrl.chaptersFor(s.id);
    final done = chs.where((c) => _ctrl.isChapterDone(c.id)).length;
    final pct = chs.isEmpty ? 0.0 : done / chs.length;
    final mins = _ctrl.minutesBySubject(s.id);
    final color = subjectColor(s);
    final muted = Theme.of(context).colorScheme.onSurface.withOpacity(0.55);

    return GloomyCard(
      padding: const EdgeInsets.all(16),
      onTap: () => _openSubject(s),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SubjectAvatar(subject: s, size: 48),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(s.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, height: 1.15)),
                    const SizedBox(height: 2),
                    Text(
                      secsLabel(s, done, chs.length, mins),
                      style: TextStyle(fontSize: 12, color: muted),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Plan a study session',
                icon: const Icon(Icons.add_circle_outline_rounded, color: AppColors.primary),
                onPressed: () => showSessionSheet(context, presetSubjectId: s.id),
              ),
            ],
          ),
          const Spacer(),
          Row(
            children: [
              Expanded(child: AnimatedBar(value: pct, color: color)),
              const SizedBox(width: 10),
              Text('${(pct * 100).round()}%',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: color)),
            ],
          ),
        ],
      ),
    );
  }

  String secsLabel(SubjectDef s, int done, int total, int mins) {
    return '$done/$total chapters  •  ${minutesLabel(mins)} studied';
  }
}

class SubjectDetailScreen extends StatelessWidget {
  final SubjectDef subject;
  const SubjectDetailScreen({super.key, required this.subject});

  @override
  Widget build(BuildContext context) {
    final ctrl = AppController.instance;
    final color = subjectColor(subject);
    return Scaffold(
      appBar: AppBar(
        title: Text(subject.name, style: const TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          IconButton(
            tooltip: 'Plan study session',
            icon: const Icon(Icons.add_circle_outline_rounded),
            onPressed: () => showSessionSheet(context, presetSubjectId: subject.id),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: ctrl,
        builder: (context, _) {
          final chs = ctrl.chaptersFor(subject.id);
          final done = chs.where((c) => ctrl.isChapterDone(c.id)).length;
          final pct = chs.isEmpty ? 0.0 : done / chs.length;
          final mins = ctrl.minutesBySubject(subject.id);
          final muted = Theme.of(context).colorScheme.onSurface.withOpacity(0.55);

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [color, color.withOpacity(0.55)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(26),
                ),
                child: Row(
                  children: [
                    SubjectAvatar(subject: subject, size: 58),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(subject.name,
                              style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900, color: Colors.white)),
                          Text('$done of ${chs.length} chapters done  •  ${minutesLabel(mins)} studied',
                              style: const TextStyle(fontSize: 12.5, color: Colors.white70)),
                        ],
                      ),
                    ),
                    Text('${(pct * 100).round()}%',
                        style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: Colors.white)),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              AnimatedBar(value: pct, color: color, height: 10),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () => showSessionSheet(context, presetSubjectId: subject.id),
                      icon: const Icon(Icons.menu_book_rounded),
                      label: const Text('Plan study'),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(50),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.tonalIcon(
                      onPressed: chs.isEmpty ? null : () => _openNextChapter(context, chs, ctrl),
                      icon: const Icon(Icons.play_arrow_rounded),
                      label: const Text('Continue'),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(50),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              const SectionHeader(
                title: 'Chapters',
                subtitle: 'Tick a chapter when finished. Tap a chapter for its formulas.',
              ),
              if (chs.isEmpty)
                EmptyState(
                  icon: Icons.book_outlined,
                  title: 'No chapters yet',
                  subtitle: 'Chapters for this subject will appear here.',
                )
              else
                for (var i = 0; i < chs.length; i++) ...[
                  Entrance(
                    index: i,
                    child: ChapterTile(
                      chapter: chs[i],
                      subject: subject,
                      done: ctrl.isChapterDone(chs[i].id),
                      onToggleDone: () => ctrl.toggleChapter(chs[i].id),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => FormulaViewerScreen(chapter: chs[i], subject: subject),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
              const SizedBox(height: 8),
              Text(
                'Tip: plan a session for the next chapter, then mark it done after studying.',
                style: TextStyle(fontSize: 12.5, color: muted),
              ),
            ],
          );
        },
      ),
    );
  }

  void _openNextChapter(BuildContext context, List<ChapterDef> chs, AppController ctrl) {
    ChapterDef? target;
    for (final c in chs) {
      if (!ctrl.isChapterDone(c.id)) {
        target = c;
        break;
      }
    }
    target ??= chs.last;
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => FormulaViewerScreen(chapter: target!, subject: subject)),
    );
  }
}
