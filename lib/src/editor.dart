import 'package:material_ui/material_ui.dart';

import 'notes.dart';
import 'theme.dart';

Route<void> noteEditorRoute(NotesController notes, Note note) =>
    MaterialPageRoute<void>(
      builder: (_) => NoteEditor(notes: notes, note: note),
    );

enum _NoteAction { widget, delete }

class NoteEditor extends StatefulWidget {
  const NoteEditor({super.key, required this.notes, required this.note});

  final NotesController notes;
  final Note note;

  @override
  State<NoteEditor> createState() => _NoteEditorState();
}

class _NoteEditorState extends State<NoteEditor> {
  late final _title = TextEditingController(text: widget.note.title);
  late final _body = TextEditingController(text: widget.note.body);
  final _bodyFocus = FocusNode();

  NotesController get _notes => widget.notes;
  Note? get _saved => _notes.find(widget.note.id);

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    _bodyFocus.dispose();
    super.dispose();
  }

  void _save() =>
      _notes.save((_saved ?? widget.note).withText(_title.text, _body.text));

  void _handleAction(_NoteAction action) {
    final note = _saved;
    if (note == null) return;
    final messenger = ScaffoldMessenger.of(context);
    switch (action) {
      case _NoteAction.widget:
        final wasShown = note.id == _notes.widgetId;
        _notes.selectWidget(wasShown ? null : note.id);
        messenger
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(
                wasShown ? 'Đã bỏ khỏi widget' : 'Đã chọn ghi chú cho widget',
              ),
            ),
          );
      case _NoteAction.delete:
        final wasShown = _notes.remove(note);
        final notes = _notes;
        Navigator.pop(context);
        messenger
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: const Text('Đã xóa ghi chú'),
              action: SnackBarAction(
                label: 'Hoàn tác',
                onPressed: () => notes.restore(note, wasShown: wasShown),
              ),
            ),
          );
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _notes,
    builder: (context, _) {
      final note = _saved;
      return Scaffold(
        appBar: AppBar(
          leading: BackButton(onPressed: () => Navigator.pop(context)),
          title: Text(
            note == null ? 'Ghi chú mới' : 'Ghi chú',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
          actions: [
            IconButton(
              tooltip: note?.pinned == true ? 'Bỏ ghim' : 'Ghim ghi chú',
              onPressed: note == null
                  ? null
                  : () {
                      final current = _saved;
                      if (current != null) _notes.save(current.togglePin());
                    },
              icon: Icon(
                note?.pinned == true
                    ? Icons.push_pin_rounded
                    : Icons.push_pin_outlined,
              ),
            ),
            PopupMenuButton<_NoteAction>(
              tooltip: 'Tùy chọn ghi chú',
              enabled: note != null,
              onSelected: _handleAction,
              itemBuilder: (_) => [
                PopupMenuItem(
                  value: _NoteAction.widget,
                  child: Text(
                    note?.id == _notes.widgetId
                        ? 'Bỏ khỏi widget'
                        : 'Hiện trên widget',
                  ),
                ),
                const PopupMenuItem(
                  value: _NoteAction.delete,
                  child: Text('Xóa ghi chú'),
                ),
              ],
            ),
            const SizedBox(width: 5),
          ],
        ),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 17),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: softYellow,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 9,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            _notes.saveError
                                ? Icons.error_outline_rounded
                                : Icons.phone_android_rounded,
                            size: 17,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _notes.saveError
                                  ? 'Có thay đổi chưa lưu'
                                  : 'Tự động lưu trên thiết bị',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          if (_notes.saveError)
                            TextButton(
                              onPressed: _notes.flush,
                              child: const Text('Thử lại'),
                            ),
                          if (note != null && note.id == _notes.widgetId)
                            const Icon(
                              Icons.widgets_outlined,
                              size: 18,
                              semanticLabel: 'Hiện trên widget',
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 15),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.fromLTRB(17, 11, 17, 14),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(color: border),
                          color: const Color(0xFFFFFEFA),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            TextField(
                              controller: _title,
                              autofocus: !widget.note.hasText,
                              textCapitalization: TextCapitalization.sentences,
                              textInputAction: TextInputAction.next,
                              onSubmitted: (_) => _bodyFocus.requestFocus(),
                              onChanged: (_) => _save(),
                              maxLines: 1,
                              style: const TextStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.7,
                              ),
                              decoration: const InputDecoration(
                                hintText: 'Tiêu đề',
                                hintStyle: TextStyle(color: mutedInk),
                                border: InputBorder.none,
                              ),
                            ),
                            const Divider(height: 13),
                            Expanded(
                              child: TextField(
                                controller: _body,
                                focusNode: _bodyFocus,
                                onChanged: (_) => _save(),
                                textCapitalization:
                                    TextCapitalization.sentences,
                                keyboardType: TextInputType.multiline,
                                textAlignVertical: TextAlignVertical.top,
                                expands: true,
                                minLines: null,
                                maxLines: null,
                                style: const TextStyle(
                                  fontSize: 17,
                                  height: 1.55,
                                ),
                                decoration: const InputDecoration(
                                  hintText: 'Viết ghi chú…',
                                  hintStyle: TextStyle(color: mutedInk),
                                  border: InputBorder.none,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}
