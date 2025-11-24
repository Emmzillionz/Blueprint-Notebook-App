import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../provider/note_provider.dart';
import '../nav_mainscreen/new_screen.dart';

class ArchiveScreen extends StatelessWidget {
  const ArchiveScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<NoteProvider>();
    final archivedNotes = provider.notes.where((n) => n.isArchived).toList();
    return Scaffold(
      appBar: AppBar(title: const Text("Archived Notes")),
      body: archivedNotes.isEmpty
          ? const Center(child: Text('No archived notes'))
          : ListView.builder(
              itemCount: archivedNotes.length,
              itemBuilder: (context, index) {
                final note = archivedNotes[index];
                return Card(
                  margin:
                      const EdgeInsets.symmetric(horizontal: 22, vertical: 15),
                  child: ListTile(
                    tileColor: Theme.of(context).cardTheme.color,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    title: Text(
                      note.title,
                      style: Theme.of(context)
                          .textTheme
                          .titleLarge
                          ?.copyWith(fontWeight: FontWeight.w900),
                    ),
                    subtitle: Text(
                      note.content,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.normal, fontSize: 15),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis, // Truncate long content
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.unarchive),
                      onPressed: () {
                        context.read<NoteProvider>().unarchiveNote(note.id);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Note restored')),
                        );
                      },
                    ),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => NewScreen(note: note)),
                      );
                    },
                  ),
                );
              },
            ),
    );
  }
}
