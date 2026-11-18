import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../theme/app_theme.dart';
import 'app_icons.dart';
import 'bubble.dart';
import 'focus_ring.dart';

/// Label shown above fields (`label` 700).
class AppFieldLabel extends StatelessWidget {
  const AppFieldLabel(this.text, {super.key, this.enabled = true});

  final String text;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: context.type.label.copyWith(
          fontSize: 13,
          height: 18 / 13,
          letterSpacing: 0.13,
          color: enabled ? c.text : c.disabledText,
        ),
      ),
    );
  }
}

/// Error line: icon + message (never color alone).
class AppFieldError extends StatelessWidget {
  const AppFieldError(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppIcon(AppIcons.error, size: AppSizes.iconInline, color: c.danger),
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
/// + message on error. Works inside a `Form` ([validator]) or standalone
/// ([errorText]).
class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.label,
    this.fieldKey,
    this.controller,
    this.focusNode,
    this.hint,
    this.helper,
    this.errorText,
    this.validator,
    this.onChanged,
    this.onSubmitted,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.inputFormatters,
    this.prefixIcon,
    this.suffix,
    this.obscureText = false,
    this.enabled = true,
    this.student = false,
    this.minLines,
    this.maxLines = 1,
    this.maxLength,
    this.autofocus = false,
    this.textAlign = TextAlign.start,
  });

  final String label;

  /// Key of the inner text field (tests use it to enter text).
  final Key? fieldKey;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String? hint;
  final String? helper;
  final String? errorText;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final TextCapitalization textCapitalization;
  final List<TextInputFormatter>? inputFormatters;
  final AppIconData? prefixIcon;
  final Widget? suffix;
  final bool obscureText;
  final bool enabled;
  final bool student;
  final int? minLines;
  final int? maxLines;
  final int? maxLength;
  final bool autofocus;
  final TextAlign textAlign;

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
          AppFieldLabel(label, enabled: enabled),
          TextFormField(
            key: fieldKey,
            controller: controller,
            focusNode: focusNode,
            onChanged: onChanged,
            onFieldSubmitted: onSubmitted,
            validator: validator,
            forceErrorText: errorText,
            errorBuilder: (context, message) => Padding(
              padding: const EdgeInsets.only(top: AppSpacing.s4),
              child: AppFieldError(message),
            ),
            keyboardType: keyboardType,
            textInputAction: textInputAction,
            textCapitalization: textCapitalization,
            inputFormatters: inputFormatters,
            obscureText: obscureText,
            enabled: enabled,
            minLines: minLines,
            maxLines: obscureText ? 1 : maxLines,
            maxLength: maxLength,
            autofocus: autofocus,
            textAlign: textAlign,
            style: context.type.bodyMedium.copyWith(
              color: enabled ? c.text : c.disabledText,
            ),
            decoration: InputDecoration(
              hintText: hint,
              // The counter is noise for short fields; the limit still applies.
              counterText: '',
              fillColor: enabled ? c.surface : c.disabledBg,
              prefixIcon: prefixIcon == null
                  ? null
                  : AppIcon(prefixIcon!, size: AppSizes.iconSmall),
              suffixIcon: suffix,
              constraints: BoxConstraints(minHeight: minHeight),
              contentPadding: EdgeInsets.symmetric(
                horizontal: AppSpacing.s16,
                vertical: (minHeight - 24) / 2 - 1,
              ),
            ),
          ),
          // Helper under the field, flush left (hidden while there is an
          // error, which takes its place).
          if (helper != null && errorText == null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                helper!,
                style: context.type.caption.copyWith(color: c.textMuted),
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
        style: context.type.bodyMedium.copyWith(color: c.text),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: context.type.bodyMedium.copyWith(color: c.textMuted),
          filled: true,
          fillColor: c.surface,
          prefixIcon: Padding(
            padding: const EdgeInsets.only(left: 16, right: 10),
            child: AppIcon(AppIcons.search, size: 20, color: c.textMuted),
          ),
          prefixIconConstraints: const BoxConstraints(minWidth: 46),
          constraints: const BoxConstraints(minHeight: AppSizes.field),
          border: border(c.outline, AppSizes.border),
          enabledBorder: border(c.outline, AppSizes.border),
          focusedBorder: border(c.primary, AppSizes.borderStrong),
          contentPadding: const EdgeInsets.fromLTRB(0, 14, 16, 14),
        ),
      ),
    );
  }
}

/// One choice of [AppSelectField]. [value] may be null (e.g. "Ninguna").
@immutable
class AppSelectItem<T> {
  const AppSelectItem(this.value, this.label);

  final T value;
  final String label;
}

/// Wraps the picked value so a null choice is not mistaken for "dismissed".
class _Picked<T> {
  const _Picked(this.value);

  final T value;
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
    final picked = await showModalBottomSheet<_Picked<T>>(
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
                child: Text(
                  label,
                  style: sheetContext.type.section.copyWith(
                    color: sheetContext.colors.text,
                  ),
                ),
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
                            icon: item.value == value ? AppIcons.check : null,
                          ),
                          title: Text(item.label),
                          onTap: () => Navigator.of(
                            sheetContext,
                          ).pop(_Picked<T>(item.value)),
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
    if (picked != null) onChanged?.call(picked.value);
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
        AppFieldLabel(label, enabled: enabled),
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
                        AppIcon(
                          AppIcons.chevronDown,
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
          AppFieldError(errorText!),
        ],
      ],
    );
  }
}
