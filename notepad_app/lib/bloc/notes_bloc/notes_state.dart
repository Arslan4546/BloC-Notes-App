import 'package:equatable/equatable.dart';
import 'package:notes/features/note.dart';

abstract class NotesState extends Equatable {
  const NotesState();

  @override
  List<Object?> get props => [];
}

class NotesInitial extends NotesState {
  const NotesInitial();
}

class NotesLoading extends NotesState {
  const NotesLoading();
}

class NotesLoaded extends NotesState {
  final List<Note> notes;
  final bool isGridView;

  const NotesLoaded(this.notes, {this.isGridView = true});

  @override
  List<Object?> get props => [notes, isGridView];

  NotesLoaded copyWith({List<Note>? notes, bool? isGridView}) {
    return NotesLoaded(
      notes ?? this.notes,
      isGridView: isGridView ?? this.isGridView,
    );
  }
}

class NotesError extends NotesState {
  final String message;

  const NotesError(this.message);

  @override
  List<Object?> get props => [message];
}

class NoteAdded extends NotesState {
  final Note note;

  const NoteAdded(this.note);

  @override
  List<Object?> get props => [note];
}

class NoteUpdated extends NotesState {
  final Note note;

  const NoteUpdated(this.note);

  @override
  List<Object?> get props => [note];
}

class NoteDeleted extends NotesState {
  const NoteDeleted();
}

class NoteColorChanged extends NotesState {
  final Note note;

  const NoteColorChanged(this.note);

  @override
  List<Object?> get props => [note];
}
