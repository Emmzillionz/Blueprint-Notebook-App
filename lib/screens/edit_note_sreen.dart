import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/note_model.dart';
import '../models/note_provider.dart';

// Assuming your Note and NoteProvider classes are defined as before

class EditNoteScreen extends StatefulWidget {

  final Note note; // The note to be edited (or a new placeholder note)

  const EditNoteScreen({required this.note, super.key});
  @override
  State<EditNoteScreen> createState() => _EditNoteScreenState();
}

class _EditNoteScreenState extends State<EditNoteScreen> {
  late Note _editableNote;
  late TextEditingController _titleController;
  late TextEditingController _contentController;
  late NoteProvider _noteProvider;
  Timer? _debounce;
  @override
  void initState() {
    super.initState();
    // Create a mutable copy of the note for local editing
    _editableNote = widget.note;

    _titleController = TextEditingController(text: _editableNote.title);
    _contentController = TextEditingController(text: _editableNote.content);

    // Get provider access (listen: false)
    _noteProvider = Provider.of<NoteProvider>(context, listen: false);

    // --- AUTO-SAVE ON TYPING (The "done typing" part) ---
    _titleController.addListener(_autoSave);
    _contentController.addListener(_autoSave);
  }

  void _autoSave() {
    if (_debounce?.isActive ?? false) _debounce!.cancel();

    // Debounce logic: Wait 500ms before triggering the actual save logic
    _debounce = Timer(const Duration(milliseconds: 500), () {
      final newTitle = _titleController.text.trim();
      final newContent = _contentController.text.trim();

      // Check for empty note
      if (widget.note.id.isEmpty && newTitle.isEmpty && newContent.isEmpty) {
        return;
      }

      // Update local Note object
      widget.note.title = newTitle.isNotEmpty ? newTitle : 'Untitled Note';
      widget.note.content = newContent;

      final noteProvider = Provider.of<NoteProvider>(context, listen: false);

      // CRITICAL: Since this is auto-save, we can fire and forget (no await)
      // but the ID MUST be correctly assigned inside saveNote (as fixed previously).
      noteProvider.saveNote(widget.note);
    });
  }

  // --- SAVE BUTTON LOGIC ---
  // lib/screens/edit_note_sreen.dart

// 1. Ensure this method is asynchronous and awaits the save operation
  Future<void> _saveAndExit(BuildContext context) async {
    // 1. Get the final values from controllers
    final newTitle = _titleController.text.trim();
    final newContent = _contentController.text.trim();

    // 2. Check for empty/delete logic
    if (widget.note.id.isEmpty && newTitle.isEmpty && newContent.isEmpty) {
      // If it's a new, empty note, just pop without saving/deleting anything.
      Navigator.of(context).pop();
      return;
    }

    // 3. Update the local Note object
    widget.note.title = newTitle.isNotEmpty ? newTitle : 'Untitled Note';
    widget.note.content = newContent;

    // 4. Get the provider and call the save function
    final noteProvider = Provider.of<NoteProvider>(context, listen: false);

    // 💡 CRITICAL FIX: AWAIT the save operation before popping
    await noteProvider.saveNote(widget.note);

    // 5. Only pop the screen AFTER the save is successfully written to the database
    Navigator.of(context).pop();
  }

// You should connect this to your BackButton or Save button:
// onPressed: () => _saveAndExit(context),

  @override
  void dispose() {
    _debounce?.cancel(); // Cancel the timer when the widget is disposed
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  // --- UI Layout ---
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Note'),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: (){_saveAndExit(context);}

            // Explicit save
          ),
        ],
      ),
      body: WillPopScope(
        onWillPop: () async {
          // --- AUTO-SAVE ON NAVIGATION (Moving out without pressing save) ---
          _autoSave();
          return true; // Allow navigation to proceed
        },
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: <Widget>[
              TextField(
                controller: _titleController,
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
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
      ),
    );
  }
}