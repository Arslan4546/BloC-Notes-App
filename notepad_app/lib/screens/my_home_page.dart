import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:notes/bloc/notes_bloc/notes_bloc.dart';
import 'package:notes/bloc/notes_bloc/notes_event.dart';
import 'package:notes/bloc/notes_bloc/notes_state.dart';
import 'package:notes/bloc/theme_bloc/theme_bloc.dart';
import 'package:notes/bloc/theme_bloc/theme_event.dart';
import 'package:notes/bloc/theme_bloc/theme_state.dart';
import 'package:notes/features/note.dart';
import 'package:notes/features/notes_list_view.dart';

class MyHomePage extends StatelessWidget {
  const MyHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        toolbarHeight: 80,
        title: Padding(
          padding: const EdgeInsets.only(top: 25.0),
          child: const Text('Notes'),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(top: 25.0),
            child: IconButton(
              onPressed: () async {
                final String? result = await showSearch(
                  context: context,
                  delegate: NoteSearchDelegate(),
                );
                if (result != null) {
                  context.read<NotesBloc>().add(SearchNotes(result));
                }
              },
              icon: const Icon(Icons.search),
            ),
          ),
          BlocBuilder<NotesBloc, NotesState>(
            builder: (context, state) {
              if (state is NotesLoaded) {
                return Padding(
                  padding: const EdgeInsets.only(top: 25.0),
                  child: IconButton(
                    onPressed: () {
                      context.read<NotesBloc>().add(const ToggleViewMode());
                    },
                    icon: Icon(
                      state.isGridView ? Icons.view_list : Icons.grid_view,
                    ),
                  ),
                );
              }
              return const SizedBox.shrink();
            },
          ),
          Padding(
            padding: const EdgeInsets.only(top: 25.0),
            child: IconButton(
              onPressed: () {
                context.read<ThemeBloc>().add(const ToggleTheme());
              },
              icon: BlocBuilder<ThemeBloc, ThemeState>(
                builder: (context, state) {
                  return Icon(
                    state.isDarkMode ? Icons.light_mode : Icons.dark_mode,
                  );
                },
              ),
            ),
          ),
        ],
      ),
      body: BlocBuilder<NotesBloc, NotesState>(
        builder: (context, state) {
          if (state is NotesLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is NotesError) {
            return Center(child: Text(state.message));
          }
          if (state is NotesLoaded) {
            return Padding(
              padding: const EdgeInsets.all(8.0),
              child: NotesListView(
                notes: state.notes,
                isGridView: state.isGridView,
                onNoteTap: (note) => context.push('/add', extra: note),
                onNoteLongPress: (note) => _showNoteOptions(context, note),
              ),
            );
          }
          return const SizedBox();
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/add'),
        icon: const Icon(Icons.add),
        label: const Text('Add Note'),
      ),
    );
  }

  void _showNoteOptions(BuildContext context, Note note) {
    final colors = [
      Colors.white,
      Colors.red.shade100,
      Colors.orange.shade100,
      Colors.yellow.shade100,
      Colors.green.shade100,
      Colors.blue.shade100,
      Colors.purple.shade100,
      Colors.pink.shade100,
    ];

    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Note Options', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            Text('Color', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            SizedBox(
              height: 50,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: colors.length,
                itemBuilder: (context, index) {
                  final color = colors[index];
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: InkWell(
                      onTap: () {
                        context.read<NotesBloc>().add(
                          ChangeNoteColor(note, color),
                        );
                        Navigator.pop(context);
                      },
                      child: CircleAvatar(
                        radius: 25,
                        backgroundColor: color,
                        child: note.color == color
                            ? Icon(
                                Icons.check,
                                color: Theme.of(context).colorScheme.primary,
                              )
                            : null,
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.delete_outline),
              title: const Text('Delete Note'),
              onTap: () {
                Navigator.pop(context);
                _showDeleteConfirmation(context, note);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context, Note note) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Note'),
        content: const Text('Are you sure you want to delete this note?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              context.read<NotesBloc>().add(DeleteNote(note.id));
              Navigator.pop(context);
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}

class NoteSearchDelegate extends SearchDelegate<String> {
  @override
  List<Widget> buildActions(BuildContext context) {
    return [
      IconButton(icon: const Icon(Icons.clear), onPressed: () => query = ''),
    ];
  }

  @override
  Widget buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () => close(context, ''),
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    if (query.isEmpty) {
      return const Center(child: Text('Enter a search term'));
    }
    return Center(
      child: ElevatedButton(
        onPressed: () => close(context, query),
        child: Text('Search for "$query"'),
      ),
    );
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    return const Center(child: Text('Start typing to search'));
  }
}
