import 'dart:async';

import 'package:flutter/material.dart';
import 'package:weaver/features/quick_capture/models/capture_draft.dart';
import 'package:weaver/features/quick_capture/models/shared_file.dart';
import 'package:weaver/features/quick_capture/quick_capture_view_model.dart';
import 'package:weaver/shared/models/work_item.dart';

/// Mirrors `WorkItem.WhenMaxLength` on the backend.
const int _whenMaxLength = 200;

/// A compact sheet for adding one item from outside the board: prefilled
/// from [draft], saved to a chosen Space. Completes with the saved item, or
/// null if dismissed.
Future<WorkItem?> showQuickCaptureSheet(
  BuildContext context, {
  required QuickCaptureViewModel viewModel,
  required CaptureDraft draft,
}) => showModalBottomSheet<WorkItem>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  useSafeArea: true,
  builder: (_) => QuickCaptureSheet(viewModel: viewModel, draft: draft),
);

class QuickCaptureSheet extends StatefulWidget {
  const QuickCaptureSheet({
    super.key,
    required this.viewModel,
    required this.draft,
  });

  final QuickCaptureViewModel viewModel;
  final CaptureDraft draft;

  @override
  State<QuickCaptureSheet> createState() => _QuickCaptureSheetState();
}

class _QuickCaptureSheetState extends State<QuickCaptureSheet> {
  late final TextEditingController _title = TextEditingController(
    text: widget.draft.title,
  );
  late final TextEditingController _notes = TextEditingController(
    text: widget.draft.description ?? '',
  );
  final TextEditingController _when = TextEditingController();
  late String? _url = widget.draft.url;
  late final List<SharedFile> _files = [...widget.draft.files];

  QuickCaptureViewModel get _viewModel => widget.viewModel;

  @override
  void initState() {
    super.initState();
    unawaited(_viewModel.load());
  }

  @override
  void dispose() {
    _title.dispose();
    _notes.dispose();
    _when.dispose();
    super.dispose();
  }

  bool get _canSave =>
      !_viewModel.isSaving &&
      _viewModel.selectedSpaceId != null &&
      _title.text.trim().isNotEmpty;

  Future<void> _save() async {
    final item = await _viewModel.save(
      title: _title.text,
      description: _notes.text,
      when: _when.text,
      url: _url,
      files: _files,
    );
    if (item != null && mounted) Navigator.of(context).pop(item);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _viewModel,
      builder: (context, _) => Padding(
        // Keeps the fields above the soft keyboard.
        padding: EdgeInsets.fromLTRB(
          16,
          0,
          16,
          16 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Add to Weaver',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              ..._fields(context),
              if (_viewModel.error case final String error) ...[
                const SizedBox(height: 12),
                Text(
                  error,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
              const SizedBox(height: 16),
              _actions(),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _fields(BuildContext context) {
    final locked = _viewModel.isCreated || _viewModel.isSaving;
    return [
      TextField(
        controller: _title,
        enabled: !locked,
        autofocus: widget.draft.title.isEmpty,
        maxLength: CaptureDraft.titleMaxLength,
        decoration: const InputDecoration(labelText: 'Title', counterText: ''),
        textCapitalization: TextCapitalization.sentences,
        onChanged: (_) => setState(() {}),
      ),
      const SizedBox(height: 8),
      TextField(
        controller: _notes,
        enabled: !locked,
        minLines: 1,
        maxLines: 4,
        decoration: const InputDecoration(labelText: 'Notes (optional)'),
      ),
      const SizedBox(height: 12),
      _spacePicker(context),
      const SizedBox(height: 8),
      TextField(
        controller: _when,
        enabled: !_viewModel.isSaving,
        maxLength: _whenMaxLength,
        decoration: const InputDecoration(
          labelText: 'When (optional)',
          hintText: 'e.g. this weekend, after the drywall',
          counterText: '',
        ),
      ),
      if (_url != null || _files.isNotEmpty) ...[
        const SizedBox(height: 8),
        _attachments(locked: locked),
      ],
    ];
  }

  Widget _spacePicker(BuildContext context) {
    if (_viewModel.isLoading) return const LinearProgressIndicator();
    if (_viewModel.loadError case final String loadError) {
      return Row(
        children: [
          Expanded(child: Text(loadError)),
          TextButton(onPressed: _viewModel.load, child: const Text('Retry')),
        ],
      );
    }
    return DropdownMenu<String>(
      // Rebuilt when the remembered Space arrives after the first frame.
      key: ValueKey(_viewModel.selectedSpaceId),
      initialSelection: _viewModel.selectedSpaceId,
      enabled: !_viewModel.isCreated && !_viewModel.isSaving,
      label: const Text('Space'),
      expandedInsets: EdgeInsets.zero,
      selectOnly: true,
      inputDecorationTheme: Theme.of(context).inputDecorationTheme,
      dropdownMenuEntries: [
        for (final space in _viewModel.spaces)
          DropdownMenuEntry(value: space.id, label: space.name),
      ],
      onSelected: (id) {
        if (id != null) _viewModel.selectSpace(id);
      },
    );
  }

  Widget _attachments({required bool locked}) => Wrap(
    spacing: 8,
    runSpacing: 4,
    children: [
      if (_url case final String url)
        InputChip(
          avatar: const Icon(Icons.link, size: 18),
          label: Text(url, overflow: TextOverflow.ellipsis),
          tooltip: url,
          deleteButtonTooltipMessage: 'Remove link',
          onDeleted: locked ? null : () => setState(() => _url = null),
        ),
      for (final file in _files)
        InputChip(
          avatar: const Icon(Icons.attach_file, size: 18),
          label: Text(file.fileName, overflow: TextOverflow.ellipsis),
          deleteButtonTooltipMessage: 'Remove file',
          onDeleted: locked ? null : () => setState(() => _files.remove(file)),
        ),
    ],
  );

  Widget _actions() => Row(
    mainAxisAlignment: MainAxisAlignment.end,
    children: [
      TextButton(
        onPressed: _viewModel.isSaving
            ? null
            : () => Navigator.of(context).pop(),
        child: const Text('Cancel'),
      ),
      const SizedBox(width: 8),
      FilledButton(
        onPressed: _canSave ? _save : null,
        child: _viewModel.isSaving
            ? const SizedBox.square(
                dimension: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Text(_viewModel.isCreated ? 'Try again' : 'Save'),
      ),
    ],
  );
}
