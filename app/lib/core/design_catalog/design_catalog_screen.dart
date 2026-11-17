import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../widgets/design_system.dart';

/// Debug-only catalog of every design-system component, in light or dark
/// theme and at 100/150/200 % text, to compare with
/// docs/design/pantallas/Main.dc.html. Registered only in debug builds.
class DesignCatalogScreen extends StatefulWidget {
  const DesignCatalogScreen({super.key, this.dark, this.textScale = 1});

  /// Initial theme; null follows the platform brightness.
  final bool? dark;
  final double textScale;

  @override
  State<DesignCatalogScreen> createState() => _DesignCatalogScreenState();
}

class _DesignCatalogScreenState extends State<DesignCatalogScreen> {
  late bool _dark =
      widget.dark ??
      WidgetsBinding.instance.platformDispatcher.platformBrightness ==
          Brightness.dark;
  late double _scale = widget.textScale;

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: _dark ? AppTheme.dark() : AppTheme.light(),
      child: MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(_scale)),
        child: Builder(builder: _buildScaffold),
      ),
    );
  }

  Widget _buildScaffold(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.catalogTitle)),
      body: ListView(
        padding: const EdgeInsets.only(bottom: AppSpacing.s48),
        children: [
          _Controls(
            dark: _dark,
            scale: _scale,
            onDark: (v) => setState(() => _dark = v),
            onScale: (v) => setState(() => _scale = v),
          ),
          const _HeaderSection(),
          const _Gutter(child: _ColorSection()),
          const _Gutter(child: _TypeSection()),
          const _Gutter(child: _ButtonSection()),
          const _Gutter(child: _FieldSection()),
          const _Gutter(child: _CardSection()),
          const _Gutter(child: _BubbleSection()),
          const _Gutter(child: _StepsSection()),
          const _Gutter(child: _TrafficSection()),
          const _Gutter(child: _OptionSection()),
          const _Gutter(child: _BannerSection()),
          const _Gutter(child: _ProgressSection()),
          const _NavSection(),
        ],
      ),
    );
  }
}

class _Gutter extends StatelessWidget {
  const _Gutter({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: AppSizes.expandedContentMax,
        ),
        child: SizedBox(
          width: double.infinity,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.gutter,
              AppSpacing.s32,
              AppSpacing.gutter,
              0,
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s16),
      child: Semantics(
        header: true,
        child: Text(
          text,
          style: context.type.section.copyWith(color: context.colors.text),
        ),
      ),
    );
  }
}

class _Controls extends StatelessWidget {
  const _Controls({
    required this.dark,
    required this.scale,
    required this.onDark,
    required this.onScale,
  });

  final bool dark;
  final double scale;
  final ValueChanged<bool> onDark;
  final ValueChanged<double> onScale;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.gutter),
      child: Wrap(
        spacing: AppSpacing.s8,
        runSpacing: AppSpacing.s4,
        children: [
          AppFilterPill(
            label: l10n.catalogThemeLight,
            selected: !dark,
            onTap: () => onDark(false),
          ),
          AppFilterPill(
            label: l10n.catalogThemeDark,
            selected: dark,
            onTap: () => onDark(true),
          ),
          for (final s in const [1.0, 1.5, 2.0])
            AppFilterPill(
              label: l10n.catalogTextScale((s * 100).round()),
              selected: scale == s,
              onTap: () => onScale(s),
            ),
        ],
      ),
    );
  }
}

