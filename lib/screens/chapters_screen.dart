import 'package:flutter/material.dart';
import '../services/storage_service.dart';
import '../models/subject.dart';
import '../models/chapter.dart';
import 'formula_viewer_screen.dart';

class ChaptersScreen extends StatefulWidget {
  final Subject? subject;
  final List<Chapter> allChapters;
  const ChaptersScreen({super.key, this.subject, required this.allChapters});

  @override
  State<ChaptersScreen> createState() => _ChaptersScreenState();
}

class _ChaptersScreenState extends State<ChaptersScreen> {
  @override
  Widget build(BuildContext context) {
    final chapters = widget.subject == null
        ? <Chapter>[]
        : widget.allChapters.where((c) => c.subjectId == widget.subject!.id).toList()
          ..sort((a, b) => a.number.compareTo(b.number));

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(widget.subject?.name ?? 'Chapters', style: const TextStyle(fontWeight: FontWeight.w800)),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: widget.subject == null || chapters.isEmpty
          ? const Center(child: Text('No chapters yet.'))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: chapters.length,
              itemBuilder: (context, i) {
                final c = chapters[i];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      border: Border.all(color: Colors.white12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: Color(int.parse('0xFF${widget.subject!.color}')).withOpacity(0.2),
                        child: Text('${c.number}', style: const TextStyle(fontWeight: FontWeight.w800, color: Colors.white, fontSize: 16)),
                      ),
                      title: Text(c.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 4),
                          Text(c.summary, style: const TextStyle(fontSize: 12)),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Checkbox(value: c.isCompleted, onChanged: (_) {}, activeColor: const Color(0xFF818CF8)),
                              const SizedBox(width: 8),
                              const Text('Mark complete', style: TextStyle(fontSize: 12)),
                              const Spacer(),
                              const Icon(Icons.chevron_right, color: Colors.white38),
                            ],
                          ),
                        ],
                      ),
                      trailing: const Icon(Icons.menu_book_outlined, color: Color(0xFF818CF8)),
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => FormulaViewerScreen(chapter: c, subject: widget.subject!))),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
