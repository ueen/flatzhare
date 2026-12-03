import 'package:flutter/material.dart';

import '../../../core/widgets/content_width.dart';

/// Shared layout for the create/join forms: title, optional intro, fields, one big button.
class OnboardingForm extends StatelessWidget {
  const OnboardingForm({
    super.key,
    required this.formKey,
    required this.title,
    this.intro,
    required this.fields,
    required this.action,
    required this.busy,
    required this.onSubmit,
    this.enabled = true,
  });

  final GlobalKey<FormState> formKey;
  final String title;
  final String? intro;
  final List<Widget> fields;
  final String action;
  final bool busy;
  final VoidCallback onSubmit;

  /// False keeps the button disabled (without a spinner), e.g. while data loads.
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SafeArea(
        child: ContentWidth(
          child: Form(
            key: formKey,
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                if (intro case final intro?) ...[
                  Text(intro, style: Theme.of(context).textTheme.bodyLarge),
                  const SizedBox(height: 24),
                ],
                for (final field in fields) ...[
                  field,
                  const SizedBox(height: 16),
                ],
                const SizedBox(height: 8),
                FilledButton(
                  onPressed: busy || !enabled ? null : onSubmit,
                  child: busy
                      ? const SizedBox.square(
                          dimension: 22,
                          child: CircularProgressIndicator(strokeWidth: 2.5),
                        )
                      : Text(action),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

String? requiredText(String? value, String message) =>
    (value == null || value.trim().isEmpty) ? message : null;
