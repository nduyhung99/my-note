import 'dart:async';
import 'dart:convert';

import "package:characters/characters.dart";
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';

class Note {
  const Note({
    required this.id,
    required this.title,
    required this.body,
    required this.updatedAt,
    required this.pinned,
  });

  factory Note.fromMap(Map<String, Object?> map) => Note(
    id: map['id'] as String,
    title: map['title'] as String,
    body: map['body'] as String,
    updatedAt: DateTime.fromMillisecondsSinceEpoch(map['updated_at'] as int),
    pinned: map['pinned'] == 1,
  );

  factory Note.draft() => Note(
    id: const Uuid().v4(),
    title: '',
    body: '',
    updatedAt: DateTime.now(),
    pinned: false,
  );

  final String id;
  final String title;
  final String body;
  final DateTime updatedAt;
  final bool pinned;

  bool get hasText => title.trim().isNotEmpty || body.trim().isNotEmpty;
  String get heading => title.trim().isEmpty ? 'Không tiêu đề' : title.trim();

  Note withText(String title, String body) => Note(
    id: id,
    title: title,
    body: body,
    updatedAt: DateTime.now(),
    pinned: pinned,
  );

  Note togglePin() => Note(
    id: id,
    title: title,
    body: body,
    updatedAt: updatedAt,
    pinned: !pinned,
  );

  Map<String, Object?> toMap() => {
    'id': id,
    'title': title,
    'body': body,
    'updated_at': updatedAt.millisecondsSinceEpoch,
    'pinned': pinned ? 1 : 0,
  };
}

typedef NotesData = ({List<Note> notes, String? widgetId});

