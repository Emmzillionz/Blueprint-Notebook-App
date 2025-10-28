import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/note_provider.dart';


class ArchiveScreen extends StatelessWidget {
  const ArchiveScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Listen to the provider for updates
    final noteProvider = context.watch<NoteProvider>();
    final archivedList = noteProvider.archivedNotes;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Archived Notes'),
      ),
      body: archivedList.isEmpty
          ? const Center(
              child: Text(
                'No notes currently archived.',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            )
          : ListView.builder(
              itemCount: archivedList.length,
              itemBuilder: (context, index) {
                final note = archivedList[index];

                // You can add a button/swipe action here to UN-ARCHIVE if needed
                return ListTile(
                  title: Text(note.title),
                  subtitle: Text('Archived on: ${note.date}'),
                );
              },
            ),
    );
  }
}
