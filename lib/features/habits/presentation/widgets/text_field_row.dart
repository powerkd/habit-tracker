import 'package:cupertino_ui/cupertino_ui.dart';

/// Label on the left, borderless right-aligned text field filling the
/// rest of the row (iOS settings style).
class TextFieldRow extends StatelessWidget {
  const TextFieldRow({
    super.key,
    required this.label,
    required this.controller,
    required this.placeholder,
    this.onChanged,
    this.fieldKey,
    this.autofocus = false,
    this.focusNode,
  });

  final String label;
  final TextEditingController controller;
  final String placeholder;
  final ValueChanged<String>? onChanged;
  final Key? fieldKey;
  final bool autofocus;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Row(
        children: [
          Flexible(
            child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: CupertinoTextField(
              key: fieldKey,
              controller: controller,
              placeholder: placeholder,
              textAlign: TextAlign.end,
              decoration: null,
              autofocus: autofocus,
              focusNode: focusNode,
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }
}
