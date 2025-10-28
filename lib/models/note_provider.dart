import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import '../models/note_model.dart';

class NoteProvider with ChangeNotifier {
  // --- Data & State ---
  List<Note> _allNotes = []; // Holds ALL notes (Active + Archived)
  String _searchQuery = '';
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  // --- Synchronization & Lifecycle ---
  // Hive box is removed
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _notesSubscription;
  GlobalKey<SliverAnimatedListState>? _listKey; // Keep this for animations

  // --- GETTERS ---
  String? get currentUserId => FirebaseAuth.instance.currentUser?.uid;

  // Filters the list based on the search query AND excludes archived notes
  List<Note> get notes {
    List<Note> activeNotes = _allNotes.where((n) => !n.isArchived).toList();
    if (_searchQuery.isEmpty) {
      return activeNotes;
    }
    final query = _searchQuery.toLowerCase();
    return activeNotes.where((note) {
      return note.title.toLowerCase().contains(query) ||
          note.content.toLowerCase().contains(query);
    }).toList();
  }
  User? get currentUser => _auth.currentUser;

  List<Note> get archivedNotes {
    return _allNotes.where((n) => n.isArchived).toList();
  }

  void setListKey(GlobalKey<SliverAnimatedListState> key) {
    _listKey = key;
  }

  String get searchQuery => _searchQuery;

  // --- INITIALIZATION AND DISPOSAL ---
  Future<void> init() async {
    if (currentUserId == null) return;

    // Hive init logic is removed. We start the stream immediately.
    _fetchNotesStream();
    debugPrint('✅ NoteProvider initialized with Firestore stream.');
  }

  @override
  void dispose() {
    _notesSubscription?.cancel();
    _notesSubscription = null;
    super.dispose();
  }

  // --- DATA SYNCHRONIZATION (Firestore Listener) ---
  void _fetchNotesStream() {
    final userId = currentUserId;
    if (userId == null) {
      _notesSubscription?.cancel();
      _notesSubscription = null;
      _allNotes.clear();
      notifyListeners();
      return;
    }

    _notesSubscription?.cancel();

    final userNotesQuery = _firestore
        .collection('users')
        .doc(userId)
        .collection('notes')
        .orderBy('timestamp', descending: true)
        .snapshots();

    _notesSubscription = userNotesQuery.listen((snapshot) {
      _allNotes = snapshot.docs.map((doc) {
        return Note.fromFirestore(doc, null);
      }).toList();

      notifyListeners();
    });
  }

  // --- CRUD AND ARCHIVING METHODS (Firestore only) ---

  Note createNewNotePlaceholder() {
    final userId = currentUserId;
    if (userId == null) throw Exception("User not logged in.");
    return Note(
      id: '',
      userId: userId,
      title: '',
      content: '',
      date: DateTime.now(),
      isArchived: false,
    );
  }

  // lib/models/note_provider.dart (Snippet)

  Future<void> saveNote(Note note) async {
    final uid = _auth.currentUser!.uid;
    final notesRef = _firestore
        .collection('users')
        .doc(uid)
        .collection('notes');

    try {
      if (note.id.isEmpty) {
        // 🆕 Create a new note
        final newDoc = notesRef.doc();
        note.id = newDoc.id; // assign Firestore ID back to the object
        await newDoc.set(note.toFirestore());
      } else {
        // ✏️ Update existing note (or create if missing)
        await notesRef.doc(note.id).set(
          note.toFirestore(),
          SetOptions(merge: true),
        );
      }
      debugPrint("✅ Note saved successfully: ${note.id}");
    } catch (e) {
      debugPrint("❌ Error saving note: $e");
      rethrow; // optional: rethrow if you want UI to handle it
    }
  }

  // Future<void> saveNote(Note note) async {
  //   // Just log to console for now
  //   debugPrint("📝 saveNote called");
  //   debugPrint("Title: ${note.title}");
  //   debugPrint("Content: ${note.content}");
  //   debugPrint("ID: ${note.id}");
  //
  //   // Simulate a short delay so you can see async behavior
  //   await Future.delayed(const Duration(milliseconds: 300));
  //
  //   // No Firebase writes here
  // }


  Future<void> removeNote(String noteId) async {
    await FirebaseFirestore.instance.collection('notes').doc(noteId).delete();
  }

  Future<Note?> archiveNote(String noteId) async {
    final noteIndex = _allNotes.indexWhere((n) => n.id == noteId);
    if (noteIndex == -1) return null;

    final originalNote = _allNotes[noteIndex];

    await FirebaseFirestore.instance.collection('notes').doc(noteId).update({
      'isArchived': true,
      'timestamp': Timestamp.now(),
      'date': Timestamp.now(),
    });
    // The stream listener handles the local list update and notification.
    return originalNote;
  }

  Future<void> unarchiveNote(Note note) async {
    await FirebaseFirestore.instance.collection('notes').doc(note.id).update({
      'isArchived': false,
      'timestamp': Timestamp.now(),
      'date': Timestamp.now(),
    });
    // The stream listener handles the local list update and notification.
  }

  // --- SEARCH AND LOGOUT ---
  void updateSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  Future<void> signOut() async {
    _notesSubscription?.cancel();
    _notesSubscription = null;

    _allNotes.clear();
    notifyListeners();

    await FirebaseAuth.instance.signOut();
  }
  Future<void> deleteNote(String noteId) async {
    final userId = currentUser?.uid; // Use the getter defined previously
    if (userId == null) return;

    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('notes')
          .doc(noteId)
          .delete();
      // The stream listener will handle the UI update after deletion
    } catch (e) {
      debugPrint("Error deleting note: $e");
      // Handle error appropriately (e.g., show a snackbar)
    }
  }
}