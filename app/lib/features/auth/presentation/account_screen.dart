import 'package:flutter/material.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/widgets/design_system.dart';

/// Cuenta opcional (mocks/Cuenta opcional.png): blue header with the
/// benefits, email/password, Google/Apple and "Ahora no". The app works the
/// same without an account.
class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key});

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _comingSoon() {
    // TODO(fase-1): sign up and sign in (tasks 1.11 and 1.12).
    final l10n = context.l10n;
    infoDialog(
      context,
      title: l10n.settingsComingSoonTitle,
      message: l10n.accountComingSoon,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    final t = context.type;

    Widget benefit(String text) => Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.s12,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 3),
          child: Container(
            width: 14,
            height: 14,
            decoration: BoxDecoration(
              color: c.azulClaro,
              shape: BoxShape.circle,
            ),
          ),
        ),
        Expanded(
          child: Text(text, style: t.bodySmall.copyWith(color: c.onBrand)),
        ),
      ],
    );

    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: c.brand,
                    borderRadius: const BorderRadius.vertical(
                      bottom: Radius.circular(AppRadii.header),
                    ),
                  ),
                  child: SafeArea(
                    bottom: false,
                    child: AppContent(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 18, bottom: 24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 10,
                          children: [
                            Row(
                              spacing: AppSpacing.s12,
                              children: [
                                const AppBackButton(onBrand: true),
                                Expanded(
                                  child: Semantics(
                                    header: true,
                                    child: Text(
                                      l10n.accountTitle,
                                      style: t.appBarTitle.copyWith(
                                        color: c.onBrand,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.s4,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                spacing: 14,
                                children: [
                                  Text(
                                    l10n.accountHeadline,
                                    style: t.screenTitle.copyWith(
                                      color: c.onBrand,
                                    ),
                                  ),
                                  Column(
                                    spacing: AppSpacing.s8,
                                    children: [
                                      benefit(l10n.accountBenefitBackup),
                                      benefit(l10n.accountBenefitDevices),
                                      benefit(l10n.accountBenefitPremium),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                AppContent(
                  student: true,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 14,
                      children: [
                        AppTextField(
                          label: l10n.accountEmail,
                          controller: _email,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                        ),
                        AppTextField(
                          label: l10n.accountPassword,
                          controller: _password,
                          obscureText: true,
                          helper: l10n.accountPasswordHelp,
                        ),
                        AppButton(
                          label: l10n.accountCreate,
                          onPressed: _comingSoon,
                        ),
                        Row(
                          spacing: AppSpacing.s12,
                          children: [
                            Expanded(child: Divider(color: c.outlineSubtle)),
                            Text(
                              l10n.accountOr,
                              style: t.bodySmall.copyWith(
                                fontSize: 13,
                                color: c.textMuted,
                              ),
                            ),
                            Expanded(child: Divider(color: c.outlineSubtle)),
                          ],
                        ),
                        Row(
                          spacing: 10,
                          children: [
                            Expanded(
                              child: AppButton.outline(
                                label: l10n.accountGoogle,
                                onPressed: _comingSoon,
                              ),
                            ),
                            Expanded(
                              child: AppButton.outline(
                                label: l10n.accountApple,
                                onPressed: _comingSoon,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
              child: Column(
                spacing: 2,
                children: [
                  AppButton.text(
                    label: l10n.accountNotNow,
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                  Text(
                    l10n.accountWorksWithout,
                    textAlign: TextAlign.center,
                    style: t.caption.copyWith(color: c.textMuted),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