class _HeaderSection extends StatelessWidget {
  const _HeaderSection();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    return MediaQuery.removePadding(
      context: context,
      removeTop: true,
      child: BlueHeader(
        eyebrow: Row(
          children: [
            const BrandMark(size: 16),
            const SizedBox(width: AppSpacing.s8),
            Flexible(child: Text(l10n.appTitle)),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () {},
            tooltip: l10n.navSettings,
            icon: Icon(Icons.settings_rounded, color: c.onBrand),
          ),
        ],
        title: l10n.catalogSampleGreeting,
        stats: [
          HeaderStat(value: '12', label: l10n.catalogStatExams),
          HeaderStat(value: '48', label: l10n.catalogStatSheets),
          HeaderStat(value: '87', label: l10n.catalogStatAverage),
        ],
        overlapCard: AppCard(
          elevated: true,
          onTap: () {},
          child: ScanCorners(
            inset: 0,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.s16),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.catalogSampleSheets,
                          style: context.type
                              .numberOf(24)
                              .copyWith(color: c.text),
                        ),
                        Text(
                          l10n.catalogSampleSheetsBody,
                          style: context.type.bodySmall.copyWith(
                            color: c.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right_rounded, color: c.textMuted),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ColorSection extends StatelessWidget {
  const _ColorSection();

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    // Token names are code identifiers, shown as-is (debug only).
    final swatches = <(String, Color)>[
      ('azulProfundo', c.azulProfundo),
      ('azulClaro', c.azulClaro),
      ('brand', c.brand),
      ('primary', c.primary),
      ('primaryContainer', c.primaryContainer),
      ('info', c.info),
      ('infoContainer', c.infoContainer),
      ('background', c.background),
      ('surface', c.surface),
      ('surfaceVariant', c.surfaceVariant),
      ('outlineSubtle', c.outlineSubtle),
      ('outline', c.outline),
      ('text', c.text),
      ('textMuted', c.textMuted),
      ('disabledBg', c.disabledBg),
      ('disabledText', c.disabledText),
      ('success', c.success),
      ('successContainer', c.successContainer),
      ('warning', c.warning),
      ('warningContainer', c.warningContainer),
      ('danger', c.danger),
      ('dangerContainer', c.dangerContainer),
      ('scannerBg', c.scannerBg),
      ('scannerViewfinder', c.scannerViewfinder),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionTitle(context.l10n.catalogSectionColor),
        Wrap(
          spacing: AppSpacing.s12,
          runSpacing: AppSpacing.s12,
          children: [
            for (final (name, color) in swatches)
              SizedBox(
                width: 104,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: 56,
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(AppRadii.field),
                        border: Border.all(color: c.outlineSubtle),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s4),
                    Text(
                      name,
                      style: context.type.caption.copyWith(color: c.text),
                    ),
                    Text(
                      '#${(color.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}',
                      style: context.type.caption.copyWith(color: c.textMuted),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _TypeSection extends StatelessWidget {
  const _TypeSection();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final t = context.type;
    final c = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionTitle(l10n.catalogSectionType),
        AppCard(
          child: DefaultTextStyle.merge(
            style: TextStyle(color: c.text),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.s12,
              children: [
                Text('Aa 87', style: t.numberOf(56)),
                Text(l10n.catalogSampleGreeting, style: t.hero),
                Text(l10n.navExams, style: t.screenTitle),
                Text(l10n.catalogSampleCardTitle, style: t.appBarTitle),
                Text(l10n.catalogSampleSection, style: t.section),
                Text('07 / 20', style: t.numberOf(28)),
                Text(l10n.catalogSampleBody, style: t.body),
                Text(
                  l10n.catalogSampleBody,
                  style: t.bodySmall.copyWith(color: c.textMuted),
                ),
                Text(l10n.catalogSampleScan, style: t.label),
                Text(
                  l10n.catalogSampleCaption,
                  style: t.caption.copyWith(color: c.textMuted),
                ),
                Text(l10n.catalogSampleQuestion, style: t.examQuestion),
                Text('3/4', style: t.examOption),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ButtonSection extends StatelessWidget {
  const _ButtonSection();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionTitle(l10n.catalogSectionButtons),
        Wrap(
          spacing: AppSpacing.s12,
          runSpacing: AppSpacing.s12,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            AppButton(
              label: l10n.catalogSampleScan,
              icon: Icons.document_scanner_rounded,
              onPressed: () {},
            ),
            AppButton.outline(
              label: l10n.catalogSampleSeeGrades,
              onPressed: () {},
            ),
            AppButton.text(label: l10n.catalogSampleSeeAll, onPressed: () {}),
            AppButton.destructive(
              label: l10n.catalogSampleDelete,
              icon: Icons.delete_rounded,
              onPressed: () {},
            ),
            AppButton(label: l10n.catalogSampleDisabled, onPressed: null),
          ],
        ),
        const SizedBox(height: AppSpacing.s12),
        DecoratedBox(
          decoration: BoxDecoration(
            color: c.brand,
            borderRadius: BorderRadius.circular(AppRadii.toast),
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.s12),
            child: AppButton.light(
              label: l10n.catalogSampleStart,
              expand: true,
              onPressed: () {},
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.s12),
        AppButton(
          label: l10n.catalogSampleStart,
          student: true,
          expand: true,
          onPressed: () {},
        ),
      ],
    );
  }
}

class _FieldSection extends StatefulWidget {
  const _FieldSection();

  @override
  State<_FieldSection> createState() => _FieldSectionState();
}

class _FieldSectionState extends State<_FieldSection> {
  String? _group;
  bool _shuffle = true;
  bool _showScore = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.s16,
      children: [
        _SectionTitle(l10n.catalogSectionFields),
        AppTextField(
          label: l10n.catalogSampleFieldLabel,
          hint: l10n.catalogSampleFieldHint,
        ),
        AppTextField(
          label: l10n.catalogSampleFieldLabel,
          hint: l10n.catalogSampleFieldHint,
          errorText: l10n.catalogSampleFieldError,
        ),
        AppTextField(
          label: l10n.catalogSampleFieldLabel,
          hint: l10n.catalogSampleDisabled,
          enabled: false,
        ),
        AppSearchField(hint: l10n.catalogSampleSearch),
        AppSelectField<String>(
          label: l10n.catalogSampleSelectLabel,
          hint: l10n.catalogSampleSelectHint,
          value: _group,
          // Sample data.
          items: const [
            AppSelectItem('3A', '3.º A'),
            AppSelectItem('3B', '3.º B'),
            AppSelectItem('4A', '4.º A'),
          ],
          onChanged: (v) => setState(() => _group = v),
        ),
        AppCheckbox(
          value: _shuffle,
          label: l10n.catalogSampleCheckbox,
          onChanged: (v) => setState(() => _shuffle = v),
        ),
        MergeSemantics(
          child: SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: _showScore,
            onChanged: (v) => setState(() => _showScore = v),
            title: Text(l10n.catalogSampleSwitch),
          ),
        ),
      ],
    );
  }
}

class _CardSection extends StatelessWidget {
  const _CardSection();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    final t = context.type;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.s12,
      children: [
        _SectionTitle(l10n.catalogSectionCards),
        AppCard(
          onTap: () {},
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: AppSpacing.s4,
                  children: [
                    Text(
                      l10n.catalogSampleCardTitle,
                      style: t.section.copyWith(color: c.text),
                    ),
                    Text(
                      l10n.catalogSampleCardBody,
                      style: t.bodySmall.copyWith(color: c.textMuted),
                    ),
                    StatusChip(
                      label: l10n.catalogStatusReady,
                      tone: AppTone.info,
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: c.textMuted),
            ],
          ),
        ),
        AppCard.brand(
          child: ScanCorners(
            color: ScanCornerColor.azulClaro,
            inset: 0,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.s16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.s8,
                children: [
                  Text(
                    l10n.catalogSampleBrandTitle,
                    style: t.section.copyWith(color: c.onBrand),
                  ),
                  Text(
                    l10n.catalogSampleBrandBody,
                    style: t.bodySmall.copyWith(color: c.onBrandMuted),
                  ),
                  AppButton.light(
                    label: l10n.catalogSampleStart,
                    onPressed: () {},
                  ),
                ],
              ),
            ),
          ),
        ),
        _SectionTitle(l10n.catalogSectionCorners),
        DecoratedBox(
          decoration: BoxDecoration(
            color: c.surfaceVariant,
            borderRadius: BorderRadius.circular(AppRadii.toast),
          ),
          child: ScanCorners(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.s24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.catalogSampleSheets,
                    style: t.numberOf(22).copyWith(color: c.text),
                  ),
                  Text(
                    l10n.catalogSampleSheetsBody,
                    style: t.bodySmall.copyWith(color: c.textMuted),
                  ),
                ],
              ),
            ),
          ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            color: c.scannerBg,
            borderRadius: BorderRadius.circular(AppRadii.toast),
          ),
          child: ScanCorners(
            color: ScanCornerColor.azulClaro,
            length: 32,
            stroke: 4,
            inset: AppSpacing.s16,
            child: const SizedBox(height: 140, width: double.infinity),
          ),
        ),
      ],
    );
  }
}

