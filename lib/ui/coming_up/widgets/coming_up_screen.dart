import 'package:datebook/l10n/generated/app_localizations.dart';
import 'package:datebook/ui/core/themes/app_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// Placeholder for the Coming up stack, which spec 005 builds.
class ComingUpScreen extends StatelessWidget {
  const ComingUpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.l),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                header: true,
                child: Text(strings.comingUpTitle, style: text.headlineMedium),
              ),
              const SizedBox(height: AppSpacing.m),
              Text(strings.comingUpPlaceholder, style: text.bodyLarge),
            ],
          ),
        ),
      ),
    );
  }
}
