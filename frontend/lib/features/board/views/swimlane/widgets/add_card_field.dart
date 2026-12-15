import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// The "+" in a swim-lane cell. Tapping it opens a title field in a card's
/// place. Enter creates the item and leaves the field open and empty for
/// the next one; Escape, or leaving the field while it's empty, closes it.
/// A failed create keeps the text, so it can be tried again.
class AddCardField extends StatefulWidget {
  const AddCardField({
    super.key,
    required this.width,
    required this.height,
    required this.statusName,
    required this.onSubmitted,
  });

  /// A card's size, which the open field takes.
  final double width;
  final double height;

  /// The cell's status, to say where the "+" adds to.
  final String statusName;

  /// Creates an item with the trimmed, non-empty [title]; resolves to
  /// whether it was created.
  final Future<bool> Function(String title) onSubmitted;

  @override
  State<AddCardField> createState() => _AddCardFieldState();
}

class _AddCardFieldState extends State<AddCardField> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  bool _isEditing = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_onFocusChanged);
  }

  @override
  void dispose() {
    _focusNode
      ..removeListener(_onFocusChanged)
      ..dispose();
    _controller.dispose();
    super.dispose();
  }

  // Text already typed is kept when focus moves away, so a stray click
  // doesn't throw it away.
  void _onFocusChanged() {
    if (!_focusNode.hasFocus && !_isSaving && _controller.text.trim().isEmpty) {
      _close();
    }
  }

  void _open() => setState(() => _isEditing = true);

  void _close() {
    if (!mounted) return;
    _controller.clear();
    setState(() => _isEditing = false);
  }

  Future<void> _submit() async {
    if (_isSaving) return;
    final title = _controller.text.trim();
    if (title.isEmpty) return _close();

    setState(() => _isSaving = true);
    final created = await widget.onSubmitted(title);
    if (!mounted) return;
    setState(() => _isSaving = false);
    if (created) _controller.clear();
    _focusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    if (!_isEditing) {
      return Align(
        alignment: Alignment.bottomRight,
        child: IconButton(
          icon: const Icon(Icons.add),
          iconSize: 18,
          visualDensity: VisualDensity.compact,
          tooltip: 'Add to ${widget.statusName}',
          onPressed: _open,
        ),
      );
    }

    final colorScheme = Theme.of(context).colorScheme;
    return SizedBox(
      width: widget.width,
      height: widget.height,
      child: Material(
        color: colorScheme.surface,
        elevation: 1,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: CallbackShortcuts(
            bindings: {
              const SingleActivator(LogicalKeyboardKey.escape): _close,
            },
            child: Center(
              child: TextField(
                controller: _controller,
                focusNode: _focusNode,
                autofocus: true,
                // Read-only rather than disabled while saving, so the field
                // keeps focus for the next title.
                readOnly: _isSaving,
                textInputAction: TextInputAction.done,
                decoration: const InputDecoration(
                  hintText: 'Title, then Enter',
                  border: InputBorder.none,
                  isDense: true,
                ),
                // Enter would otherwise drop focus; it stays for the next
                // title.
                onEditingComplete: () {},
                onSubmitted: (_) => unawaited(_submit()),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
