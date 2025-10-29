import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'package:gemini_provider/screens/nav_mainscreen/new_screen.dart';

import 'package:provider/provider.dart';

import '../../components/note_tile.dart';
import '../../models/note_model.dart';
import '../../models/note_provider.dart';
import '../edit_note_sreen.dart';

class HomeNote extends StatefulWidget {
  const HomeNote({super.key});

  @override
  State<HomeNote> createState() => _HomeNoteState();
}

class _HomeNoteState extends State<HomeNote> {
  // 1. Define the GlobalKey
  final GlobalKey<SliverAnimatedListState> _listKey = GlobalKey();

  // 2. Controller for the search bar
  final TextEditingController _searchController = TextEditingController();

  // Listener called whenever the search text changes
  void _onSearchChanged() {
    // Use context.read<T>() for methods that don't need a rebuild here
    context.read<NoteProvider>().updateSearchQuery(_searchController.text);
  }

  void _clearSearch() {
    _searchController
        .clear(); // This clears the text field, which triggers _onSearchChanged to update provider
    // Since the controller listener calls provider.updateSearchQuery('')
    // the provider will automatically refresh the list.
  }

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);

    // 💡 CRITICAL: Pass the key to the provider once the context is ready.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<NoteProvider>();
      provider.setListKey(_listKey);

      // If your NoteProvider.init() is not called in MultiProvider,
      // you would call it here: provider.init();
    });
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final newNote = Provider.of<NoteProvider>(context, listen: false)
        .createNewNotePlaceholder();
    final noteProvider = context.watch<NoteProvider>();
    final notesList = noteProvider.notes;
    final isSearching = noteProvider.searchQuery.isNotEmpty;

    Widget buildContent() {
      if (isSearching && notesList.isEmpty) {
        // Show "No Results" message
        return const SliverFillRemaining(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.search_off, size: 60, color: Color(0xFF546E7A)),
                SizedBox(height: 10),
                Text(
                  "No results found for your search.",
                  style: TextStyle(fontSize: 18, color: Colors.black),
                ),
                SizedBox(height: 20),
              ],
            ),
          ),
        );
      } else {
        // Show the Animated List
        return SliverAnimatedList(
          key: _listKey, // Use the key defined in the State
          initialItemCount: notesList.length,
          itemBuilder: (context, index, animation) {
            // Safety check against race conditions
            if (index >= notesList.length) {
              return const SizedBox.shrink();
            }

            final note = notesList[index];
            return SizeTransition(
              sizeFactor: animation,
              child: Dismissible(
                key: Key(note.id),
                background: Container(
                  color: Colors.red,
                  alignment: Alignment.centerLeft,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: const Icon(Icons.delete, color: Colors.white),
                ),
                secondaryBackground: Container(
                  color: Colors.blue,
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: const Icon(Icons.archive, color: Colors.white),
                ),
                confirmDismiss: (direction) async {
                  final provider = context.read<NoteProvider>();
                  if (direction == DismissDirection.startToEnd) {
                    // Swipe left → right = DELETE
                    final confirm = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text("Delete Note"),
                        content: const Text(
                            "Are you sure you want to delete this note?"),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.of(ctx).pop(false),
                            child: const Text("Cancel"),
                          ),
                          TextButton(
                            onPressed: () => Navigator.of(ctx).pop(true),
                            child: const Text("Delete"),
                          ),
                        ],
                      ),
                    );
                    if (confirm == true) {
                      await provider.deleteNote(note.id);
                      return true;
                    }
                    return false;
                  } else {
                    // Archive
                    provider.archiveNote(note.id);

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: const Text("Note archived"),
                        action: SnackBarAction(
                          backgroundColor: const Color(0xFF4FC3F7),
                          label: "UNDO",
                          textColor: Colors.white,
                          onPressed: () {
                            provider.unarchiveNote(note.id); // restore
                          },
                        ),
                      ),
                    );
                    return false;
                  }
                },
                child: GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => NewScreen(note: note)),
                    );
                  },
                  child: NoteTile(note: note, onRemove: () {}),
                ),
              ),
            );
          },
        );
      }
    }

    return Scaffold(
      backgroundColor: Colors.white,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            centerTitle: false,
            shape: const OutlineInputBorder(
              borderSide: BorderSide(color: Colors.transparent),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(15),
                bottomRight: Radius.circular(15),
              ),
            ),
            expandedHeight: 120,
            elevation: 0,
            pinned: false,
            floating: true,
            titleSpacing: 1,
            title: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 20),
              child: Text(
                "Blueprint",
                style: TextStyle(
                    color: Color(0xFF4FC3F7),
                    fontWeight: FontWeight.w800,
                    fontSize: 24),
              ),
            ),
            backgroundColor: const Color(0xFFFFFFFF),
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(70),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                child: TextField(
                  controller: _searchController,
                  style: const TextStyle(color: Color(0xFF78909C)),
                  decoration: InputDecoration(
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear,
                                color: Color(0xFF546E7A)),
                            onPressed: _clearSearch,
                          )
                        : null,
                    hintText: 'Search notes...',
                    hintStyle: const TextStyle(color: Color(0xFF78909C)),
                    prefixIcon:
                        const Icon(Icons.search, color: Color(0xFF546E7A)),
                    fillColor: const Color(0xFFF5F5F5),
                    filled: true,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(vertical: 8.0),
                    focusColor: const Color(0xFFF5F5F5),
                  ),
                  cursorColor: const Color(0xFF4FC3F7),
                ),
              ),
            ),
          ),
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(16.0),
              child: Text(
                'Recent Notes:',
                style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF263238)),
              ),
            ),
          ),
          StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('users')
                  .doc(FirebaseAuth.instance.currentUser!.uid)
                  .collection('notes')
                  .orderBy('timestamp', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const SliverFillRemaining(
                    child: Center(child: CircularProgressIndicator()),
                  );
                }

                // Convert docs to Note objects
                final allNotes = snapshot.data!.docs
                    .map((doc) => Note.fromFirestore(
                        doc as DocumentSnapshot<Map<String, dynamic>>, null))
                    .toList();

                // Apply search filter locally
                final query = _searchController.text.toLowerCase();
                final filteredNotes = query.isEmpty
                    ? allNotes
                    : allNotes
                        .where((n) =>
                            n.title.toLowerCase().contains(query) ||
                            n.content.toLowerCase().contains(query))
                        .toList();

                if (filteredNotes.isEmpty) {
                  return const SliverFillRemaining(
                    child: Center(child: Text("No results found")),
                  );
                }

                return SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final note = filteredNotes[index];
                      return Dismissible(
                        key: Key(note.id),
                        background: Container(
                          color: Colors.red,
                          alignment: Alignment.centerLeft,
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: const Icon(Icons.delete, color: Colors.white),
                        ),
                        secondaryBackground: Container(
                          color: Colors.blue,
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: const Icon(Icons.archive, color: Colors.white),
                        ),
                        confirmDismiss: (direction) async {
                          if (direction == DismissDirection.startToEnd) {
                            final confirm = await showDialog<bool>(
                              context: context,
                              builder: (ctx) => AlertDialog(
                                title: const Text("Delete Note"),
                                content: const Text(
                                    "Are you sure you want to delete this note?"),
                                actions: [
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.of(ctx).pop(false),
                                    child: const Text("Cancel"),
                                  ),
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.of(ctx).pop(true),
                                    child: const Text("Delete"),
                                  ),
                                ],
                              ),
                            );
                            if (confirm == true) {
                              await context
                                  .read<NoteProvider>()
                                  .deleteNote(note.id);
                              return true;
                            }
                            return false;
                          } else {
                            await context
                                .read<NoteProvider>()
                                .archiveNote(note.id);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: const Text("Note archived"),
                                action: SnackBarAction(
                                  label: "UNDO",
                                  onPressed: () {
                                    context
                                        .read<NoteProvider>()
                                        .unarchiveNote(note.id);
                                  },
                                ),
                              ),
                            );
                            return false;
                          }
                        },
                        child: GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (context) => NewScreen(note: note)),
                            );
                          },
                          child: NoteTile(note: note, onRemove: () {}),
                        ),
                      );
                    },
                    childCount: filteredNotes.length,
                  ),
                );
              })
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF4FC3F7),
        shape: const CircleBorder(),
        onPressed: () {
          final newNote =
              context.read<NoteProvider>().createNewNotePlaceholder();
          Navigator.of(context).push(
            MaterialPageRoute(builder: (context) => NewScreen(note: newNote)),
          );
        },
        child: const Icon(Icons.add, color: Colors.white),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}
