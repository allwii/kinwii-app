import 'dart:async';

import 'package:flutter/material.dart';

import '../../data/database.dart';
import '../../l10n/l10n.dart';
import '../theme/app_colors.dart';

/// Display info for journal entry kinds.
extension EntryKindUi on EntryKind {
  String get label => switch (this) {
        EntryKind.learning => L10n.current.entryKindLearning,
        EntryKind.mistake => L10n.current.entryKindMistake,
        EntryKind.improvement => L10n.current.entryKindImprovement,
        EntryKind.note => L10n.current.entryKindNote,
        EntryKind.decision => L10n.current.entryKindDecision,
      };

  String get pluralLabel => switch (this) {
        EntryKind.learning => L10n.current.entryKindLearnings,
        EntryKind.mistake => L10n.current.entryKindMistakes,
        EntryKind.improvement => L10n.current.entryKindImprovements,
        EntryKind.note => L10n.current.entryKindNotes,
        EntryKind.decision => L10n.current.entryKindDecisions,
      };

  IconData get icon => switch (this) {
        EntryKind.learning => Icons.lightbulb_outline,
        EntryKind.mistake => Icons.error_outline,
        EntryKind.improvement => Icons.trending_up,
        EntryKind.note => Icons.notes,
        EntryKind.decision => Icons.alt_route,
      };

  Color get color => switch (this) {
        EntryKind.learning => AppColors.learning,
        EntryKind.mistake => AppColors.mistake,
        EntryKind.improvement => AppColors.improvement,
        EntryKind.note => AppColors.note,
        EntryKind.decision => AppColors.decision,
      };

  Color get background => switch (this) {
        EntryKind.learning => AppColors.learningBg,
        EntryKind.mistake => AppColors.mistakeBg,
        EntryKind.improvement => AppColors.improvementBg,
        EntryKind.note => AppColors.noteBg,
        EntryKind.decision => AppColors.decisionBg,
      };
}

class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key, this.trailing});
  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, top: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              L10n.upper(text),
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.8,
                color: AppColors.contentTertiary,
              ),
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

class KindChip extends StatelessWidget {
  const KindChip(this.kind, {super.key, this.selected = true, this.onTap});
  final EntryKind kind;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? kind.background : Colors.white,
      shape: StadiumBorder(
        side: BorderSide(color: selected ? kind.background : AppColors.borderSubtle),
      ),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(kind.icon, size: 14, color: selected ? kind.color : AppColors.contentTertiary),
              const SizedBox(width: 4),
              Text(
                kind.label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: selected ? kind.color : AppColors.contentSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Small rounded label, e.g. a priority or goal name on a task.
class TagChip extends StatelessWidget {
  const TagChip(this.text, {super.key, this.color, this.background});
  final String text;
  final Color? color;
  final Color? background;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: background ?? AppColors.kiwi50,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: color ?? AppColors.kiwi700,
        ),
      ),
    );
  }
}

/// A comfortable multi-line writing area that saves itself (debounced) and
/// on dispose. No save button.
class WritingField extends StatefulWidget {
  const WritingField({
    super.key,
    required this.initialText,
    required this.onSave,
    this.hint,
    this.minLines = 3,
    this.autofocus = false,
    this.large = false,
  });

  final String initialText;
  final Future<void> Function(String text) onSave;
  final String? hint;
  final int minLines;
  final bool autofocus;
  final bool large;

  @override
  State<WritingField> createState() => _WritingFieldState();
}

class _WritingFieldState extends State<WritingField> {
  late final TextEditingController _controller =
      TextEditingController(text: widget.initialText);
  Timer? _debounce;
  late String _saved = widget.initialText;

  void _changed(String _) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 600), _save);
  }

  Future<void> _save() async {
    final text = _controller.text;
    if (text == _saved) return;
    _saved = text;
    await widget.onSave(text);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _save();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _controller,
      onChanged: _changed,
      autofocus: widget.autofocus,
      minLines: widget.minLines,
      maxLines: null,
      keyboardType: TextInputType.multiline,
      textCapitalization: TextCapitalization.sentences,
      style: TextStyle(
        fontSize: widget.large ? 18 : 16,
        height: 1.6,
        color: AppColors.content,
      ),
      decoration: InputDecoration(
        hintText: widget.hint,
        hintStyle: const TextStyle(color: AppColors.contentTertiary),
        contentPadding: const EdgeInsets.all(16),
      ),
    );
  }
}

/// Primary full-width button used in flows.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({super.key, required this.label, this.onPressed, this.loading = false});
  final String label;
  final VoidCallback? onPressed;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: loading ? null : onPressed,
        child: loading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
              )
            : Text(label),
      ),
    );
  }
}

/// Text-input dialog, returns the entered text or null.
Future<String?> promptText(
  BuildContext context, {
  required String title,
  String? hint,
  String initial = '',
  String? action,
}) {
  final controller = TextEditingController(text: initial);
  return showDialog<String>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: TextField(
        controller: controller,
        autofocus: true,
        minLines: 1,
        maxLines: 4,
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(hintText: hint),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(context.l10n.commonCancel)),
        TextButton(
          onPressed: () => Navigator.pop(context, controller.text.trim()),
          child: Text(action ?? context.l10n.commonSave),
        ),
      ],
    ),
  );
}

Future<bool> confirm(
  BuildContext context, {
  required String title,
  String? message,
  String? action,
  bool destructive = true,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: message == null ? null : Text(message),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: Text(context.l10n.commonCancel)),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text(action ?? context.l10n.commonDelete,
              style: TextStyle(color: destructive ? AppColors.danger : null)),
        ),
      ],
    ),
  );
  return result ?? false;
}

void showSnack(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message), behavior: SnackBarBehavior.floating));
}

/// Standard bottom sheet wrapper with keyboard padding and a drag handle.
Future<T?> showKinwiiSheet<T>(BuildContext context, Widget child) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (context) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: AppColors.borderSubtle,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            child,
          ],
        ),
      ),
    ),
  );
}
