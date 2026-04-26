import 'package:flutter/material.dart';
import '../../app_colors.dart';

class NoteWidget extends StatefulWidget {
  const NoteWidget({super.key});
  @override
  State<NoteWidget> createState() => _NoteState();
}

class _NoteState extends State<NoteWidget> {
  final _ctrl = TextEditingController(
    text: '• Do not forget to answer the email.\n\n'
        '• I have to go out tomorrow, and I also need to pack my bag.\n\n'
        '• Buy the cargo pants.\n\n'
        '• Fix the bike tire.',
  );
  bool _editing = false;

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A14),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFF2A2A20)),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            const Icon(Icons.sticky_note_2_rounded, color: Colors.amber, size: 16),
            const SizedBox(width: 6),
            const Text('NOTE',
                style: TextStyle(color: Colors.amber, fontSize: 10,
                    fontWeight: FontWeight.w700, letterSpacing: 2)),
            const Spacer(),
            GestureDetector(
              onTap: () => setState(() => _editing = !_editing),
              child: Icon(_editing ? Icons.check_rounded : Icons.edit_rounded,
                  color: Colors.amber, size: 16),
            ),
          ]),
          const SizedBox(height: 10),
          _editing
              ? TextField(
                  controller: _ctrl,
                  maxLines: null,
                  style: const TextStyle(color: C.white, fontSize: 13, height: 1.6),
                  decoration: const InputDecoration.collapsed(hintText: 'Add a note…'),
                  cursorColor: Colors.amber,
                )
              : Text(_ctrl.text,
                  style: TextStyle(
                      color: C.white.withValues(alpha: 0.8),
                      fontSize: 13, height: 1.6)),
        ],
      ),
    );
  }
}
