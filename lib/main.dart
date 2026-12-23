import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'src/editor.dart';
import 'src/home.dart';
import 'src/notes.dart';
import 'src/theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyNoteApp());
}

class MyNoteApp extends StatefulWidget {
  const MyNoteApp({super.key, this.store});

  final NotesStore? store;

  @override
  State<MyNoteApp> createState() => _MyNoteAppState();
}

class _MyNoteAppState extends State<MyNoteApp> {
  final _navigator = GlobalKey<NavigatorState>();
  NotesController? _notes;
  bool _loadFailed = false;
  String? _openOnLaunch;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    try {
      final store = widget.store ?? await NotesStore.open();
      final data = await store.read();
      if (!mounted) return;
      final notes = NotesController(store, data);
      setState(() => _notes = notes);
      try {
        final initial = await HomeWidgetBridge.listen(_openFromWidget);
        _openOnLaunch ??= initial;
        if (_openOnLaunch case final id?) {
          _openOnLaunch = null;
          _openFromWidget(id);
        }
      } catch (error) {
        debugPrint('Unable to read widget link: $error');
      }
      unawaited(notes.refreshWidget());
    } catch (error, stack) {
      debugPrint('Unable to load notes: $error\n$stack');
      if (mounted) setState(() => _loadFailed = true);
    }
  }

  void _openFromWidget(String id) {
    if (!mounted) return;
    if (_notes == null) {
      _openOnLaunch = id;
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final navigator = _navigator.currentState;
      final notes = _notes;
      if (navigator == null || notes == null) return;
      navigator.popUntil((route) => route.isFirst);
      final note = notes.find(id);
      if (note != null) {
        navigator.push(noteEditorRoute(notes, note));
      }
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'My Note',
    debugShowCheckedModeBanner: false,
    theme: noteTheme(),
    locale: const Locale('vi'),
    supportedLocales: const [Locale('vi')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    navigatorKey: _navigator,
    home: switch (_notes) {
      final notes? => NotesHome(notes: notes),
      _ when _loadFailed => Scaffold(
        body: Center(
          child: FilledButton(
            onPressed: () {
              setState(() => _loadFailed = false);
              unawaited(_load());
            },
            child: const Text('Thử tải lại ghi chú'),
          ),
        ),
      ),
      _ => const Scaffold(body: Center(child: CircularProgressIndicator())),
    },
  );
}
