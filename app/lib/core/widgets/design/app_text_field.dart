import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../theme/app_theme.dart';
import 'bubble.dart';
import 'focus_ring.dart';

/// Label shown above fields (`label` 700).
class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text, {required this.enabled});

  final String text;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s8),
      child: Text(
        text,
        style: context.type.label.copyWith(
          fontSize: 14,
          color: enabled ? c.text : c.disabledText,
        ),
      ),
    );
  }
}

/// Error line: icon + message (never color alone).
class _FieldError extends StatelessWidget {
  const _FieldError(this.message);

  final String message;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.error_rounded, size: AppSizes.iconInline, color: c.danger),
        const SizedBox(width: AppSpacing.s4),
        Expanded(
          child: Text(
            message,
            style: context.type.caption.copyWith(
              color: c.danger,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

/// Text field from DESIGN.md §3: label above, 52 px (56 student), radius 14,
/// 1.5 px `outline` border, 2 px `primary` when focused, 2 px `danger` + icon
/// + message on error.
class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.label,
    this.controller,
    this.hint,
    this.helper,
    this.errorText,
    this.onChanged,
    this.onSubmitted,
    this.keyboardType,
    this.textInputAction,
    this.inputFormatters,
    this.prefixIcon,
    this.obscureText = false,
    this.enabled = true,
    this.student = false,
    this.maxLines = 1,
    this.autofocus = false,
  });

  final String label;
  final TextEditingController? controller;
  final String? hint;
  final String? helper;
  final String? errorText;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final List<TextInputFormatter>? inputFormatters;
  final IconData? prefixIcon;
  final bool obscureText;
  final bool enabled;
  final bool student;
  final int? maxLines;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final minHeight = student ? AppSizes.fieldStudent : AppSizes.field;
    // MergeSemantics joins the visible label with the field, so screen
    // readers announce "label, text field".
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          _FieldLabel(label, enabled: enabled),
          TextField(
            controller: controller,
            onChanged: onChanged,
            onSubmitted: onSubmitted,
            keyboardType: keyboardType,
            textInputAction: textInputAction,
            inputFormatters: inputFormatters,
            obscureText: obscureText,
            enabled: enabled,
            maxLines: obscureText ? 1 : maxLines,
            autofocus: autofocus,
            style: context.type.body.copyWith(
              color: enabled ? c.text : c.disabledText,
            ),
            decoration: InputDecoration(
              hintText: hint,
              helperText: errorText == null ? helper : null,
              error: errorText == null ? null : _FieldError(errorText!),
              fillColor: enabled ? c.surface : c.disabledBg,
              prefixIcon: prefixIcon == null
                  ? null
                  : Icon(prefixIcon, size: AppSizes.iconSmall),
              constraints: BoxConstraints(minHeight: minHeight),
              contentPadding: EdgeInsets.symmetric(
                horizontal: AppSpacing.s16,
                vertical: (minHeight - 24) / 2 - 1,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Search field: pill with a search icon.
class AppSearchField extends StatelessWidget {
  const AppSearchField({
    super.key,
    required this.hint,
    this.controller,
    this.onChanged,
  });

  /// Also used as the accessible label.
  final String hint;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    OutlineInputBorder border(Color color, double width) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadii.full),
      borderSide: BorderSide(color: color, width: width),
    );
    return Semantics(
      label: hint,
      textField: true,
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        textInputAction: TextInputAction.search,
        style: context.type.body.copyWith(color: c.text),
        decoration: InputDecoration(
          hintText: hint,
          prefixIcon: const Icon(Icons.search_rounded),
          constraints: const BoxConstraints(minHeight: AppSizes.field),
          border: border(c.outline, AppSizes.border),
          enabledBorder: border(c.outline, AppSizes.border),
          focusedBorder: border(c.primary, AppSizes.borderStrong),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s16,
            vertical: AppSpacing.s12,
          ),
        ),
      ),
    );
  }
}

/// One choice of [AppSelectField].
@immutable
class AppSelectItem<T> {
  const AppSelectItem(this.value, this.label);

  final T value;
  final String label;
}

/// Selector: looks like a field with a chevron; opens a bottom sheet.
class AppSelectField<T> extends StatelessWidget {
  const AppSelectField({
    super.key,
    required this.label,
    required this.items,
    required this.value,
    required this.onChanged,
    this.hint,
    this.errorText,
  });

  final String label;
  final List<AppSelectItem<T>> items;
  final T? value;
  final ValueChanged<T>? onChanged;
  final String? hint;
  final String? errorText;

  Future<void> _open(BuildContext context) async {
    final picked = await showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.gutter,
            0,
            AppSpacing.gutter,
            AppSpacing.s16,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                header: true,
                child: Text(label, style: sheetContext.type.section),
              ),
              const SizedBox(height: AppSpacing.s8),
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    for (final item in items)
                      Semantics(
                        inMutuallyExclusiveGroup: true,
                        checked: item.value == value,
                        child: ListTile(
                          leading: AnswerBubble(
                            size: AppSizes.bubbleCheckbox,
                            state: item.value == value
                                ? BubbleState.filled
                                : BubbleState.empty,
                            icon: item.value == value
                                ? Icons.check_rounded
                                : null,
                          ),
                          title: Text(item.label),
                          onTap: () =>
                              Navigator.of(sheetContext).pop(item.value),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (picked != null) onChanged?.call(picked);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final enabled = onChanged != null;
    final selected = items.where((i) => i.value == value).firstOrNull;
    final hasError = errorText != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        _FieldLabel(label, enabled: enabled),
        Semantics(
          button: true,
          enabled: enabled,
          label: label,
          value: selected?.label ?? hint,
          excludeSemantics: true,
          child: AppFocusRing(
            borderRadius: AppRadii.field,
            child: Material(
              color: enabled ? c.surface : c.disabledBg,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadii.field),
                side: BorderSide(
                  color: hasError ? c.danger : c.outline,
                  width: hasError ? AppSizes.borderStrong : AppSizes.border,
                ),
              ),
              child: InkWell(
                onTap: enabled ? () => _open(context) : null,
                borderRadius: BorderRadius.circular(AppRadii.field),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: AppSizes.field),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.s16,
                      vertical: AppSpacing.s12,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            selected?.label ?? hint ?? '',
                            style: context.type.body.copyWith(
                              color: selected == null || !enabled
                                  ? c.textMuted
                                  : c.text,
                            ),
                          ),
                        ),
                        Icon(
                          Icons.expand_more_rounded,
                          color: enabled ? c.textMuted : c.disabledText,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        if (hasError) ...[
          const SizedBox(height: AppSpacing.s4),
          _FieldError(errorText!),
        ],
      ],
    );
  }
}
