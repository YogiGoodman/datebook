import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:datebook/ui/core/themes/app_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// An alert with one name field, as Photos asks for a new album's name: the
/// trimmed name, or null when cancelled. [confirmLabel] is dimmed until
/// there is a name.
Future<String?> promptForName(
  BuildContext context, {
  required String title,
  required String message,
  required String placeholder,
  required String cancelLabel,
  required String confirmLabel,
}) => showDialog<String>(
  context: context,
  builder: (context) => _NamePrompt(
    title: title,
    message: message,
    placeholder: placeholder,
    cancelLabel: cancelLabel,
    confirmLabel: confirmLabel,
  ),
);

class _NamePrompt extends StatefulWidget {
  const _NamePrompt({
    required this.title,
    required this.message,
    required this.placeholder,
    required this.cancelLabel,
    required this.confirmLabel,
  });

  final String title;
  final String message;
  final String placeholder;
  final String cancelLabel;
  final String confirmLabel;

  @override
  State<_NamePrompt> createState() => _NamePromptState();
}

class _NamePromptState extends State<_NamePrompt> {
  final _name = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  String get _trimmed => _name.text.trim();

  void _submit() {
    if (_trimmed.isNotEmpty) Navigator.of(context).pop(_trimmed);
  }

  @override
  Widget build(BuildContext context) {
    final ready = _trimmed.isNotEmpty;
    void cancel() => Navigator.of(context).pop();
    if (Theme.of(context).platform == TargetPlatform.iOS) {
      return CupertinoAlertDialog(
        title: Text(widget.title),
        content: Column(
          children: [
            Text(widget.message),
            const SizedBox(height: AppSpacing.s),
            CupertinoTextField(
              controller: _name,
              autofocus: true,
              placeholder: widget.placeholder,
              textCapitalization: TextCapitalization.words,
              onChanged: (_) => setState(() {}),
              onSubmitted: (_) => _submit(),
            ),
          ],
        ),
        actions: [
          CupertinoDialogAction(
            onPressed: cancel,
            child: Text(widget.cancelLabel),
          ),
          CupertinoDialogAction(
            isDefaultAction: true,
            onPressed: ready ? _submit : null,
            child: Text(widget.confirmLabel),
          ),
        ],
      );
    }
    return AlertDialog(
      title: Text(widget.title),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(widget.message),
          TextField(
            controller: _name,
            autofocus: true,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(labelText: widget.placeholder),
            onChanged: (_) => setState(() {}),
            onSubmitted: (_) => _submit(),
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: cancel, child: Text(widget.cancelLabel)),
        TextButton(
          onPressed: ready ? _submit : null,
          child: Text(widget.confirmLabel),
        ),
      ],
    );
  }
}
