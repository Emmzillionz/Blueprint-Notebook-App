import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import '../models/note_model.dart';

class NoteProvider with ChangeNotifier {
  List<Note> _allNotes = [];
  String _searchQuery = '';
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _notesSubscription;
  GlobalKey<SliverAnimatedListState>? _listKey; // Keep this for animations

  String? get currentUserId => FirebaseAuth.instance.currentUser?.uid;
  User? get currentUser => _auth.currentUser;

  List<Note> get archivedNotes =>
      _allNotes.where((note) => note.isArchived).toList();
  List<Note> get activeNotes =>
      _allNotes.where((note) => !note.isArchived).toList();

  List<Note> get notes {
    if (_searchQuery.isEmpty) {
      return _allNotes;
    }
    final query = _searchQuery.toLowerCase();
    return _allNotes.where((note) {
      return note.title.toLowerCase().contains(query) ||
          note.content.toLowerCase().contains(query);
    }).toList();
  }

  void setListKey(GlobalKey<SliverAnimatedListState> key) {
    _listKey = key;
  }

  String get searchQuery => _searchQuery;

  // --- INITIALIZATION AND DISPOSAL ---
  Future<void> init() async {
    if (currentUserId == null) return;
    _fetchNotesStream();
    debugPrint('✅ NoteProvider initialized with Firestore stream.');
  }

  @override
  void dispose() {
    _notesSubscription?.cancel();
    _notesSubscription = null;
    super.dispose();
  }

  void _fetchNotesStream() {
    final userId = _auth.currentUser?.uid;
    if (userId == null) {
      _notesSubscription?.cancel();
      _allNotes.clear();
      notifyListeners();
      return;
    }

    _notesSubscription?.cancel();

    _notesSubscription = _firestore
        .collection('users')
        .doc(userId)
        .collection('notes')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .listen((snapshot) {
      _allNotes = snapshot.docs
          .map((doc) => Note.fromFirestore(doc, null))
          .toList();
      notifyListeners();
    });
  }

  // --- CREATE / UPDATE METHODS ---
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
        note.id = newDoc.id;
        await newDoc.set(note.toFirestore());
      } else {
        // ✏️ Update existing note
        await notesRef.doc(note.id).set(
          note.toFirestore(),
          SetOptions(merge: true),
        );
      }
      debugPrint("✅ Note saved successfully: ${note.id}");
    } catch (e) {
      debugPrint("❌ Error saving note: $e");
      rethrow;
    }
  }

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

  NoteProvider() {
    _auth.userChanges().listen((user) {
      if (user != null) {
        _fetchNotesStream();
      } else {
        _notesSubscription?.cancel();
        _allNotes.clear();
        notifyListeners();
      }
    });
  }

  void updateNote(Note updatedNote) {
    final index = _allNotes.indexWhere((note) => note.id == updatedNote.id);
    if (index != -1) {
      _allNotes[index] = updatedNote;
      notifyListeners();
    }
  }

  Future<void> archiveNote(String id) async {
    final userId = FirebaseAuth.instance.currentUser!.uid;
    await FirebaseFirestore.instance
        .collection('users')
        .doc(userId)
        .collection('notes')
        .doc(id)
        .update({'isArchived': true});

    final index = _allNotes.indexWhere((note) => note.id == id);
    if (index != -1) {
      _allNotes[index].isArchived = true;
      notifyListeners();
    }
  }

  Future<void> unarchiveNote(String id) async {
    final userId = FirebaseAuth.instance.currentUser!.uid;
    await FirebaseFirestore.instance
        .collection('users')
        .doc(userId)
        .collection('notes')
        .doc(id)
        .update({'isArchived': false});

    final index = _allNotes.indexWhere((note) => note.id == id);
    if (index != -1) {
      _allNotes[index].isArchived = false;
      notifyListeners();
    }
  }


  Future<void> deleteNote(String id) async {
    final userId = FirebaseAuth.instance.currentUser!.uid;
    await FirebaseFirestore.instance
        .collection('users')
        .doc(userId)
        .collection('notes')
        .doc(id)
        .delete();

    _allNotes.removeWhere((note) => note.id == id);
    notifyListeners();
  }

  // Optional: seed with demo data for testing
  void seedDemo() {
    _allNotes.clear();
    _allNotes.addAll([
      Note(
        id: '1',
        userId: 'local',
        title: 'Welcome',
        content: 'Tap to edit. Swipe to archive.',
        date: DateTime.now(),
      ),
      Note(
        id: '2',
        userId: 'local',
        title: 'Sample',
        content: 'This is a sample note.',
        date: DateTime.now().subtract(const Duration(minutes: 5)),
      ),
    ]);
    notifyListeners();
  }
}