abstract class NotesStore {
  static Future<NotesStore> open() async {
    if (kIsWeb) return _BrowserNotesStore(SharedPreferencesAsync());
    final db = await openDatabase(
      '${await getDatabasesPath()}/my_note.db',
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE notes (
            id TEXT PRIMARY KEY, title TEXT NOT NULL, body TEXT NOT NULL,
            updated_at INTEGER NOT NULL, pinned INTEGER NOT NULL
          )
        ''');
        await db.execute(
          'CREATE TABLE settings (id INTEGER PRIMARY KEY, widget_id TEXT)',
        );
      },
    );
    return _SqliteNotesStore(db);
  }

  Future<NotesData> read();

  Future<void> write({
    Note? note,
    String? removedId,
    required String? widgetId,
  });
}

class _SqliteNotesStore implements NotesStore {
  _SqliteNotesStore(this.db);

  final Database db;

  @override
  Future<NotesData> read() async {
    final notes = await db.query('notes');
    final settings = await db.query('settings');
    return (
      notes: notes.map(Note.fromMap).toList(),
      widgetId: settings.firstOrNull?['widget_id'] as String?,
    );
  }

  @override
  Future<void> write({
    Note? note,
    String? removedId,
    required String? widgetId,
  }) => db.transaction((tx) async {
    if (note != null) {
      await tx.insert(
        'notes',
        note.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    if (removedId != null) {
      await tx.delete('notes', where: 'id = ?', whereArgs: [removedId]);
    }
    await tx.insert('settings', {
      'id': 1,
      'widget_id': widgetId,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  });
}

class _BrowserNotesStore implements NotesStore {
  _BrowserNotesStore(this.preferences);

  static const _key = 'my_note_data';
  final SharedPreferencesAsync preferences;

  @override
  Future<NotesData> read() async {
    final raw = await preferences.getString(_key);
    if (raw == null) return (notes: <Note>[], widgetId: null);
    final data = jsonDecode(raw) as Map<String, dynamic>;
    return (
      notes: (data['notes'] as List)
          .cast<Map<String, Object?>>()
          .map(Note.fromMap)
          .toList(),
      widgetId: data['widgetId'] as String?,
    );
  }

  @override
  Future<void> write({
    Note? note,
    String? removedId,
    required String? widgetId,
  }) async {
    final data = await read();
    final notes = {for (final item in data.notes) item.id: item};
    if (note != null) notes[note.id] = note;
    notes.remove(removedId);
    await preferences.setString(
      _key,
      jsonEncode({
        'notes': notes.values.map((item) => item.toMap()).toList(),
        'widgetId': widgetId,
      }),
    );
  }
}

class HomeWidgetBridge {
  static const _channel = MethodChannel('my_note/home_widget');

  static bool get available =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  static Future<String?> listen(ValueChanged<String> openNote) async {
    if (!available) return null;
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'openNote') openNote(call.arguments as String);
    });
    return _channel.invokeMethod<String>('initialNote');
  }

  static Future<void> update(Note? note) async {
    if (!available) return;
    await _channel.invokeMethod<void>('update', {
      'id': note?.id,
      'title': note?.heading.characters.take(120).toString(),
      'body': note?.body.trim().characters.take(240).toString(),
    });
  }
}

class NotesController extends ChangeNotifier {
  NotesController(this.store, NotesData data)
    : _notes = {for (final note in data.notes) note.id: note},
      widgetId = data.widgetId;

  final NotesStore store;
  final Map<String, Note> _notes;
  final List<Future<void> Function()> _writes = [];
  Future<void>? _flush;
  Future<void> _widgetUpdates = Future.value();
  bool _publishedWidget = false;
  Note? _publishedNote;
  bool saveError = false;
  bool widgetError = false;
  String? widgetId;

  List<Note> get notes => _notes.values.toList()
    ..sort((a, b) {
      if (a.pinned != b.pinned) return a.pinned ? -1 : 1;
      return b.updatedAt.compareTo(a.updatedAt);
    });

  Note? find(String? id) => _notes[id];
  Note? get widgetNote => find(widgetId);

  void save(Note note) {
    if (!note.hasText && !_notes.containsKey(note.id)) return;
    _notes[note.id] = note;
    _queueWrite(note: note);
  }

  void selectWidget(String? id) {
    widgetId = id;
    _queueWrite();
  }

  bool remove(Note note) {
    final wasShown = widgetId == note.id;
    if (wasShown) widgetId = null;
    _notes.remove(note.id);
    _queueWrite(removedId: note.id);
    return wasShown;
  }

  void restore(Note note, {required bool wasShown}) {
    if (wasShown) widgetId ??= note.id;
    _notes[note.id] = note;
    _queueWrite(note: note);
  }

  void _queueWrite({Note? note, String? removedId}) {
    final selection = widgetId;
    _writes.add(
      () => store.write(note: note, removedId: removedId, widgetId: selection),
    );
    notifyListeners();
    unawaited(flush());
  }

  Future<void> flush() =>
      _flush ??= _writePending().whenComplete(() => _flush = null);

  Future<void> _writePending() async {
    try {
      while (_writes.isNotEmpty) {
        await _writes.first();
        _writes.removeAt(0);
      }
    } catch (error, stack) {
      debugPrint('Unable to save note: $error\n$stack');
      saveError = true;
      notifyListeners();
      return;
    }
    if (saveError) {
      saveError = false;
      notifyListeners();
    }
    unawaited(refreshWidget());
  }

  Future<void> refreshWidget() {
    final note = widgetNote;
    _widgetUpdates = _widgetUpdates.then((_) async {
      if (_publishedWidget &&
          !widgetError &&
          note?.id == _publishedNote?.id &&
          note?.title == _publishedNote?.title &&
          note?.body == _publishedNote?.body) {
        return;
      }
      try {
        await HomeWidgetBridge.update(note);
        _publishedWidget = true;
        _publishedNote = note;
        if (widgetError) {
          widgetError = false;
          notifyListeners();
        }
      } catch (error, stack) {
        debugPrint('Unable to update home widget: $error\n$stack');
        widgetError = true;
        notifyListeners();
      }
    });
    return _widgetUpdates;
  }
}
