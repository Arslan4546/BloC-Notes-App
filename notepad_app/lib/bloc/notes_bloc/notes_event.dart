import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:notes/features/note.dart';

abstract class NotesEvent extends Equatable {
  const NotesEvent();

  @override
  List<Object?> get props => [];
}

class LoadNotes extends NotesEvent {
  const LoadNotes();
}

class AddNote extends NotesEvent {
  final Note note;
  const AddNote(this.note);

  @override
  List<Object?> get props => [note];
}

class UpdateNote extends NotesEvent {
  final Note note;
  const UpdateNote(this.note);

  @override
  List<Object?> get props => [note];
}

class DeleteNote extends NotesEvent {
  final int id;
  const DeleteNote(this.id);

  @override
  List<Object?> get props => [id];
}

class SearchNotes extends NotesEvent {
  final String query;
  const SearchNotes(this.query);

  @override
  List<Object?> get props => [query];
}

class ChangeNoteColor extends NotesEvent {
  final Note note;
  final Color color;
  const ChangeNoteColor(this.note, this.color);

  @override
  List<Object?> get props => [note, color];
}

class ToggleViewMode extends NotesEvent {
  const ToggleViewMode();
}
