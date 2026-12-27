import 'package:flutter/material.dart';
import '../models/study_session.dart';

class FocusTimerScreen extends StatefulWidget {
  final StudySession session;
  const FocusTimerScreen({super.key, required this.session});

  @override
  State<FocusTimerScreen> createState() => _FocusTimerScreenState();
}

class _FocusTimerScreenState extends State<FocusTimerScreen> with TickerProviderStateMixin {
  int _seconds = 25 * 60; // 25 min default
  bool _running = false;
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _seconds = widget.session.durationMinutes * 60;
    _controller = AnimationController(vsync: this, duration: Duration(seconds: _seconds));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _toggle() {
    setState(() => _running = !_running);
    if (_running) {
      _controller = AnimationController(vsync: this, duration: Duration(seconds: _seconds));
      _controller.forward();
    } else {
      _controller.stop();
    }
  }

  void _reset() {
    setState(() {
      _running = false;
      _seconds = widget.session.durationMinutes * 60;
    });
    _controller.stop();
  }

  @override
  Widget build(BuildContext context) {
    final mins = (_seconds ~/ 60).toString().padLeft(2, '0');
    final secs = (_seconds % 60).toString().padLeft(2, '0');
    final progress = 1 - (_seconds / (widget.session.durationMinutes * 60));

    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      body: Column(
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(24),
              alignment: Alignment.center,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(widget.session.title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Colors.white)),
                  const SizedBox(height: 8),
                  Text(widget.session.subjectId, style: TextStyle(fontSize: 14, color: Colors.grey[500])),
                  const SizedBox(height: 40),
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        width: 220,
                        height: 220,
                        child: CircularProgressIndicator(
                          value: progress,
                          strokeWidth: 14,
                          backgroundColor: Colors.white10,
                          valueColor: const AlwaysStoppedAnimation(Color(0xFF6366F1)),
                        ),
                      ),
                      Text(
                        '$mins:$secs',
                        style: const TextStyle(fontSize: 56, fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: -2),
                      ),
                    ],
                  ),
                  const SizedBox(height: 40),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        icon: Icon(_running ? Icons.pause : Icons.play_arrow, size: 36, color: Colors.white),
                        onPressed: _toggle,
                      ),
                      const SizedBox(width: 20),
                      IconButton(
                        icon: const Icon(Icons.refresh, size: 30, color: Colors.white54),
                        onPressed: _reset,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24),
            child: SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF6366F1), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                child: const Text('Complete Session', style: TextStyle(fontWeight: FontWeight.w700)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
