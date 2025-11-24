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
  late TextEditingController _titleController;
  late TextEditingController _contentController;

  late String _originalTitle;
  late String _originalContent;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.note.title);
    _contentController = TextEditingController(text: widget.note.content);

    // ✅ Store originals for comparison
    _originalTitle = widget.note.title;
    _originalContent = widget.note.content;
  }

  Future<void> _saveAndExit() async {
    debugPrint("➡️ Save button pressed");
    final title = _titleController.text.trim();
    final content = _contentController.text.trim();

    // ✅ Prevent saving if both fields are empty (new note case)
    if (widget.note.id.isEmpty && title.isEmpty && content.isEmpty) {
      debugPrint("⚠️ Empty new note — not saving.");
      if (mounted) Navigator.pop(context);
      return;
    }

    // ✅ Prevent saving if nothing changed (existing note case)
    if (title == _originalTitle && content == _originalContent) {
      debugPrint("ℹ️ No changes detected — not saving.");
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
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(widget.note.id.isEmpty ? 'New Note' : 'Edit Note'),
        leading: BackButton(onPressed: _saveAndExit),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _saveAndExit,
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: <Widget>[
            TextField(
              controller: _titleController,
              style:  Theme.of(context).textTheme.displaySmall?.copyWith(
                fontWeight: FontWeight.w400,
                fontSize: 16,
                color: const Color(0xFF9E9EA4),
              ),
              decoration: InputDecoration(
                hintText: 'Title',
                border: InputBorder.none,
                hintStyle:
                Theme.of(context).textTheme.displaySmall?.copyWith(
                  fontWeight: FontWeight.w400,
                  fontSize: 16,
                  color: const Color(0xFF9E9EA4),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: TextField(
                controller: _contentController,
                keyboardType: TextInputType.multiline,
                maxLines: null,
                decoration: InputDecoration(
                  hintStyle:
                  Theme.of(context).textTheme.displaySmall?.copyWith(
                    fontWeight: FontWeight.w400,
                    fontSize: 16,
                    color: const Color(0xFF9E9EA4),
                  ),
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
