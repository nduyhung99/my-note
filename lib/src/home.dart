import 'package:material_ui/material_ui.dart';

import 'editor.dart';
import 'notes.dart';
import 'theme.dart';

class NotesHome extends StatefulWidget {
  const NotesHome({super.key, required this.notes});

  final NotesController notes;

  @override
  State<NotesHome> createState() => _NotesHomeState();
}

class _NotesHomeState extends State<NotesHome> {
  final _search = TextEditingController();
  bool _searching = false;
  bool _pinnedOnly = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _open([Note? note]) {
    Navigator.of(context)
        .push(noteEditorRoute(widget.notes, note ?? Note.draft()));
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.notes,
    builder: (context, _) {
      final query = _search.text.trim().toLowerCase();
      final all = widget.notes.notes;
      final shown = all.where((note) {
        return (!_pinnedOnly || note.pinned) &&
            (note.title.toLowerCase().contains(query) ||
                note.body.toLowerCase().contains(query));
      }).toList();
      return Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: Scaffold(
            floatingActionButton: FloatingActionButton.extended(
              onPressed: _open,
              backgroundColor: sunshine,
              foregroundColor: ink,
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(21),
              ),
              icon: const Icon(Icons.add_rounded, size: 26),
              label: const Text(
                'Ghi chú mới',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
            body: SafeArea(
              bottom: false,
              child: CustomScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                    sliver: SliverToBoxAdapter(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Image.asset(
                                'assets/brand/icon.png',
                                width: 43,
                                height: 43,
                                excludeFromSemantics: true,
                              ),
                              const SizedBox(width: 11),
                              const Expanded(
                                child: Text(
                                  'My Note',
                                  style: TextStyle(
                                    fontSize: 25,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -1,
                                  ),
                                ),
                              ),
                              IconButton.outlined(
                                style: IconButton.styleFrom(
                                  side: const BorderSide(color: border),
                                  minimumSize: const Size(48, 48),
                                ),
                                tooltip: _searching
                                    ? 'Đóng tìm kiếm'
                                    : 'Tìm ghi chú',
                                onPressed: () => setState(() {
                                  _searching = !_searching;
                                  if (!_searching) _search.clear();
                                }),
                                icon: Icon(
                                  _searching
                                      ? Icons.close_rounded
                                      : Icons.search_rounded,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                          if (_searching) ...[
                            TextField(
                              controller: _search,
                              autofocus: true,
                              textInputAction: TextInputAction.search,
                              onChanged: (_) => setState(() {}),
                              decoration: InputDecoration(
                                hintText: 'Tìm theo tiêu đề hoặc nội dung',
                                prefixIcon: const Icon(Icons.search_rounded),
                                suffixIcon: query.isEmpty
                                    ? null
                                    : IconButton(
                                        tooltip: 'Xóa từ khóa',
                                        onPressed: () =>
                                            setState(_search.clear),
                                        icon: const Icon(Icons.clear_rounded),
                                      ),
                                filled: true,
                                fillColor: Colors.white,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(17),
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                          ],
                          if (!_searching) _WidgetCard(notes: widget.notes),
                          if (widget.notes.saveError ||
                              widget.notes.widgetError)
                            NotesStatus(notes: widget.notes),
                          const SizedBox(height: 29),
                          Row(
                            children: [
                              const Expanded(
                                child: Text(
                                  'Ghi chú',
                                  style: TextStyle(
                                    fontSize: 25,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -0.9,
                                  ),
                                ),
                              ),
                              Text(
                                '${shown.length} ghi chú',
                                style: const TextStyle(
                                  color: mutedInk,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 9),
                          Wrap(
                            spacing: 8,
                            children: [
                              _filter(
                                'Tất cả',
                                Icons.notes_rounded,
                                !_pinnedOnly,
                                () => setState(() => _pinnedOnly = false),
                              ),
                              _filter(
                                'Đã ghim',
                                Icons.push_pin_outlined,
                                _pinnedOnly,
                                () => setState(() => _pinnedOnly = true),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                        ],
                      ),
                    ),
                  ),
                  if (shown.isEmpty)
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
                      sliver: SliverToBoxAdapter(
                        child: _EmptyNotes(
                          searching: query.isNotEmpty,
                          pinned: _pinnedOnly,
                        ),
                      ),
                    ),
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(
                      20,
                      0,
                      20,
                      92 + MediaQuery.paddingOf(context).bottom,
                    ),
                    sliver: SliverList.separated(
                      itemCount: shown.length,
                      itemBuilder: (context, index) => _NoteTile(
                        note: shown[index],
                        shownOnWidget: shown[index].id == widget.notes.widgetId,
                        onTap: () => _open(shown[index]),
                      ),
                      separatorBuilder: (_, _) => const SizedBox(height: 9),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );

  Widget _filter(
    String label,
    IconData icon,
    bool active,
    VoidCallback onTap,
  ) => ChoiceChip(
    label: Text(label),
    avatar: Icon(icon, size: 17, color: ink),
    showCheckmark: false,
    selected: active,
    onSelected: (_) => onTap(),
    selectedColor: softYellow,
    backgroundColor: Colors.transparent,
    side: BorderSide(color: active ? Colors.transparent : border),
    labelStyle: TextStyle(
      fontWeight: active ? FontWeight.w700 : FontWeight.w500,
      color: ink,
    ),
    shape: const StadiumBorder(),
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
  );
}

class _WidgetCard extends StatelessWidget {
  const _WidgetCard({required this.notes});

  final NotesController notes;

  @override
  Widget build(BuildContext context) {
    final selected = notes.widgetNote;
    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      color: sunshine,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
      child: Stack(
        alignment: Alignment.centerRight,
        fit: StackFit.passthrough,
        children: [
          const Positioned(top: 2, right: 2, child: SunriseIllustration()),
          Padding(
            padding: const EdgeInsets.fromLTRB(19, 19, 19, 18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.widgets_outlined, size: 16),
                    SizedBox(width: 7),
                    Text(
                      'Widget màn hình chính',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 220),
                  child: Text(
                    selected?.heading ?? 'Ghi chú ngay\ntrên màn hình',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 23,
                      height: 1.24,
                      letterSpacing: -0.9,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () => _chooseWidgetNote(context, notes),
                  style: FilledButton.styleFrom(
                    backgroundColor: ink,
                    foregroundColor: const Color(0xFFFFF9DA),
                    shape: const StadiumBorder(),
                    padding: const EdgeInsets.symmetric(horizontal: 15),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(selected == null ? 'Chọn ghi chú' : 'Đổi ghi chú'),
                      const SizedBox(width: 5),
                      const Icon(Icons.arrow_forward_rounded, size: 16),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

void _chooseWidgetNote(BuildContext context, NotesController notes) {
  showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    useSafeArea: true,
    constraints: const BoxConstraints(maxWidth: 640),
    builder: (context) => SafeArea(
      top: false,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.72,
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 0, 22, 15),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Ghi chú trên widget',
                style: Theme.of(context).textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              Text(
                HomeWidgetBridge.available
                    ? 'Nhấn giữ màn hình chính → Tiện ích → My Note để thêm widget. Nội dung ghi chú sẽ hiển thị trên màn hình chính.'
                    : 'Bạn có thể thử chọn ghi chú ở đây. Widget màn hình chính hiện có trên bản Android.',
                style: const TextStyle(color: mutedInk, height: 1.45),
              ),
              const SizedBox(height: 10),
              if (notes.notes.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Text('Hãy tạo một ghi chú trước.'),
                )
              else
                Flexible(
                  child: ListView(
                    shrinkWrap: true,
                    children: [
                      if (notes.widgetId != null)
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.hide_source_rounded),
                          title: const Text('Bỏ ghi chú khỏi widget'),
                          onTap: () {
                            notes.selectWidget(null);
                            Navigator.pop(context);
                          },
                        ),
                      for (final note in notes.notes)
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.sticky_note_2_outlined),
                          title: Text(
                            note.heading,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          selected: notes.widgetId == note.id,
                          trailing: notes.widgetId == note.id
                              ? const Icon(Icons.check_rounded)
                              : null,
                          onTap: () {
                            notes.selectWidget(note.id);
                            Navigator.pop(context);
                          },
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _EmptyNotes extends StatelessWidget {
  const _EmptyNotes({required this.searching, required this.pinned});

  final bool searching;
  final bool pinned;

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      border: Border.all(color: border),
      color: const Color(0xFFFFFEFA),
      borderRadius: BorderRadius.circular(23),
    ),
    padding: const EdgeInsets.fromLTRB(23, 25, 23, 27),
    child: Column(
      children: [
        Container(
          decoration: BoxDecoration(
            color: softYellow,
            borderRadius: BorderRadius.circular(17),
          ),
          width: 52,
          height: 52,
          child: Icon(
            searching
                ? Icons.search_rounded
                : pinned
                ? Icons.push_pin_outlined
                : Icons.edit_note_rounded,
            size: 28,
          ),
        ),
        const SizedBox(height: 13),
        Text(
          searching
              ? 'Không tìm thấy ghi chú'
              : pinned
              ? 'Chưa có ghi chú đã ghim'
              : 'Chưa có ghi chú nào',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 5),
        Text(
          searching
              ? 'Thử một từ khóa khác.'
              : pinned
              ? 'Mở ghi chú và nhấn biểu tượng ghim.'
              : 'Nhấn “Ghi chú mới” để bắt đầu.',
          textAlign: TextAlign.center,
          style: const TextStyle(color: mutedInk, fontSize: 13, height: 1.4),
        ),
      ],
    ),
  );
}

class _NoteTile extends StatelessWidget {
  const _NoteTile({
    required this.note,
    required this.shownOnWidget,
    required this.onTap,
  });

  final Note note;
  final bool shownOnWidget;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final date = MaterialLocalizations.of(context)
        .formatShortDate(note.updatedAt);
    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: const Color(0xFFFFFEFA),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: softYellow,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.sticky_note_2_outlined, size: 21),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      note.heading,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (note.body.trim().isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        note.body.trim(),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: mutedInk,
                          fontSize: 13,
                          height: 1.4,
                        ),
                      ),
                    ],
                    const SizedBox(height: 7),
                    Text(
                      date,
                      style: const TextStyle(color: mutedInk, fontSize: 11),
                    ),
                  ],
                ),
              ),
              if (note.pinned || shownOnWidget) ...[
                const SizedBox(width: 8),
                Column(
                  children: [
                    if (note.pinned)
                      const Icon(
                        Icons.push_pin_rounded,
                        size: 17,
                        color: mutedInk,
                        semanticLabel: 'Đã ghim',
                      ),
                    if (shownOnWidget)
                      const Padding(
                        padding: EdgeInsets.only(top: 3),
                        child: Icon(
                          Icons.widgets_outlined,
                          size: 16,
                          color: mutedInk,
                          semanticLabel: 'Hiện trên widget',
                        ),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class NotesStatus extends StatelessWidget {
  const NotesStatus({super.key, required this.notes});

  final NotesController notes;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 8),
    child: Material(
      color: softYellow,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.only(left: 12, right: 5),
        child: Row(
          children: [
            Expanded(
              child: Text(
                notes.saveError
                    ? 'Có thay đổi chưa lưu.'
                    : 'Widget chưa cập nhật được.',
              ),
            ),
            TextButton(
              onPressed: notes.saveError ? notes.flush : notes.refreshWidget,
              child: const Text('Thử lại'),
            ),
          ],
        ),
      ),
    ),
  );
}
