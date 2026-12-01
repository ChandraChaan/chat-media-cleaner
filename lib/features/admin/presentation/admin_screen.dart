import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../app/widgets.dart';
import '../../../core/l10n.dart';
import '../domain/admin_backend.dart';
import 'admin_config_tab.dart';
import 'admin_controller.dart';
import 'admin_feedback_tab.dart';
import 'admin_overview_tab.dart';

/// The owner's console: how many installs there are, what users wrote,
/// and the remote settings.
///
/// Opened by tapping the version in Settings seven times. Hiding the way
/// in is a convenience, not the control: everything below is readable and
/// writable only for an account that firestore.rules accepts as an admin
/// (the `admin` claim, or a record in `admins/`), which no app can grant.
class AdminScreen extends ConsumerWidget {
  const AdminScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final gate = ref.watch(adminGateControllerProvider);
    return switch (gate) {
      AsyncData(value: AdminAllowed()) => const _Dashboard(),
      AsyncData(:final value) => Scaffold(
        appBar: AppBar(title: Text(l10n.adminTitle)),
        body: SafeArea(
          child: switch (value) {
            AdminUnavailable() => _Message(
              icon: Icons.cloud_off_outlined,
              title: l10n.adminTitle,
              body: l10n.adminUnavailable,
            ),
            AdminSignedOut() => const _SignIn(),
            AdminNotAllowed(:final session) => _NotAllowed(session),
            AdminAllowed() => const SizedBox.shrink(),
          },
        ),
      ),
      AsyncError() => Scaffold(
        appBar: AppBar(title: Text(l10n.adminTitle)),
        body: ErrorPanel(
          onRetry: () => ref.invalidate(adminGateControllerProvider),
        ),
      ),
      _ => Scaffold(
        appBar: AppBar(title: Text(l10n.adminTitle)),
        body: const Center(child: CircularProgressIndicator()),
      ),
    };
  }
}

class _Message extends StatelessWidget {
  const _Message({
    required this.icon,
    required this.title,
    required this.body,
    this.children = const [],
  });

  final IconData icon;
  final String title;
  final String body;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // Scrolls, so the fields below stay usable with the keyboard open and
    // with large text.
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 64, color: theme.colorScheme.primary),
            const SizedBox(height: 16),
            Text(
              title,
              style: theme.textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              body,
              style: theme.textTheme.bodyLarge,
              textAlign: TextAlign.center,
            ),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _SignIn extends ConsumerWidget {
  const _SignIn();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return _Message(
      icon: Icons.admin_panel_settings_outlined,
      title: l10n.adminTitle,
      body: l10n.adminSignInBody,
      children: [
        const SizedBox(height: 24),
        FilledButton.icon(
          key: const Key('admin-sign-in'),
          onPressed: () =>
              ref.read(adminGateControllerProvider.notifier).signIn(),
          icon: const Icon(Icons.login),
          label: Text(l10n.adminSignIn),
        ),
        if (ref.watch(adminBackendProvider).offersTestSignIn)
          const _TestSignIn(),
      ],
    );
  }
}

/// Debug builds on the local emulators only: a test account made in the
/// Auth emulator signs in with an email and password.
class _TestSignIn extends ConsumerStatefulWidget {
  const _TestSignIn();

  @override
  ConsumerState<_TestSignIn> createState() => _TestSignInState();
}

class _TestSignInState extends ConsumerState<_TestSignIn> {
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: 32),
        Text(
          l10n.adminTestSignInTitle,
          style: Theme.of(context).textTheme.titleSmall,
        ),
        const SizedBox(height: 8),
        TextField(
          key: const Key('admin-test-email'),
          controller: _email,
          keyboardType: TextInputType.emailAddress,
          autocorrect: false,
          decoration: InputDecoration(labelText: l10n.adminEmail),
        ),
        TextField(
          key: const Key('admin-test-password'),
          controller: _password,
          obscureText: true,
          decoration: InputDecoration(labelText: l10n.adminPassword),
        ),
        const SizedBox(height: 12),
        OutlinedButton(
          key: const Key('admin-test-sign-in'),
          onPressed: () => ref
              .read(adminGateControllerProvider.notifier)
              .signInForTesting(_email.text.trim(), _password.text),
          child: Text(l10n.adminTestSignIn),
        ),
      ],
    );
  }
}

class _NotAllowed extends ConsumerWidget {
  const _NotAllowed(this.session);

  final AdminSession session;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final controller = ref.read(adminGateControllerProvider.notifier);
    final email = session.email;
    return _Message(
      icon: Icons.lock_outline,
      title: l10n.adminNotAllowedTitle,
      body: l10n.adminNotAllowedBody,
      children: [
        const SizedBox(height: 16),
        if (email != null) SelectableText(email, textAlign: TextAlign.center),
        SelectableText(
          l10n.adminAccountId(session.uid),
          key: const Key('admin-uid'),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),
        Wrap(
          spacing: 12,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: [
            OutlinedButton(
              key: const Key('admin-sign-out'),
              onPressed: controller.signOut,
              child: Text(l10n.adminSignOut),
            ),
            FilledButton(
              key: const Key('admin-check-again'),
              onPressed: controller.checkAgain,
              child: Text(l10n.adminCheckAgain),
            ),
          ],
        ),
      ],
    );
  }
}

class _Dashboard extends ConsumerWidget {
  const _Dashboard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.adminTitle),
          actions: [
            IconButton(
              tooltip: l10n.adminSignOut,
              onPressed: () =>
                  ref.read(adminGateControllerProvider.notifier).signOut(),
              icon: const Icon(Icons.logout),
            ),
          ],
          bottom: TabBar(
            tabs: [
              Tab(
                key: const Key('admin-tab-overview'),
                text: l10n.adminTabOverview,
              ),
              Tab(
                key: const Key('admin-tab-feedback'),
                text: l10n.adminTabFeedback,
              ),
              Tab(key: const Key('admin-tab-app'), text: l10n.adminTabApp),
            ],
          ),
        ),
        body: const SafeArea(
          child: TabBarView(
            children: [
              AdminOverviewTab(),
              AdminFeedbackTab(),
              AdminConfigTab(),
            ],
          ),
        ),
      ),
    );
  }
}
