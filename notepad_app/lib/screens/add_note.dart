import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:notes/bloc/notes_bloc/notes_bloc.dart';
import 'package:notes/bloc/notes_bloc/notes_event.dart';
import 'package:notes/features/note.dart';

class AddNoteScreen extends StatefulWidget {
  final Note? existingNote;

  const AddNoteScreen({super.key, this.existingNote});

  @override
  State<AddNoteScreen> createState() => _AddNoteScreenState();
}

class _AddNoteScreenState extends State<AddNoteScreen> {
  late TextEditingController _titleController;
  late TextEditingController _subtitleController;
  Color _selectedColor = Colors.white;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.existingNote?.title);
    _subtitleController = TextEditingController(
      text: widget.existingNote?.subtitle,
    );
    _selectedColor = widget.existingNote?.color ?? Colors.white;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _subtitleController.dispose();
    super.dispose();
  }

  void _saveNote() {
    final title = _titleController.text.trim();
    final subtitle = _subtitleController.text.trim();

    if (title.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Title cannot be empty')));
      return;
    }

    // Generate a unique ID based on timestamp if it's a new note
    final uniqueId =
        widget.existingNote?.id ?? DateTime.now().millisecondsSinceEpoch;

    final note = Note(
      id: uniqueId,
      title: title,
      subtitle: subtitle,
      dateTime: widget.existingNote?.dateTime ?? DateTime.now(),
      color: _selectedColor,
    );

    if (widget.existingNote == null) {
      context.read<NotesBloc>().add(AddNote(note));
    } else {
      context.read<NotesBloc>().add(UpdateNote(note));
    }

    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        toolbarHeight: 80,
        title: Padding(
          padding: const EdgeInsets.only(top: 25.0),
          child: Text(widget.existingNote == null ? 'Add Note' : 'Edit Note'),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(top: 25.0),
            child: IconButton(
              onPressed: _saveNote,
              icon: const Icon(Icons.save),
            ),
          ),
        ],
        leading: Padding(
          padding: const EdgeInsets.only(top: 25.0),
          child: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () {
              context.pop();
            },
          ),
        ),
      ),
      body: Container(
        color: _selectedColor,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              TextField(
                controller: _titleController,
                decoration: const InputDecoration(
                  hintText: 'Title',
                  border: InputBorder.none,
                ),
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Expanded(
                child: TextField(
                  controller: _subtitleController,
                  decoration: const InputDecoration(
                    hintText: 'Note',
                    border: InputBorder.none,
                  ),
                  style: Theme.of(context).textTheme.bodyLarge,
                  maxLines: null,
                  expands: true,
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomAppBar(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: LayoutBuilder(
            builder: (context, constraints) {
              // Use a more responsive layout based on available width
              return Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [_buildColorPicker()],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildColorPicker() {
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

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          const Text('Color:'),
          const SizedBox(width: 8),
          ...colors.map((color) => _buildColorOption(color)).toList(),
        ],
      ),
    );
  }

  Widget _buildColorOption(Color color) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedColor = color;
        });
      },
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        width: 24,
        height: 24,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(
            color: _selectedColor == color
                ? Theme.of(context).colorScheme.primary
                : Colors.grey,
            width: _selectedColor == color ? 2 : 1,
          ),
        ),
        child: _selectedColor == color
            ? Icon(
                Icons.check,
                size: 16,
                color: Theme.of(context).colorScheme.primary,
              )
            : null,
      ),
    );
  }
}
