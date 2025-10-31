import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/note_model.dart';
import '../screens/nav_mainscreen/new_screen.dart'; // Import for date formatting

// Assuming your Note class is available

class NoteTile extends StatelessWidget {
  final Note note;
  final VoidCallback? onRemove;

  const NoteTile({required this.note, this.onRemove, super.key});

  // Helper method to format the time
  String _formatTime(DateTime? dateTime) {
    if (dateTime == null) return 'No time recorded';

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final noteDate = DateTime(dateTime.year, dateTime.month, dateTime.day);

    if (noteDate.isAtSameMomentAs(today)) {
      // If today, show only the time
      return 'Today, ${DateFormat.jm().format(dateTime)}';
    } else if (noteDate.isAtSameMomentAs(yesterday)) {
      // If yesterday
      return 'Yesterday, ${DateFormat.jm().format(dateTime)}';
    } else {
      // Otherwise, show the full date
      return DateFormat.yMMMd().format(dateTime);
    }
  }

  @override
  Widget build(BuildContext context) {
    final formattedTime = _formatTime(note.date);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      child: ListTile(onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => NewScreen(note: note),
          ),
        );
      },
        tileColor: Theme.of(context).cardTheme.color,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
        ),
        title: Text(
          note.title,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.normal,fontSize: 15
                  ),
              note.content,
              maxLines: 2,
              overflow: TextOverflow.ellipsis, // Truncate long content
            ),
            const SizedBox(height: 4),
            // Display the formatted update time
            Text(
              'Updated: $formattedTime',
              style: const TextStyle(fontSize: 12, color: Color(0xFF78909C)),
            ),
          ],
        ),
      ),
    );
  }
}
