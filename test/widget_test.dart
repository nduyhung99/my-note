import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_note/main.dart';
import 'package:my_note/src/notes.dart';

class MemoryNotes implements NotesStore {
  final Map<String, Note> notes = {};
  String? widgetId;

  @override
  Future<NotesData> read() async =>
      (notes: notes.values.toList(), widgetId: widgetId);

  @override
  Future<void> write({
    Note? note,
    String? removedId,
    required String? widgetId,
  }) async {
    if (note != null) notes[note.id] = note;
    notes.remove(removedId);
    this.widgetId = widgetId;
  }
}

void main() {
  testWidgets('Tạo, ghim, chọn widget, xóa và hoàn tác ghi chú', (
    tester,
  ) async {
    final store = MemoryNotes();
    await tester.pumpWidget(MyNoteApp(store: store));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Ghi chú mới'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Kế hoạch cuối tuần');
    await tester.enterText(find.byType(TextField).last, 'Mang theo sổ tay');
    await tester.tap(find.byTooltip('Ghim ghi chú'));
    await tester.pumpAndSettle();

    final saved = store.notes.values.single;
    expect(saved.body, 'Mang theo sổ tay');
    expect(saved.pinned, isTrue);

    await tester.tap(find.byTooltip('Tùy chọn ghi chú'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hiện trên widget'));
    await tester.pumpAndSettle();
    expect(store.widgetId, saved.id);

    await tester.tap(find.byTooltip('Tùy chọn ghi chú'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Xóa ghi chú'));
    await tester.pumpAndSettle();
    expect(store.notes, isEmpty);
    expect(store.widgetId, isNull);

    await tester.tap(find.text('Hoàn tác'));
    await tester.pumpAndSettle();
    expect(store.notes.keys, [saved.id]);
    expect(store.widgetId, saved.id);

    await tester.tap(find.byTooltip('Tìm ghi chú'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'sổ tay');
    await tester.pumpAndSettle();
    expect(find.text('Kế hoạch cuối tuần'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'khác');
    await tester.pumpAndSettle();
    expect(find.text('Không tìm thấy ghi chú'), findsOneWidget);
  });

  testWidgets('Thoát trình soạn thảo trống mà không tạo ghi chú', (
    tester,
  ) async {
    final store = MemoryNotes();
    await tester.pumpWidget(MyNoteApp(store: store));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ghi chú mới'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(store.notes, isEmpty);
    expect(find.text('Chưa có ghi chú nào'), findsOneWidget);
  });
}
