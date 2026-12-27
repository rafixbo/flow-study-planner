import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../data/curriculum.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/backup_actions.dart';
import '../widgets/common_widgets.dart';
import '../widgets/forms.dart';
import 'today_tab.dart';
import 'subjects_screen.dart';
import 'chapters_screen.dart';
import 'formula_viewer_screen.dart';
import 'routine_builder_screen.dart';
import 'focus_timer_screen.dart';
import 'stats_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _ctrl = AppController.instance;
  final _pageController = PageController();
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  int _index = 0;
  bool _fabOpen = false;

  static const _labels = ['Today', 'Subjects', 'Chapters', 'Stats', 'Settings'];
  static const _icons = [
    Icons.home_outlined,
    Icons.book_outlined,
    Icons.menu_book_outlined,
    Icons.bar_chart_outlined,
    Icons.settings_outlined,
  ];
  static const _selectedIcons = [
    Icons.home_rounded,
    Icons.book_rounded,
    Icons.menu_book_rounded,
    Icons.bar_chart_rounded,
    Icons.settings_rounded,
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goTo(int i) {
    if (i == _index) return;
    HapticFeedback.selectionClick();
    setState(() => _index = i);
    _pageController.animateToPage(
      i,
      duration: const Duration(milliseconds: 380),
      curve: Curves.easeOutCubic,
    );
  }

  void _openDrawer() => _scaffoldKey.currentState?.openDrawer();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 720;
        final pages = _pages();

        Widget body = Stack(
          children: [
            PageView(
              controller: _pageController,
              allowImplicitScrolling: true,
              onPageChanged: (i) => setState(() => _index = i),
              children: pages,
            ),
            if (_fabOpen)
              Positioned.fill(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => setState(() => _fabOpen = false),
                  child: Container(color: Colors.black.withOpacity(0.18)),
                ),
              ),
            Positioned(
              right: 16,
              bottom: wide ? 22 : 96,
              child: _expandableFab(context),
            ),
          ],
        );

        if (wide) {
          return Scaffold(
            key: _scaffoldKey,
            drawer: _drawer(context, wide: true),
            body: Row(
              children: [
                _rail(context),
                Expanded(child: body),
              ],
            ),
          );
        }
        return Scaffold(
          key: _scaffoldKey,
          drawer: _drawer(context),
          body: body,
          bottomNavigationBar: _bottomPill(context),
        );
      },
    );
  }

  List<Widget> _pages() => [
        _KeepAlive(child: TodayTab(onMenu: _openDrawer, goTab: _goTo)),
        _KeepAlive(child: SubjectsTab(onMenu: _openDrawer)),
        _KeepAlive(child: LibraryTab(onMenu: _openDrawer)),
        _KeepAlive(child: StatsTab(onMenu: _openDrawer)),
        _KeepAlive(child: SettingsTab(onMenu: _openDrawer)),
      ];

  // ------------------------------------------------------------------- drawer
  Widget _drawer(BuildContext context, {bool wide = false}) {
    final profile = _ctrl.profile;
    final exam = profile?.examDate;
    final today = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);
    String? countdown;
    if (exam != null) {
      final d = DateTime(exam.year, exam.month, exam.day).difference(today).inDays;
      countdown = d < 0 ? 'Exam started' : '$d days to exam';
    }
    final dark = Theme.of(context).brightness == Brightness.dark;

    return Drawer(
      backgroundColor: dark ? AppColors.surface : Colors.white,
      child: ListenableBuilder(
        listenable: _ctrl,
        builder: (context, _) {
          final p = _ctrl.profile;
          final ex = p?.examDate;
          String? cd;
          if (ex != null) {
            final d = DateTime(ex.year, ex.month, ex.day).difference(today).inDays;
            cd = d < 0 ? 'Exam started' : '$d days to exam';
          }
          return ListView(
            padding: EdgeInsets.zero,
            children: [
              Container(
                padding: EdgeInsets.fromLTRB(20, 44 + MediaQuery.of(context).padding.top, 20, 20),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF5B63D6), Color(0xFF8B5CF6)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(19),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        (p?.studentName?.isNotEmpty ?? false)
                            ? p!.studentName![0].toUpperCase()
                            : (p?.educationLevel.substring(0, 1) ?? 'F'),
                        style: const TextStyle(color: Colors.white, fontSize: 23, fontWeight: FontWeight.w900),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            p?.studentName?.isNotEmpty == true ? p!.studentName! : 'Flow student',
                            style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w900),
                          ),
                          Text(
                            [
                              if (p != null) p.levelLabel,
                              if (p?.board != null) p!.board!,
                            ].join('  •  '),
                            style: const TextStyle(color: Colors.white70, fontSize: 12.5),
                          ),
                          if (cd != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: Chip(
                                avatar: const Icon(Icons.hourglass_top_rounded, size: 14, color: Colors.white),
                                label: Text(cd, style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w700)),
                                backgroundColor: Colors.white.withOpacity(0.18),
                                side: BorderSide.none,
                                visualDensity: VisualDensity.compact,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              for (var i = 0; i < _labels.length; i++)
                ListTile(
                  leading: Icon(_index == i ? _selectedIcons[i] : _icons[i],
                      color: _index == i ? AppColors.primary : null),
                  title: Text(_labels[i], style: const TextStyle(fontWeight: FontWeight.w700)),
                  selected: _index == i,
                  selectedTileColor: AppColors.primary.withOpacity(0.12),
                  onTap: () {
                    Navigator.pop(context);
                    _goTo(i);
                  },
                ),
              const Divider(height: 24),
              ListTile(
                leading: const Icon(Icons.event_repeat_rounded),
                title: const Text('Routine Builder', style: TextStyle(fontWeight: FontWeight.w700)),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const RoutineBuilderScreen()));
                },
              ),
              ListTile(
                leading: const Icon(Icons.timer_rounded),
                title: const Text('Focus Timer', style: TextStyle(fontWeight: FontWeight.w700)),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const FocusTimerScreen()));
                },
              ),
              const Divider(height: 24),
              ListTile(
                leading: const Icon(Icons.upload_rounded),
                title: const Text('Export backup', style: TextStyle(fontWeight: FontWeight.w700)),
                onTap: () {
                  Navigator.pop(context);
                  exportBackupFlow(context);
                },
              ),
              ListTile(
                leading: const Icon(Icons.download_rounded),
                title: const Text('Import backup', style: TextStyle(fontWeight: FontWeight.w700)),
                onTap: () {
                  Navigator.pop(context);
                  importBackupFlow(context);
                },
              ),
              ListTile(
                leading: const Icon(Icons.settings_rounded),
                title: const Text('Settings', style: TextStyle(fontWeight: FontWeight.w700)),
                onTap: () {
                  Navigator.pop(context);
                  _goTo(4);
                },
              ),
              const SizedBox(height: 18),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  exam == null
                      ? 'Set your exam date in Settings to start the countdown.'
                      : 'Exam: ${DateFormat('d MMM yyyy').format(exam)}',
                  style: TextStyle(
                    fontSize: 12,
                    color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          );
        },
      ),
    );
  }

  // -------------------------------------------------------------- bottom pill
  Widget _bottomPill(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return SafeArea(
      top: false,
      child: Container(
        margin: const EdgeInsets.fromLTRB(14, 6, 14, 12),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
            child: Container(
              height: 66,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
              decoration: BoxDecoration(
                color: (dark ? AppColors.surface : Colors.white).withOpacity(dark ? 0.88 : 0.94),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: dark ? AppColors.outline : AppColors.outlineLight),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(dark ? 0.35 : 0.08),
                    blurRadius: 22,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Row(
                children: List.generate(_labels.length, (i) => _pillItem(i, dark)),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _pillItem(int i, bool dark) {
    final selected = _index == i;
    final muted = Theme.of(context).colorScheme.onSurface.withOpacity(0.55);
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: () => _goTo(i),
        onLongPress: () => _showShortcuts(i),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
          height: 52,
          decoration: BoxDecoration(
            color: selected ? AppColors.primary.withOpacity(dark ? 0.22 : 0.16) : Colors.transparent,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedScale(
                scale: selected ? 1.12 : 0.96,
                duration: const Duration(milliseconds: 260),
                curve: Curves.easeOutBack,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  transitionBuilder: (child, anim) => ScaleTransition(scale: anim, child: child),
                  child: Icon(
                    selected ? _selectedIcons[i] : _icons[i],
                    key: ValueKey('${i}_$selected'),
                    size: 23,
                    color: selected ? AppColors.primary : muted,
                  ),
                ),
              ),
              AnimatedSize(
                duration: const Duration(milliseconds: 240),
                curve: Curves.easeOutCubic,
                child: selected
                    ? Padding(
                        padding: const EdgeInsets.only(left: 6),
                        child: Text(
                          _labels[i],
                          maxLines: 1,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                            color: dark ? const Color(0xFFC7CBFF) : AppColors.primary,
                          ),
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // -------------------------------------------------------------------- rail
  Widget _rail(BuildContext context) {
    return NavigationRail(
      selectedIndex: _index,
      onDestinationSelected: _goTo,
      labelType: NavigationRailLabelType.all,
      leading: Padding(
        padding: const EdgeInsets.only(top: 14, bottom: 8),
        child: Column(
          children: [
            IconButton(
              tooltip: 'Menu',
              icon: const Icon(Icons.menu_rounded),
              onPressed: _openDrawer,
            ),
            const SizedBox(height: 4),
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [Color(0xFF8B93F8), Color(0xFFB79CFF)]),
                borderRadius: BorderRadius.circular(14),
              ),
              alignment: Alignment.center,
              child: const Icon(Icons.auto_stories_rounded, color: Colors.white, size: 22),
            ),
          ],
        ),
      ),
      destinations: List.generate(
        _labels.length,
        (i) => NavigationRailDestination(
          icon: Icon(_icons[i]),
          selectedIcon: Icon(_selectedIcons[i], color: AppColors.primary),
          label: Text(_labels[i]),
        ),
      ),
    );
  }

  // ----------------------------------------------------------- expandable FAB
  Widget _expandableFab(BuildContext context) {
    final actions = <(IconData, String, VoidCallback)>[
      (Icons.menu_book_rounded, 'Study session', () {
        setState(() => _fabOpen = false);
        showSessionSheet(context);
      }),
      (Icons.event_repeat_rounded, 'Routine block', () {
        setState(() => _fabOpen = false);
        showRoutineSheet(context, presetDay: DateTime.now().weekday);
      }),
      (Icons.timer_rounded, 'Focus timer', () {
        setState(() => _fabOpen = false);
        Navigator.push(context, MaterialPageRoute(builder: (_) => const FocusTimerScreen()));
      }),
      (Icons.calendar_view_week_rounded, 'Routine builder', () {
        setState(() => _fabOpen = false);
        Navigator.push(context, MaterialPageRoute(builder: (_) => const RoutineBuilderScreen()));
      }),
    ];

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        if (_fabOpen)
          ...actions.asMap().entries.map((e) {
            final (icon, label, action) = e.value;
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Entrance(
                index: actions.length - e.key,
                child: FilledButton.icon(
                  onPressed: action,
                  icon: Icon(icon, size: 18),
                  label: Text(label),
                  style: FilledButton.styleFrom(
                    backgroundColor: Theme.of(context).cardColor,
                    foregroundColor: Theme.of(context).colorScheme.onSurface,
                    elevation: 3,
                    shadowColor: Colors.black.withOpacity(0.3),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
                  ),
                ),
              ),
            );
          }),
        FilledButton.icon(
          onPressed: () {
            HapticFeedback.selectionClick();
            setState(() => _fabOpen = !_fabOpen);
          },
          icon: AnimatedRotation(
            turns: _fabOpen ? 0.125 : 0,
            duration: const Duration(milliseconds: 240),
            curve: Curves.easeOutCubic,
            child: const Icon(Icons.add_rounded),
          ),
          label: Text(_fabOpen ? 'Close' : 'Add'),
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            elevation: 4,
            shadowColor: AppColors.primary.withOpacity(0.5),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
            shape: const StadiumBorder(),
          ),
        ),
      ],
    );
  }

  // --------------------------------------------------------------- shortcuts
  void _showShortcuts(int tabIndex) {
    HapticFeedback.mediumImpact();
    final ctx = context;
    final items = _shortcutsFor(tabIndex);
    if (items.isEmpty) return;
    showModalBottomSheet<void>(
      context: ctx,
      showDragHandle: true,
      builder: (sheetCtx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
              child: Text('Hold shortcuts — ${_labels[tabIndex]}',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
            ),
            for (final (icon, label, action) in items)
              ListTile(
                leading: Icon(icon, color: AppColors.primary),
                title: Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
                onTap: () {
                  Navigator.pop(sheetCtx);
                  Future.delayed(const Duration(milliseconds: 90), () {
                    if (ctx.mounted) action(ctx);
                  });
                },
              ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  List<(IconData, String, void Function(BuildContext))> _shortcutsFor(int tab) {
    final today = DateTime.now();
    final todayDay = DateTime(today.year, today.month, today.day);
    switch (tab) {
      case 0:
        return [
          (Icons.menu_book_rounded, 'Plan study session', (c) => showSessionSheet(c, presetDate: todayDay)),
          (Icons.event_repeat_rounded, 'Add routine block', (c) => showRoutineSheet(c, presetDay: today.weekday)),
          (Icons.timer_rounded, 'Start focus timer', (c) => Navigator.push(c, MaterialPageRoute(builder: (_) => const FocusTimerScreen()))),
          (Icons.calendar_view_week_rounded, 'Open routine builder', (c) => Navigator.push(c, MaterialPageRoute(builder: (_) => const RoutineBuilderScreen()))),
        ];
      case 1:
        final weakest = _ctrl.weakestSubject();
        return [
          if (weakest != null)
            (Icons.warning_amber_rounded, 'Open weakest: ${weakest.name}', (c) => Navigator.push(c, MaterialPageRoute(builder: (_) => SubjectDetailScreen(subject: weakest)))),
          (Icons.menu_book_rounded, 'Plan session for weakest', (c) {
            if (weakest != null) showSessionSheet(c, presetSubjectId: weakest.id, presetDate: todayDay);
          }),
          (Icons.menu_book_outlined, 'Browse all chapters', (c) => _goTo(2)),
        ];
      case 2:
        final weakest = _ctrl.weakestSubject();
        return [
          if (weakest != null)
            (Icons.functions_rounded, 'Formulas: ${weakest.name}', (c) {
              final chs = _ctrl.chaptersFor(weakest.id);
              ChapterDef? target;
              for (final ch in chs) {
                if (!_ctrl.isChapterDone(ch.id)) {
                  target = ch;
                  break;
                }
              }
              target ??= chs.isNotEmpty ? chs.first : null;
              if (target != null) {
                Navigator.push(
                  c,
                  MaterialPageRoute(builder: (_) => FormulaViewerScreen(chapter: target!, subject: weakest)),
                );
              }
            }),
          (Icons.bookmark_rounded, 'Go to library (use Bookmarked filter)', (c) => _goTo(2)),
        ];
      case 3:
        return [
          (Icons.upload_rounded, 'Export backup', (c) => exportBackupFlow(c)),
          (Icons.menu_book_rounded, 'Plan study session', (c) => showSessionSheet(c, presetDate: todayDay)),
        ];
      case 4:
        return [
          (Icons.event_rounded, 'Change exam date', (c) => _goTo(4)),
          (Icons.upload_rounded, 'Export backup', (c) => exportBackupFlow(c)),
          (Icons.download_rounded, 'Import backup', (c) => importBackupFlow(c)),
        ];
      default:
        return [];
    }
  }
}

class _KeepAlive extends StatefulWidget {
  final Widget child;
  const _KeepAlive({required this.child});

  @override
  State<_KeepAlive> createState() => _KeepAliveState();
}

class _KeepAliveState extends State<_KeepAlive> with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
  }
}
