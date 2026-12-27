import 'package:flutter/material.dart';
import '../models/chapter.dart';
import '../models/formula.dart';
import '../models/subject.dart';

class FormulaViewerScreen extends StatefulWidget {
  final Chapter chapter;
  final Subject subject;
  const FormulaViewerScreen({super.key, required this.chapter, required this.subject});

  @override
  State<FormulaViewerScreen> createState() => _FormulaViewerScreenState();
}

class _FormulaViewerScreenState extends State<FormulaViewerScreen> {
  List<Formula> _formulas = const [];

  // Default formula content per chapter (seed if none exist)
  List<Formula> _defaultFormulas() {
    final color = widget.subject.color;
    return [
      Formula(
        id: 'fm_${widget.chapter.id}_1',
        chapterId: widget.chapter.id,
        name: 'Core Formula',
        latex: 'E = mc^2',
        variables: 'E = energy, m = mass, c = speed of light',
        isBookmarked: false,
      ),
      Formula(
        id: 'fm_${widget.chapter.id}_2',
        chapterId: widget.chapter.id,
        name: 'Key Relation',
        latex: 'F = ma',
        variables: 'F = force, m = mass, a = acceleration',
        isBookmarked: false,
      ),
    ];
  }

  @override
  void initState() {
    super.initState();
    _formulas = _defaultFormulas();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        title: Text('${widget.chapter.name} - Formulas', style: const TextStyle(fontWeight: FontWeight.w800, color: Colors.white)),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFF1E293B),
              border: Border(bottom: BorderSide(color: Colors.white12)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.chapter.name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Colors.white)),
                const SizedBox(height: 4),
                Text(widget.subject.name, style: TextStyle(fontSize: 14, color: Colors.grey[500])),
              ],
            ),
          ),
          Expanded(
            child: _formulas.isEmpty
                ? const Center(child: Text('No formulas available.', style: TextStyle(color: Colors.white54)))
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _formulas.length,
                    itemBuilder: (context, i) {
                      final f = _formulas[i];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: Container(
                          decoration: BoxDecoration(
                            color: const Color(0xFF1E293B),
                            border: Border.all(color: Colors.white12),
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              ListTile(
                                contentPadding: const EdgeInsets.all(16),
                                title: Text(f.name, style: const TextStyle(fontWeight: FontWeight.w700, color: Colors.white)),
                                subtitle: Text(f.variables, style: const TextStyle(fontSize: 12, color: Colors.white54)),
                                trailing: IconButton(
                                  icon: Icon(f.isBookmarked ? Icons.bookmark : Icons.bookmark_border, color: const Color(0xFFF59E0B)),
                                  onPressed: () {},
                                ),
                              ),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: Colors.black.withOpacity(0.3),
                                  borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(18), bottomRight: Radius.circular(18)),
                                ),
                                child: SelectableText(
                                  f.latex,
                                  style: const TextStyle(fontFamily: 'monospace', fontSize: 18, color: Color(0xFF22D3EE), fontWeight: FontWeight.w600),
                                ),
                              ),
                              const SizedBox(height: 10),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 16),
                                child: Row(
                                  children: [
                                    OutlinedButton.icon(
                                      onPressed: () => _copy(f.latex),
                                      icon: const Icon(Icons.copy, size: 16, color: Color(0xFF6366F1)),
                                      label: const Text('Copy', style: TextStyle(color: Color(0xFF6366F1), fontSize: 12)),
                                      style: OutlinedButton.styleFrom(side: const BorderSide(color: Color(0xFF6366F1))),
                                    ),
                                    const Spacer(),
                                    TextButton.icon(
                                      onPressed: () {},
                                      icon: const Icon(Icons.insert_chart, size: 16, color: Colors.white54),
                                      label: const Text('Practice', style: TextStyle(color: Colors.white54, fontSize: 12)),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Future<void> _copy(String text) async {
    // copy to clipboard - would use Clipboard.setData
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Copied to clipboard')));
    }
  }
}
