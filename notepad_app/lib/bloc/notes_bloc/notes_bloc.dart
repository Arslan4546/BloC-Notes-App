import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:notes/bloc/notes_bloc/notes_event.dart';
import 'package:notes/bloc/notes_bloc/notes_state.dart';
import 'package:notes/repositories/notes_repository.dart';

class NotesBloc extends Bloc<NotesEvent, NotesState> {
  final NotesRepository _notesRepository;
  bool _isGridView = true;

  NotesBloc({required NotesRepository notesRepository})
    : _notesRepository = notesRepository,
      super(const NotesInitial()) {
    on<LoadNotes>(_onLoadNotes);
    on<AddNote>(_onAddNote);
    on<UpdateNote>(_onUpdateNote);
    on<DeleteNote>(_onDeleteNote);
    on<SearchNotes>(_onSearchNotes);
    on<ChangeNoteColor>(_onChangeNoteColor);
    on<ToggleViewMode>(_onToggleViewMode);
  }

  Future<void> _onLoadNotes(LoadNotes event, Emitter<NotesState> emit) async {
    try {
      emit(const NotesLoading());
      final notes = await _notesRepository.getNotes();
      emit(NotesLoaded(notes, isGridView: _isGridView));
    } catch (e) {
      emit(NotesError(e.toString()));
    }
  }

  Future<void> _onAddNote(AddNote event, Emitter<NotesState> emit) async {
    try {
      final note = await _notesRepository.insertNote(event.note);
      emit(NoteAdded(note));
      add(const LoadNotes());
    } catch (e) {
      emit(NotesError(e.toString()));
    }
  }

  Future<void> _onUpdateNote(UpdateNote event, Emitter<NotesState> emit) async {
    try {
      final success = await _notesRepository.updateNote(event.note);
      if (success) {
        emit(NoteUpdated(event.note));
        add(const LoadNotes());
      } else {
        emit(const NotesError('Failed to update note'));
      }
    } catch (e) {
      emit(NotesError(e.toString()));
    }
  }

  Future<void> _onDeleteNote(DeleteNote event, Emitter<NotesState> emit) async {
    try {
      final success = await _notesRepository.deleteNote(event.id);
      if (success) {
        emit(const NoteDeleted());
        add(const LoadNotes());
      } else {
        emit(const NotesError('Failed to delete note'));
      }
    } catch (e) {
      emit(NotesError(e.toString()));
    }
  }

  Future<void> _onSearchNotes(
    SearchNotes event,
    Emitter<NotesState> emit,
  ) async {
    try {
      emit(const NotesLoading());
      final notes = await _notesRepository.searchNotes(event.query);
      emit(NotesLoaded(notes, isGridView: _isGridView));
    } catch (e) {
      emit(NotesError(e.toString()));
    }
  }

  Future<void> _onChangeNoteColor(
    ChangeNoteColor event,
    Emitter<NotesState> emit,
  ) async {
    try {
      final updatedNote = event.note.copyWith(color: event.color);
      final success = await _notesRepository.updateNote(updatedNote);
      if (success) {
        emit(NoteColorChanged(updatedNote));
        add(const LoadNotes());
      } else {
        emit(const NotesError('Failed to update note color'));
      }
    } catch (e) {
      emit(NotesError(e.toString()));
    }
  }

  void _onToggleViewMode(ToggleViewMode event, Emitter<NotesState> emit) {
    if (state is NotesLoaded) {
      _isGridView = !_isGridView;
      emit((state as NotesLoaded).copyWith(isGridView: _isGridView));
    }
  }
}
