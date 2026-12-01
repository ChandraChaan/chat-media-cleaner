import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/widgets.dart';
import '../../../core/l10n.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/app_backend.dart';
import '../domain/feedback.dart';
import 'backend_controller.dart';

extension FeedbackKindLabel on FeedbackKind {
  String label(AppLocalizations l10n) => switch (this) {
    FeedbackKind.idea => l10n.feedbackIdea,
    FeedbackKind.problem => l10n.feedbackProblem,
    FeedbackKind.praise => l10n.feedbackPraise,
  };

  IconData get icon => switch (this) {
    FeedbackKind.idea => Icons.lightbulb_outline,
    FeedbackKind.problem => Icons.bug_report_outlined,
    FeedbackKind.praise => Icons.favorite_outline,
  };
}

/// A short note to the developer. Only what is typed here is sent, with
/// the app's version and the phone's language.
class FeedbackScreen extends ConsumerStatefulWidget {
  const FeedbackScreen({super.key});

  @override
  ConsumerState<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends ConsumerState<FeedbackScreen> {
  final _text = TextEditingController();
  FeedbackKind _kind = FeedbackKind.idea;
  bool _sending = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final draft = FeedbackDraft(kind: _kind, text: _text.text);
    if (!draft.canSend) return;
    setState(() => _sending = true);
    final l10n = context.l10n;
    String message;
    var sent = false;
    try {
      await ref.read(backendControllerProvider.notifier).sendFeedback(draft);
      message = l10n.feedbackSent;
      sent = true;
    } on BackendOffline {
      message = l10n.feedbackOffline;
    } on BackendException {
      message = l10n.feedbackFailed;
    }
    if (!mounted) return;
    setState(() => _sending = false);
    showMessage(context, message);
    if (sent) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.feedbackTitle)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final kind in FeedbackKind.values)
                  ChoiceChip(
                    key: Key('feedback-${kind.name}'),
                    avatar: Icon(kind.icon, size: 18),
                    label: Text(kind.label(l10n)),
                    // The avatar already shows which kind; a tick on top
                    // of it would hide the icon.
                    showCheckmark: false,
                    selected: _kind == kind,
                    onSelected: (_) => setState(() => _kind = kind),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              key: const Key('feedback-text'),
              controller: _text,
              minLines: 5,
              maxLines: 12,
              maxLength: FeedbackDraft.maxLength,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: l10n.feedbackHint,
                alignLabelWithHint: true,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.feedbackDisclosure,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            // Listens to the field so the button wakes up with the first
            // letter, without rebuilding the whole screen per keystroke.
            ListenableBuilder(
              listenable: _text,
              builder: (context, _) => FilledButton.icon(
                key: const Key('feedback-send'),
                onPressed: _sending || _text.text.trim().isEmpty ? null : _send,
                icon: _sending
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.send),
                label: Text(l10n.feedbackSend),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