class _BubbleSection extends StatefulWidget {
  const _BubbleSection();

  @override
  State<_BubbleSection> createState() => _BubbleSectionState();
}

class _BubbleSectionState extends State<_BubbleSection> {
  int _filter = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.s16,
      children: [
        _SectionTitle(l10n.catalogSectionBubbles),
        const Wrap(
          spacing: AppSpacing.s12,
          runSpacing: AppSpacing.s12,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            AnswerBubble(label: 'A', size: AppSizes.bubbleSmall),
            AnswerBubble(
              label: 'B',
              state: BubbleState.filled,
              size: AppSizes.bubbleStep,
            ),
            AnswerBubble(
              label: 'C',
              state: BubbleState.ink,
              size: AppSizes.bubbleReview,
            ),
            AnswerBubble(
              label: 'D',
              state: BubbleState.key,
              size: AppSizes.bubbleOption,
            ),
            AnswerBubble(
              label: '3B',
              state: BubbleState.current,
              size: AppSizes.bubbleLarge,
            ),
            BrandMark(onBlue: false),
          ],
        ),
        Wrap(
          spacing: AppSpacing.s8,
          runSpacing: AppSpacing.s8,
          children: [
            StatusChip(label: l10n.catalogStatusDraft, tone: AppTone.neutral),
            StatusChip(label: l10n.catalogStatusReady, tone: AppTone.info),
            StatusChip(label: l10n.catalogStatusScanning, tone: AppTone.info),
            StatusChip(label: l10n.catalogStatusGraded, tone: AppTone.success),
            StatusChip(label: l10n.catalogStatusReview, tone: AppTone.warning),
            StatusChip(label: l10n.catalogStatusLow, tone: AppTone.danger),
            StatusChip(label: l10n.catalogStatusNew, tone: AppTone.accent),
          ],
        ),
        Wrap(
          spacing: AppSpacing.s8,
          children: [
            for (final (i, label) in [
              l10n.catalogFilterAll,
              l10n.catalogFilterDrafts,
              l10n.catalogFilterGraded,
            ].indexed)
              AppFilterPill(
                label: label,
                selected: _filter == i,
                onTap: () => setState(() => _filter = i),
              ),
          ],
        ),
      ],
    );
  }
}

