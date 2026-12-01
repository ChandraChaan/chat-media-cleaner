import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/theme.dart';
import '../features/access/presentation/access_screen.dart';
import '../features/access/presentation/storage_access_controller.dart';
import '../features/backend/domain/remote_config.dart';
import '../features/backend/presentation/backend_controller.dart';
import '../features/backend/presentation/update_required_screen.dart';
import '../features/home/presentation/home_shell.dart';
import '../features/settings/presentation/settings_controller.dart';
import '../l10n/app_localizations.dart';
import 'widgets.dart';

class ChatMediaCleanerApp extends StatelessWidget {
  const ChatMediaCleanerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const HomeGate(),
    );
  }
}

/// Shows the folder explainer until a folder was chosen or all-files
/// access was given, then the app's two tabs. A build the developer has
/// retired (docs/ADMIN.md) only shows the way to the update.
class HomeGate extends ConsumerWidget {
  const HomeGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsControllerProvider);
    // With all-files access the app is useful as a file manager even
    // before a chat folder is found.
    final allFiles = ref.watch(allFilesAccessControllerProvider).value ?? false;
    final mustUpdate = ref.watch(
      backendControllerProvider.select(
        (s) => s.value?.update == UpdateState.required,
      ),
    );
    if (mustUpdate) return const UpdateRequiredScreen();
    return switch (settings) {
      AsyncData(:final value) when value.sources.isEmpty && !allFiles =>
        const AccessScreen(),
      AsyncData() => const HomeShell(),
      AsyncError() => Scaffold(
        body: ErrorPanel(
          onRetry: () => ref.invalidate(settingsControllerProvider),
        ),
      ),
      _ => const Scaffold(body: Center(child: CircularProgressIndicator())),
    };
  }
}
