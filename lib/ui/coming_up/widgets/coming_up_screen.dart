import 'package:datebook/l10n/generated/app_localizations.dart';
import 'package:datebook/routing/routes.dart';
import 'package:datebook/ui/core/themes/app_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// Placeholder until spec 005.
class ComingUpScreen extends StatelessWidget {
  const ComingUpScreen({super.key, this.focus});

  final ComingUpFocus? focus;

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
