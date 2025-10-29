import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/note_provider.dart';

class ArchiveScreen extends StatelessWidget {
  const ArchiveScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final archivedNotes = context.watch<NoteProvider>().archivedNotes;

    return Scaffold(
      appBar: AppBar(title: const Text("Archived Notes")),
      body: ListView.builder(
        itemCount: archivedNotes.length,
        itemBuilder: (context, index) {
          final note = archivedNotes[index];
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22,vertical: 15),
            child: ListTile(
              shape: RoundedRectangleBorder(
                side: const BorderSide(
                  width: 1,
                  color: Colors.black,
                ),
                borderRadius: BorderRadius.circular(15),
              ),
              title: Text(note.title,style: TextStyle(fontSize: 20,fontWeight: FontWeight.w700,color: Color(0xFF263238),)),
              subtitle: Text(note.content,style: TextStyle(fontSize: 15,fontWeight: FontWeight.w400)),
              trailing: IconButton(
                icon: const Icon(Icons.unarchive),
                onPressed: () {
                  context.read<NoteProvider>().unarchiveNote(note.id);
                },
              ),
            ),
          );
        },
      ),
    );
  }
}
