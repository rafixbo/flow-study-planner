import 'package:flutter/material.dart';
import '../services/storage_service.dart';
import '../models/subject.dart';
import '../models/routine_block.dart';

class RoutineBuilderScreen extends StatefulWidget {
  const RoutineBuilderScreen({super.key});

  @override
  State<RoutineBuilderScreen> createState() => _RoutineBuilderScreenState();
}

class _RoutineBuilderScreenState extends State<RoutineBuilderScreen> {
  int _selectedDay = 1; // 1=Mon
  final Map<int, List<RoutineBlock>> _blocks = {};
  final _titleCtrl = TextEditingController();
  int _sh = 9, _sm = 0, _eh = 10, _em = 0;
  String _type = 'routine'; // routine | study
  String? _subjectId;

  final List<String> _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final dayBlocks = _blocks[_selectedDay] ?? [];

    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        title: const Text('Routine Builder', style: TextStyle(fontWeight: FontWeight.w800, color: Colors.white)),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Column(
        children: [
          // Day selector
          SizedBox(
            height: 60,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _days.length,
              itemBuilder: (context, i) {
                final day = i + 1;
                final selected = _selectedDay == day;
                return GestureDetector(
                  onTap: () => setState(() => _selectedDay = day),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    decoration: BoxDecoration(
                      color: selected ? const Color(0xFF6366F1) : const Color(0xFF1E293B),
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(color: selected ? const Color(0xFF6366F1) : Colors.white12),
                    ),
                    child: Center(
                      child: Text(
                        _days[i],
                        style: TextStyle(
                          color: selected ? Colors.white : Colors.white54,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          // Add block form
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: const Color(0xFF1E293B), borderRadius: BorderRadius.circular(20)),
              child: Column(
                children: [
                  TextField(
                    controller: _titleCtrl,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: 'Block title (e.g. Physics study)',
                      hintStyle: TextStyle(color: Colors.grey[600]),
                      filled: true,
                      fillColor: Colors.black.withOpacity(0.2),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(child: _timePicker('Start', _sh, _sm, (h, m) => setState(() { _sh = h; _sm = m; }))),
                      const SizedBox(width: 12),
                      Expanded(child: _timePicker('End', _eh, _em, (h, m) => setState(() { _eh = h; _em = m; }))),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Text('Type', style: TextStyle(fontSize: 13, color: Colors.white54)),
                      const SizedBox(width: 12),
                      ChoiceChip(
                        label: const Text('Routine'),
                        selected: _type == 'routine',
                        onSelected: (v) => setState(() => _type = 'routine'),
                        selectedColor: const Color(0xFF6366F1),
                      ),
                      const SizedBox(width: 8),
                      ChoiceChip(
                        label: const Text('Study'),
                        selected: _type == 'study',
                        onSelected: (v) => setState(() => _type = 'study'),
                        selectedColor: const Color(0xFF6366F1),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 44,
                    child: ElevatedButton(
                      onPressed: _addBlock,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF6366F1),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text('Add Block', style: TextStyle(fontWeight: FontWeight.w700)),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          // Blocks list
          Expanded(
            child: dayBlocks.isEmpty
                ? const Center(child: Text('No blocks for this day', style: TextStyle(color: Colors.white54)))
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: dayBlocks.length,
                    itemBuilder: (context, i) {
                      final b = dayBlocks[i];
                      final subject = b.subjectId != null
                          ? [] // would lookup subject
                          : null;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Dismissible(
                          key: Key(b.id),
                          onDismissed: (_) => setState(() => _blocks[_selectedDay]!.removeAt(i)),
                          background: Container(color: Colors.red, alignment: Alignment.centerRight, child: const Padding(padding: EdgeInsets.only(right: 20), child: Icon(Icons.delete, color: Colors.white))),
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(color: const Color(0xFF1E293B), border: Border.all(color: Colors.white12), borderRadius: BorderRadius.circular(16)),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 16,
                                  backgroundColor: const Color(0xFF6366F1).withOpacity(0.2),
                                  child: Text(b.icon.isNotEmpty ? b.icon.substring(0, 1) : 'A', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.white)),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(b.title, style: const TextStyle(fontWeight: FontWeight.w700, color: Colors.white)),
                                      Text('${_fmt(b.startHour)}:${_fmt(b.startMinute)} - ${_fmt(b.endHour)}:${_fmt(b.endMinute)}  •  ${b.type.toUpperCase()}', style: const TextStyle(fontSize: 12, color: Colors.white54)),
                                    ],
                                  ),
                                ),
                                const Icon(Icons.delete_outline, color: Colors.white38),
                              ],
                            ),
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

  Widget _timePicker(String label, int h, int m, void Function(int, int) onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.white54)),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(
              child: DropdownButton<int>(
                value: h,
                underline: const SizedBox(),
                dropdownColor: const Color(0xFF1E293B),
                style: const TextStyle(color: Colors.white),
                items: List.generate(24, (i) {
                  return DropdownMenuItem(
                    value: i,
                    child: Text('${i.toString().padLeft(2, '0')}'),
                  );
                }).toList(),
                onChanged: (v) => onChanged(v!, m),
              ),
            ),
            const Text(':', style: TextStyle(color: Colors.white)),
            Expanded(
              child: DropdownButton<int>(
                value: m,
                underline: const SizedBox(),
                dropdownColor: const Color(0xFF1E293B),
                style: const TextStyle(color: Colors.white),
                items: [0, 15, 30, 45].map((i) {
                  return DropdownMenuItem(
                    value: i,
                    child: Text('${i.toString().padLeft(2, '0')}'),
                  );
                }).toList(),
                onChanged: (v) => onChanged(h, v!),
              ),
            ),
          ],
        ),
      ],
    );
  }

  String _fmt(int n) => n.toString().padLeft(2, '0');

  void _addBlock() {
    if (_titleCtrl.text.isEmpty) return;
    setState(() {
      final b = RoutineBlock(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        dayOfWeek: _selectedDay,
        startHour: _sh, startMinute: _sm,
        endHour: _eh, endMinute: _em,
        title: _titleCtrl.text,
        type: _type,
        subjectId: _subjectId,
        icon: 'access_alarm',
        color: '#6366f1',
      );
      _blocks.putIfAbsent(_selectedDay, () => []).add(b);
      _titleCtrl.clear();
    });
  }
}
