import 'package:flutter/material.dart';
import '../data/curriculum.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import 'formula_viewer_screen.dart';
import 'subjects_screen.dart';

/// Chapters & Formulas library — filtered to the student's SSC/HSC subjects.
class LibraryTab extends StatefulWidget {
  final VoidCallback onMenu;
  const LibraryTab({super.key, required this.onMenu});

  @override
  State<LibraryTab> createState() => _LibraryTabState();
}

class _LibraryTabState extends State<LibraryTab> {
  final _ctrl = AppController.instance;
  final _searchCtrl = TextEditingController();
  String _query = '';
  String _subjectFilter = 'all'; // 'all' or subjectId
  bool _bookmarksOnly = false;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  bool _chapterMatches(ChapterDef c, SubjectDef s) {
    if (_subjectFilter != 'all' && c.subjectId != _subjectFilter) return false;
    final q = _query.trim().toLowerCase();
    if (_bookmarksOnly) {
      final formulas = Curriculum.formulasForChapter(c.id);
      final hasBookmark = formulas.any((f) => _ctrl.isBookmarked(f.id));
      if (!hasBookmark) return false;
    }
    if (q.isEmpty) return true;
    if (c.name.toLowerCase().contains(q) || s.name.toLowerCase().contains(q)) return true;
    return Curriculum.formulasForChapter(c.id).any(
      (f) =>
          f.name.toLowerCase().contains(q) ||
          f.expression.toLowerCase().contains(q),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _ctrl,
      builder: (context, _) {
        final subjects = _ctrl.subjects;
        // Grouped visible chapters per subject
        final groups = <SubjectDef, List<ChapterDef>>{};
        for (final s in subjects) {
          final list = _ctrl
              .chaptersFor(s.id)
              .where((c) => _chapterMatches(c, s))
              .toList();
          if (list.isNotEmpty) groups[s] = list;
        }
        final totalVisible =
            groups.values.fold<int>(0, (sum, l) => sum + l.length);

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
                title: const Text('Chapters & Formulas',
                    style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900)),
                background: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 66, 20, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Formula library',
                          style: TextStyle(fontSize: 21, fontWeight: FontWeight.w900)),
                      const SizedBox(height: 4),
                      Text(
                        'Only ${_ctrl.profile?.levelLabel ?? 'your'} chapters — chapter by chapter.',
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
                height: 122,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 8),
                  child: Column(
                    children: [
                      TextField(
                        controller: _searchCtrl,
                        onChanged: (v) => setState(() => _query = v),
                        decoration: InputDecoration(
                          hintText: 'Search chapters or formulas… (e.g. Newton)',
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
                      SizedBox(
                        height: 36,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          children: [
                            _chip('All subjects', 'all'),
                            ...subjects.map((s) => _chip(s.name, s.id)),
                            const SizedBox(width: 4),
                            FilterChip(
                              avatar: Icon(
                                _bookmarksOnly ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                                size: 16,
                                color: _bookmarksOnly ? AppColors.primary : null,
                              ),
                              label: const Text('Bookmarked'),
                              selected: _bookmarksOnly,
                              onSelected: (v) => setState(() => _bookmarksOnly = v),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (totalVisible == 0)
              SliverToBoxAdapter(
                child: EmptyState(
                  icon: _bookmarksOnly ? Icons.bookmark_border_rounded : Icons.search_off_rounded,
                  title: _bookmarksOnly ? 'No bookmarked formulas yet' : 'Nothing matches',
                  subtitle: _bookmarksOnly
                      ? 'Open a chapter and bookmark the formulas you keep forgetting.'
                      : 'Try a different search word or subject.',
                  action: TextButton(
                    onPressed: () => setState(() {
                      _query = '';
                      _searchCtrl.clear();
                      _subjectFilter = 'all';
                      _bookmarksOnly = false;
                    }),
                    child: const Text('Clear search & filters'),
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 6, 20, 120),
                sliver: SliverList.list(
                  children: [
                    for (final entry in groups.entries) ...[
                      _subjectGroupHeader(context, entry.key),
                      for (final c in entry.value) ...[
                        ChapterTile(
                          chapter: c,
                          subject: entry.key,
                          done: _ctrl.isChapterDone(c.id),
                          onToggleDone: () => _ctrl.toggleChapter(c.id),
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => FormulaViewerScreen(chapter: c, subject: entry.key),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                      ],
                      const SizedBox(height: 10),
                    ],
                  ],
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _chip(String label, String id) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: _subjectFilter == id,
        onSelected: (_) => setState(() => _subjectFilter = id),
      ),
    );
  }

  Widget _subjectGroupHeader(BuildContext context, SubjectDef s) {
    final chs = _ctrl.chaptersFor(s.id);
    final done = chs.where((c) => _ctrl.isChapterDone(c.id)).length;
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 12, 0, 10),
      child: Row(
        children: [
          SubjectAvatar(subject: s, size: 34),
          const SizedBox(width: 10),
          Expanded(
            child: Text(s.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900)),
          ),
          Text('$done/${chs.length} done',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.55),
              )),
          IconButton(
            tooltip: 'Open subject',
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.open_in_new_rounded, size: 18),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => SubjectDetailScreen(subject: s)),
            ),
          ),
        ],
      ),
    );
  }
}

class ChapterTile extends StatelessWidget {
  final ChapterDef chapter;
  final SubjectDef subject;
  final bool done;
  final VoidCallback onToggleDone;
  final VoidCallback onTap;

  const ChapterTile({
    super.key,
    required this.chapter,
    required this.subject,
    required this.done,
    required this.onToggleDone,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = subjectColor(subject);
    final formulaCount = Curriculum.formulasForChapter(chapter.id).length;
    final muted = Theme.of(context).colorScheme.onSurface.withOpacity(0.55);
    return GloomyCard(
      padding: const EdgeInsets.all(14),
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: color.withOpacity(done ? 0.9 : 0.16),
              borderRadius: BorderRadius.circular(15),
            ),
            alignment: Alignment.center,
            child: done
                ? const Icon(Icons.check_rounded, color: Colors.white, size: 22)
                : Text('${chapter.number}',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: color)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Chapter ${chapter.number}: ${chapter.name}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                    decoration: done ? TextDecoration.lineThrough : null,
                    color: done ? muted : null,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '$formulaCount formulas  •  ${subject.name}',
                  style: TextStyle(fontSize: 12, color: muted),
                ),
              ],
            ),
          ),
          Checkbox(
            value: done,
            onChanged: (_) => onToggleDone(),
            activeColor: AppColors.primary,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(7)),
          ),
          const Icon(Icons.chevron_right_rounded, size: 20),
        ],
      ),
    );
  }
}
