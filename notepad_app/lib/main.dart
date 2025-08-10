import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:notes/bloc/notes_bloc/notes_bloc.dart';
import 'package:notes/bloc/notes_bloc/notes_event.dart';
import 'package:notes/bloc/theme_bloc/theme_bloc.dart';
import 'package:notes/bloc/theme_bloc/theme_event.dart';
import 'package:notes/bloc/theme_bloc/theme_state.dart';
import 'package:notes/navigation/routes.dart';
import 'package:notes/repositories/notes_repository.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => ThemeBloc()..add(const InitializeTheme()),
        ),
        BlocProvider(
          create: (context) =>
              NotesBloc(notesRepository: NotesRepository())
                ..add(const LoadNotes()),
        ),
      ],
      child: BlocBuilder<ThemeBloc, ThemeState>(
        builder: (context, themeState) {
          return MaterialApp.router(
            routerConfig: router,
            title: 'Notes App',
            themeMode: themeState.themeMode,
            theme: context.read<ThemeBloc>().lightTheme,
            darkTheme: context.read<ThemeBloc>().darkTheme,
            debugShowCheckedModeBanner: false,
          );
        },
      ),
    );
  }
}
