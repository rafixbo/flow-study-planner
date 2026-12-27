import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data/curriculum.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import '../widgets/forms.dart';

class FormulaViewerScreen extends StatefulWidget {
  final ChapterDef chapter;
  final SubjectDef subject;
  const FormulaViewerScreen({super.key, required this.chapter, required this.subject});

  @override
  State<FormulaViewerScreen> createState() => _FormulaViewerScreenState();
}

class _FormulaViewerScreenState extends State<FormulaViewerScreen> {
  final _ctrl = AppController.instance;
  double? _dragStartX;

  @override
  Widget build(BuildContext context) {
    final formulas = Curriculum.formulasForChapter(widget.chapter.id);
    final color = subjectColor(widget.subject);
    final dark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text('Ch ${widget.chapter.number}: ${widget.chapter.name}',
            style: const TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          IconButton(
            tooltip: widget_isDone() ? 'Mark not done' : 'Mark chapter done',
            icon: Icon(widget_isDone() ? Icons.check_circle_rounded : Icons.circle_outlined,
                color: widget_isDone() ? AppColors.primary : null),
            onPressed: () => _ctrl.toggleChapter(widget.chapter.id),
          ),
        ],
      ),
      body: GestureDetector(
        // Swipe-from-edge back (swipe back anywhere at the edge)
        onHorizontalDragStart: (d) => _dragStartX = d.globalPosition.dx,
        onHorizontalDragEnd: (d) {
          final start = _dragStartX ?? 9999;
          if (start < 36 && (d.primaryVelocity ?? 0) > 180 && Navigator.canPop(context)) {
            Navigator.maybePop(context);
          }
          _dragStartX = null;
        },
        behavior: HitTestBehavior.translucent,
        child: ListenableBuilder(
          listenable: _ctrl,
          builder: (context, _) {
            final done = _ctrl.isChapterDone(widget.chapter.id);
            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [color, color.withOpacity(0.5)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(widget.subject.name,
                          style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.w700, fontSize: 12.5)),
                      const SizedBox(height: 4),
                      Text('Chapter ${widget.chapter.number}: ${widget.chapter.name}',
                          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Colors.white, height: 1.2)),
                      const SizedBox(height: 8),
                      Text(widget.chapter.summary,
                          style: const TextStyle(fontSize: 13.5, color: Colors.white70, height: 1.4)),
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          FilledButton.icon(
                            onPressed: () => _ctrl.toggleChapter(widget.chapter.id),
                            icon: Icon(done ? Icons.check_circle_rounded : Icons.circle_outlined),
                            label: Text(done ? 'Completed' : 'Mark as done'),
                            style: FilledButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: color,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
                            ),
                          ),
                          FilledButton.tonalIcon(
                            onPressed: () => showSessionSheet(
                              context,
                              presetSubjectId: widget.subject.id,
                              presetChapterId: widget.chapter.id,
                            ),
                            icon: const Icon(Icons.menu_book_rounded),
                            label: const Text('Study this chapter'),
                            style: FilledButton.styleFrom(
                              backgroundColor: Colors.white.withOpacity(0.18),
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                SectionHeader(
                  title: 'Formulas & key points',
                  subtitle: '${formulas.length} entries in this chapter',
                ),
                if (formulas.isEmpty)
                  const EmptyState(
                    icon: Icons.functions_rounded,
                    title: 'No formulas yet',
                    subtitle: 'Key points for this chapter will appear here.',
                  )
                else
                  for (var i = 0; i < formulas.length; i++) ...[
                    Entrance(index: i, child: _formulaCard(context, formulas[i], dark)),
                    const SizedBox(height: 12),
                  ],
              ],
            );
          },
        ),
      ),
    );
  }

  bool widget_isDone() => _ctrl.isChapterDone(widget.chapter.id);

  Widget _formulaCard(BuildContext context, FormulaDef f, bool dark) {
    final bookmarked = _ctrl.isBookmarked(f.id);
    final muted = Theme.of(context).colorScheme.onSurface.withOpacity(0.6);
    return Container(
      decoration: BoxDecoration(
        color: dark ? AppColors.surface : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: dark ? AppColors.outline.withOpacity(0.65) : AppColors.outlineLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 8, 10),
            child: Row(
              children: [
                Expanded(
                  child: Text(f.name,
                      style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800)),
                ),
                IconButton(
                  tooltip: bookmarked ? 'Remove bookmark' : 'Bookmark formula',
                  visualDensity: VisualDensity.compact,
                  icon: AnimatedScale(
                    scale: bookmarked ? 1.15 : 1,
                    duration: const Duration(milliseconds: 180),
                    curve: Curves.easeOutBack,
                    child: Icon(
                      bookmarked ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                      color: bookmarked ? const Color(0xFFF59E0B) : muted,
                    ),
                  ),
                  onPressed: () => _ctrl.toggleBookmark(f.id),
                ),
              ],
            ),
          ),
          Container(
            margin: const EdgeInsets.fromLTRB(12, 0, 12, 6),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: dark ? const Color(0xFF0B1220) : AppColors.surface2Light,
              borderRadius: BorderRadius.circular(14),
            ),
            child: SelectableText(
              f.expression,
              style: TextStyle(
                fontFamily: 'monospace',
                fontSize: 16.5,
                fontWeight: FontWeight.w700,
                height: 1.35,
                color: dark ? const Color(0xFF7DD3FC) : const Color(0xFF1E40AF),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: Text(f.note, style: TextStyle(fontSize: 12.5, color: muted, height: 1.4)),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            child: Row(
              children: [
                TextButton.icon(
                  onPressed: () async {
                    await Clipboard.setData(ClipboardData(text: f.expression));
                    HapticFeedback.lightImpact();
                    if (context.mounted) showAppSnack(context, 'Formula copied');
                  },
                  icon: const Icon(Icons.copy_rounded, size: 17),
                  label: const Text('Copy formula'),
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: () => showSessionSheet(
                    context,
                    presetSubjectId: widget.subject.id,
                    presetChapterId: widget.chapter.id,
                  ),
                  icon: const Icon(Icons.school_rounded, size: 17),
                  label: const Text('Revise now'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