class _StepsSection extends StatelessWidget {
  const _StepsSection();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionTitle(l10n.catalogSectionSteps),
        AppSteps(
          current: 1,
          labels: [
            l10n.catalogStepDetails,
            l10n.catalogStepQuestions,
            l10n.catalogStepVersions,
            l10n.catalogStepPrint,
          ],
        ),
      ],
    );
  }
}

class _TrafficSection extends StatelessWidget {
  const _TrafficSection();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionTitle(context.l10n.catalogSectionTraffic),
        const Wrap(
          spacing: AppSpacing.s8,
          runSpacing: AppSpacing.s8,
          children: [
            TrafficLightPill(status: PresenceStatus.inApp),
            TrafficLightPill(status: PresenceStatus.away),
            TrafficLightPill(status: PresenceStatus.out),
          ],
        ),
      ],
    );
  }
}

class _OptionSection extends StatefulWidget {
  const _OptionSection();

  @override
  State<_OptionSection> createState() => _OptionSectionState();
}

class _OptionSectionState extends State<_OptionSection> {
  int _selected = 1;

  @override
  Widget build(BuildContext context) {
    // Sample options (fractions are data, not UI copy).
    const options = ['6/4', '3/4', '2/8', '8/6'];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s12,
      children: [
        _SectionTitle(context.l10n.catalogSectionOption),
        Text(
          context.l10n.catalogSampleQuestion,
          style: context.type.examQuestion.copyWith(color: context.colors.text),
        ),
        for (var i = 0; i < options.length; i++)
          AnswerOption(
            letter: String.fromCharCode(65 + i),
            selected: _selected == i,
            onTap: () => setState(() => _selected = i),
            child: Text(options[i]),
          ),
      ],
    );
  }
}

