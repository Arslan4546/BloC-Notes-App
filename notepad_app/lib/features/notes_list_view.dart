import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:notes/features/note.dart';
import 'package:notes/features/note_list_tile.dart';

class NotesListView extends StatelessWidget {
  const NotesListView({
    super.key,
    required this.notes,
    required this.isGridView,
    required this.onNoteTap,
    required this.onNoteLongPress,
  });

  final List<Note> notes;
  final bool isGridView;
  final Function(Note) onNoteTap;
  final Function(Note) onNoteLongPress;

  @override
  Widget build(BuildContext context) {
    if (notes.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.note_alt_outlined,
              size: 64,
              color: Theme.of(context).colorScheme.primary.withOpacity(0.5),
            ),
            const SizedBox(height: 16),
            Text(
              'No notes yet',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Tap + to create a note',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
              ),
            ),
          ],
        ),
      );
    }

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      child: isGridView
          ? MasonryGridView.count(
              key: const ValueKey('grid_view'),
              crossAxisCount: 2,
              mainAxisSpacing: 4,
              crossAxisSpacing: 4,
              padding: const EdgeInsets.all(4),
              itemCount: notes.length,
              itemBuilder: (context, index) {
                final note = notes[index];
                return Hero(
                  tag: 'note_${note.id}',
                  child: Card(
                    color: note.color,
                    elevation: 2,
                    child: InkWell(
                      onTap: () => onNoteTap(note),
                      onLongPress: () => onNoteLongPress(note),
                      borderRadius: BorderRadius.circular(16),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              note.title,
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.onSurfaceVariant,
                                  ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            if (note.subtitle.isNotEmpty) ...[
                              const SizedBox(height: 8),
                              Text(
                                note.subtitle,
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurfaceVariant
                                          .withOpacity(0.7),
                                    ),
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            )
          : ListView.builder(
              key: const ValueKey('list_view'),
              padding: const EdgeInsets.all(4),
              itemCount: notes.length,
              itemBuilder: (context, index) {
                final note = notes[index];
                return Hero(
                  tag: 'note_${note.id}',
                  child: NoteListTile(
                    note: note,
                    onTap: () => onNoteTap(note),
                    onLongPress: () => onNoteLongPress(note),
                  ),
                );
              },
            ),
    );
  }
}
