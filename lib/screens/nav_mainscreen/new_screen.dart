import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/note_model.dart';
import '../../provider/note_provider.dart';

class NewScreen extends StatefulWidget {
  final Note note;

  const NewScreen({super.key, required this.note});

  @override
  State<NewScreen> createState() => _NewScreenState();
}

class _NewScreenState extends State<NewScreen> {

  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _contentController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _titleController.text = widget.note.title;
    _contentController.text = widget.note.content;
  }


  Future<void> _saveAndExit() async {
    debugPrint("➡️ Save button pressed");
    final title = _titleController.text.trim();
    final content = _contentController.text.trim();

    // ✅ Prevent saving if both fields are empty
    if (title.isEmpty && content.isEmpty) {
      debugPrint("⚠️ Empty note — not saving.");
      if (mounted) Navigator.pop(context);
      return;
    }

    try {
      final provider = Provider.of<NoteProvider>(context, listen: false);
      widget.note.title = title;
      widget.note.content = content;
      widget.note.date = DateTime.now();
      await provider.saveNote(widget.note);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      debugPrint("❌ Error in saveAndExit: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
          title: const Text('Edit Note'),
          leading: BackButton(
            // ✅ FIX: Use the async save-and-exit function
            onPressed: _saveAndExit,
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.save),
              onPressed: _saveAndExit,
            )
          ]),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: <Widget>[
            TextField(
              controller: _titleController,
              style:
                  const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              decoration: const InputDecoration(
                hintText: 'Title',
                border: InputBorder.none,
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: TextField(
                controller: _contentController,
                keyboardType: TextInputType.multiline,
                maxLines: null,
                decoration: const InputDecoration(
                  hintText: 'Content',
                  border: InputBorder.none,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
