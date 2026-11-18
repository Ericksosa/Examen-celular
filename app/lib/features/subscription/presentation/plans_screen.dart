import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/widgets/design_system.dart';
import '../data/purchase_service.dart';
import '../domain/entitlements.dart';
import '../domain/subscription.dart';

/// Planes (mocks/Planes.png): monthly/yearly switch, free plan, premium
/// brand card and the purchase button. Prices stay "[Precio por definir]"
/// until the decision of PLAN.md task 1.14 (🛑).
class PlansScreen extends ConsumerStatefulWidget {
  const PlansScreen({super.key, this.reason});

  /// Why the teacher was sent here (a free-plan limit), shown on top.
  final String? reason;

  @override
  ConsumerState<PlansScreen> createState() => _PlansScreenState();
}

class _PlansScreenState extends ConsumerState<PlansScreen> {
  bool _yearly = true;

  late final PurchaseService _service;
  bool _restoring = false;

  @override
  void initState() {
    super.initState();
    _service = ref.read(purchaseServiceProvider);
    _service.state.addListener(_onState);
    if (_service.products.value.isEmpty) _service.loadProducts();
  }

  @override
  void dispose() {
    _service.state.removeListener(_onState);
    super.dispose();
  }

  void _onState() {
    if (!mounted) return;
    final l10n = context.l10n;
    final state = _service.state.value;
    if (state == PurchaseState.success) {
      showAppMessage(context, l10n.plansSuccess);
    } else if (state == PurchaseState.error) {
      showAppMessage(context, l10n.plansError(_service.lastError ?? ''));
    } else if (state == PurchaseState.idle && _restoring) {
      showAppMessage(context, l10n.plansRestoreNone);
    }
    if (state != PurchaseState.loading) _restoring = false;
    setState(() {});
  }

  Future<void> _restore() async {
    _restoring = true;
    await _service.restore();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    final t = context.type;
    final free = Entitlements.free;
    final current = ref.watch(entitlementsProvider);
    final state = _service.state.value;
    final products = _service.products.value;
    final selected =
        products[_yearly ? PremiumPeriod.yearly : PremiumPeriod.monthly];
    final busy =
        state == PurchaseState.loading || state == PurchaseState.pending;
    final String? notice = switch (state) {
      _ when current.isPremium => l10n.plansActive,
      PurchaseState.unavailable => l10n.plansUnavailable,
      PurchaseState.pending => l10n.plansPending,
      _ when products.isEmpty => l10n.plansNotLoaded,
      _ => null,
    };
    // Phones have a system back gesture; desktop and web need a button.
    final showBack =
        kIsWeb ||
        !{
          TargetPlatform.android,
          TargetPlatform.iOS,
        }.contains(defaultTargetPlatform);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: AppListBody(
                children: [
                  AppPageHeader(
                    title: l10n.plansTitle,
                    subtitle: Text(l10n.plansSubtitle),
                    trailing: showBack ? const AppBackButton() : null,
                    alignTrailing: CrossAxisAlignment.start,
                  ),
                  const SizedBox(height: AppSpacing.s4),
                  if (widget.reason != null) ...[
                    AppBanner(tone: AppTone.warning, message: widget.reason!),
                    const SizedBox(height: AppSpacing.s12),
                  ],
                  Semantics(
                    label: l10n.plansPeriod,
                    child: Row(
                      spacing: AppSpacing.s8,
                      children: [
                        for (final (yearly, label) in [
                          (false, l10n.plansMonthly),
                          (true, l10n.plansYearly),
                        ])
                          Expanded(
                            child: AppSegmentPill(
                              label: label,
                              selected: _yearly == yearly,
                              onTap: () => setState(() => _yearly = yearly),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s12),
                  AppCard(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: AppSpacing.s12,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                l10n.settingsPlanFree,
                                style: t.appBarTitle.copyWith(color: c.text),
                              ),
                            ),
                            if (!current.isPremium)
                              StatusChip(
                                label: l10n.plansYourPlan,
                                tone: AppTone.neutral,
                              ),
                          ],
                        ),
                        _Feature(l10n.plansFreeExams(free.maxActiveExams!)),
                        _Feature(
                          l10n.plansFreeStudents(free.maxStudentsPerExam!),
                        ),
                        _Feature(l10n.plansFreeScanner),
                        _Feature(l10n.plansFreeAds, included: false),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s12),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: c.brand,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: ScanCorners(
                      length: 18,
                      inset: 10,
                      color: ScanCornerColor.azulClaro,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 20,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: AppSpacing.s12,
                          children: [
                            Wrap(
                              alignment: WrapAlignment.spaceBetween,
                              crossAxisAlignment: WrapCrossAlignment.end,
                              spacing: AppSpacing.s8,
                              children: [
                                Text(
                                  l10n.settingsPlanPremium,
                                  style: t
                                      .numberOf(24)
                                      .copyWith(color: c.onBrand, height: 1.2),
                                ),
                                Text(
                                  selected == null
                                      ? l10n.plansPricePending
                                      : (_yearly
                                            ? l10n.plansPriceYearly(
                                                selected.price,
                                              )
                                            : l10n.plansPriceMonthly(
                                                selected.price,
                                              )),
                                  style: t
                                      .numberOf(16)
                                      .copyWith(color: c.azulClaro),
                                ),
                              ],
                            ),
                            _Feature(l10n.plansPremiumNoAds, onBrand: true),
                            _Feature(l10n.plansPremiumUnlimited, onBrand: true),
                            _Feature(l10n.plansPremiumAnalysis, onBrand: true),
                            _Feature(l10n.plansPremiumAi, onBrand: true),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s12),
                  if (notice != null) ...[
                    AppBanner(
                      tone: current.isPremium ? AppTone.success : AppTone.info,
                      message: notice,
                    ),
                    const SizedBox(height: AppSpacing.s12),
                  ],
                  Text(
                    l10n.plansNote,
                    style: t.caption.copyWith(
                      color: c.textMuted,
                      height: 17 / 12,
                    ),
                  ),
                ],
              ),
            ),
            AppContent(
              child: Padding(
                padding: const EdgeInsets.only(top: 10, bottom: 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: AppSpacing.s4,
                  children: [
                    AppButton(
                      label: l10n.plansChoosePremium,
                      onPressed: selected == null || busy || current.isPremium
                          ? null
                          : () => _service.buy(
                              _yearly
                                  ? PremiumPeriod.yearly
                                  : PremiumPeriod.monthly,
                            ),
                    ),
                    AppButton.text(
                      label: l10n.plansRestore,
                      onPressed: busy || state == PurchaseState.unavailable
                          ? null
                          : _restore,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Feature extends StatelessWidget {
  const _Feature(this.text, {this.included = true, this.onBrand = false});

  final String text;
  final bool included;
  final bool onBrand;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final color = onBrand ? c.onBrand : (included ? c.text : c.textMuted);
    final iconColor = onBrand
        ? c.onBrand
        : (included ? c.primary : c.textMuted);
    return Row(
      spacing: 10,
      children: [
        AppIcon(
          included ? AppIcons.check : AppIcons.close,
          size: 18,
          color: iconColor,
        ),
        Expanded(
          child: Text(
            text,
            style: context.type.bodySmall.copyWith(color: color),
          ),
        ),
      ],
    );
  }
}
