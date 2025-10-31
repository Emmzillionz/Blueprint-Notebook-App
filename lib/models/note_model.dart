import 'package:cloud_firestore/cloud_firestore.dart';
// Hive import is removed

class Note {
  // Hive fields and annotations removed
  String id; // ID should remain final (immutable)
  String userId; // Make mutable (non-final)
  String title; // Make mutable (non-final)
  String content; // Make mutable (non-final)
   DateTime date; // Date can remain final if you don't update it directly
  final bool isArchived;

  Note({
    required this.id,
    required this.userId,
    required this.title,
    required this.content,
    required this.date,
     this.isArchived = false,
  });

  Note copyWith({
    String? id,
    String? userId,
    String? title,
    String? content,
    DateTime? date,
    bool? isArchived,
  }) {
    return Note(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      date: date ?? this.date,
      isArchived: isArchived ?? this.isArchived,
      userId: userId ?? this.userId,
    );
  }

  factory Note.fromFirestore(
      DocumentSnapshot<Map<String, dynamic>> snapshot,
      SnapshotOptions? options,
      ) {
    final data = snapshot.data()!;
    final dateTimestamp = data['date'] as Timestamp?;
    final DateTime noteDate = dateTimestamp?.toDate() ?? DateTime.now();

    return Note(
      id: snapshot.id,
      userId: data['userId'] as String? ?? '',
      title: data['title'] as String? ?? '',
      content: data['content'] as String? ?? '',
      isArchived: data['isArchived'] as bool? ?? false,
      date: noteDate,
    );
  }

  Map<String, Object?> toFirestore() {
    return {
      'userId': userId,
      'title': title,
      'content': content,
      'date': Timestamp.fromDate(date),
      'isArchived': isArchived,
      'timestamp': Timestamp.now(),
    };
  }
}