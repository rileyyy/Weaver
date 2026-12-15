import 'package:flutter/material.dart';

/// The search field a phone's header shows in place of its other content
/// after the search icon is tapped. Closing it clears the search, since a
/// search in effect always keeps the field showing.
class CompactSearchField extends StatelessWidget {
  const CompactSearchField({
    super.key,
    required this.controller,
    required this.onSearchChanged,
    required this.onClose,
  });

  final TextEditingController controller;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onSearchChanged,
      autofocus: true,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        isDense: true,
        prefixIcon: const Icon(Icons.search),
        hintText: 'Search',
        border: const OutlineInputBorder(),
        suffixIcon: IconButton(
          icon: const Icon(Icons.close),
          tooltip: 'Close search',
          onPressed: () {
            controller.clear();
            onSearchChanged('');
            onClose();
          },
        ),
      ),
    );
  }
}