class _BannerSection extends StatelessWidget {
  const _BannerSection();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s12,
      children: [
        _SectionTitle(l10n.catalogSectionBanners),
        AppBanner(message: l10n.catalogBannerInfo),
        AppBanner(message: l10n.catalogBannerSuccess, tone: AppTone.success),
        AppBanner(
          title: l10n.catalogBannerWarningTitle,
          message: l10n.catalogBannerWarning,
          tone: AppTone.warning,
          action: AppButton.text(
            label: l10n.catalogSampleSeeAll,
            onPressed: () {},
          ),
        ),
        AppBanner(message: l10n.catalogBannerDanger, tone: AppTone.danger),
      ],
    );
  }
}

class _ProgressSection extends StatelessWidget {
  const _ProgressSection();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s16,
      children: [
        _SectionTitle(l10n.catalogSectionProgress),
        AppProgressBar(
          value: 12 / 20,
          semanticLabel: l10n.catalogProgressLabel,
          semanticValue: l10n.progressOf(12, 20),
        ),
        BubbleProgress(
          total: 10,
          answered: const {0, 1, 2, 4, 5},
          current: 6,
          semanticLabel: l10n.catalogProgressLabel,
          semanticValue: l10n.progressOf(5, 10),
        ),
        ReviewBubbleRow(
          number: '3',
          letters: const ['A', 'B', 'C', 'D'],
          marks: const [
            ReviewMark.none,
            ReviewMark.marked,
            ReviewMark.marked,
            ReviewMark.none,
          ],
          doubtful: true,
          semanticLabel: l10n.catalogReviewDoubt,
        ),
        ReviewBubbleRow(
          number: '4',
          letters: const ['A', 'B', 'C', 'D'],
          marks: const [
            ReviewMark.none,
            ReviewMark.none,
            ReviewMark.marked,
            ReviewMark.key,
          ],
          semanticLabel: l10n.catalogReviewOk,
        ),
      ],
    );
  }
}

class _NavSection extends StatefulWidget {
  const _NavSection();

  @override
  State<_NavSection> createState() => _NavSectionState();
}

class _NavSectionState extends State<_NavSection> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    final items = [
      AppNavItem(
        icon: Icons.home_outlined,
        selectedIcon: Icons.home_rounded,
        label: l10n.navHome,
      ),
      AppNavItem(
        icon: Icons.groups_outlined,
        selectedIcon: Icons.groups_rounded,
        label: l10n.navGroups,
      ),
      AppNavItem(
        icon: Icons.assignment_outlined,
        selectedIcon: Icons.assignment_rounded,
        label: l10n.navExams,
      ),
      AppNavItem(
        icon: Icons.menu_book_outlined,
        selectedIcon: Icons.menu_book_rounded,
        label: l10n.navBank,
      ),
      AppNavItem(icon: Icons.bar_chart_rounded, label: l10n.navReports),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Gutter(child: _SectionTitle(l10n.catalogSectionNav)),
        SizedBox(
          height: 460,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.gutter),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: AppSideNav(
                items: items,
                selectedIndex: _index,
                onSelected: (i) => setState(() => _index = i),
                header: Row(
                  children: [
                    const BrandMark(size: 14, onBlue: false),
                    const SizedBox(width: AppSpacing.s8),
                    Flexible(
                      child: Text(
                        l10n.appTitle,
                        style: context.type.label.copyWith(color: c.text),
                      ),
                    ),
                  ],
                ),
                footer: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.s16,
                      ),
                      leading: const Icon(Icons.settings_rounded),
                      title: Text(l10n.navSettings),
                      onTap: () {},
                    ),
                    Row(
                      children: [
                        Icon(
                          Icons.cloud_done_rounded,
                          size: AppSizes.iconInline,
                          color: c.success,
                        ),
                        const SizedBox(width: AppSpacing.s8),
                        Expanded(
                          child: Text(
                            l10n.savedOnDevice,
                            style: context.type.caption.copyWith(
                              color: c.textMuted,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.s24),
        AppNavigationBar(
          items: items,
          selectedIndex: _index,
          onSelected: (i) => setState(() => _index = i),
        ),
      ],
    );
  }
}
