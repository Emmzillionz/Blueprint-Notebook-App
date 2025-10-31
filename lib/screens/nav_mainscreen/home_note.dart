import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'package:gemini_provider/screens/nav_mainscreen/new_screen.dart';

import 'package:provider/provider.dart';

import '../../components/note_tile.dart';
import '../../models/note_model.dart';
import '../../provider/note_provider.dart';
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
              child: ListTile(
                title: Text(note.title),
                subtitle: Text(note.content),
                trailing: IconButton(
                  icon: const Icon(Icons.delete),
                  onPressed: () {},
                ),
              )
            );
          },
        );
      }
    }

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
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
            backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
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
                    fillColor: Theme.of(context).hoverColor,
                    filled: true,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(vertical: 8.0),
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text('Recent Notes:',
                  style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),),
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

              final allNotes = snapshot.data!.docs
                  .map((doc) => Note.fromFirestore(doc as DocumentSnapshot<Map<String, dynamic>>, null))
                  .toList();

              final query = _searchController.text.toLowerCase();
              final notes = allNotes
                  .where((note) => !note.isArchived) // ✅ filter out archived
                  .where((note) =>
              note.title.toLowerCase().contains(query) ||
                  note.content.toLowerCase().contains(query))
                  .toList();
              if (notes.isEmpty) {
                return const SliverFillRemaining(
                  child: Center(child: Text("No results found")),
                );
              }
              return SliverList(
                delegate: SliverChildBuilderDelegate(
                      (context, index) {
                    final note = notes[index];
                    return NoteTile(note: note,);
                  },childCount: notes.length,
                ),
              );
            },
          ),
          const SliverToBoxAdapter(
            child: SizedBox(height: 120),
          )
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
