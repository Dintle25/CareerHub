import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import '../models/auth_state.dart';
import '../providers/auth_notifier.dart';

class ApplyScreen extends HookConsumerWidget {
  final String jobId;

  const ApplyScreen({super.key, required this.jobId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // useMemoized, not a plain local variable: a plain local would create
    // a brand-new GlobalKey every rebuild, which would make Flutter think
    // this is a completely different FormBuilder each time and reset the
    // whole form. useMemoized keeps the same key across rebuilds.
    final formKey = useMemoized(() => GlobalKey<FormBuilderState>());

    // ref.read, not ref.watch: the logged-in user's email won't change
    // while this screen is open, so there's nothing here worth
    // subscribing to.
    final authState = ref.read(authProvider).value;
    final userEmail = authState is Authenticated ? authState.user.email : '';

    void submit() {
      final isValid = formKey.currentState!.saveAndValidate();
      if (!isValid) return;

      // ignore: unused_local_variable
      final values = formKey.currentState!.value;
      // NOTE: this screen validates and collects the form's values, per
      // this assignment's Part 7 scope - it doesn't yet call the real
      // applications API (that's the existing quick-apply flow, still
      // wired to POST /v1/applications). Wiring `values` into a real
      // submission is a natural next step, not part of this part.

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Application submitted!')),
      );
      Navigator.of(context).pop();
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Apply for this job')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: FormBuilder(
          key: formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FormBuilderTextField(
                name: 'full_name',
                decoration: const InputDecoration(
                  labelText: 'Full name',
                  border: OutlineInputBorder(),
                ),
                validator: FormBuilderValidators.compose([
                  FormBuilderValidators.required(),
                  FormBuilderValidators.minLength(2),
                ]),
              ),
              const SizedBox(height: 16),
              FormBuilderTextField(
                name: 'email',
                initialValue: userEmail,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  border: OutlineInputBorder(),
                ),
                validator: FormBuilderValidators.compose([
                  FormBuilderValidators.required(),
                  FormBuilderValidators.email(),
                ]),
              ),
              const SizedBox(height: 16),
              FormBuilderTextField(
                name: 'cover_letter',
                minLines: 5,
                maxLines: 8,
                decoration: const InputDecoration(
                  labelText: 'Cover letter',
                  border: OutlineInputBorder(),
                  alignLabelWithHint: true,
                ),
                validator: FormBuilderValidators.compose([
                  FormBuilderValidators.required(),
                  FormBuilderValidators.minLength(50),
                ]),
              ),
              const SizedBox(height: 16),
              FormBuilderTextField(
                name: 'years_experience',
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Years of experience',
                  border: OutlineInputBorder(),
                ),
                // Handles null/empty internally via tryParse returning
                // null, so it doesn't need required() before it in
                // compose() - though required() is still useful here to
                // give a clearer "this field is required" message before
                // falling through to the parsing check.
                validator: FormBuilderValidators.compose([
                  FormBuilderValidators.required(),
                  (value) {
                    final parsed = int.tryParse(value ?? '');
                    if (parsed == null || parsed < 0) {
                      return 'Enter a whole number of 0 or more.';
                    }
                    return null;
                  },
                ]),
              ),
              const SizedBox(height: 16),
              FormBuilderDateTimePicker(
                name: 'start_date',
                inputType: InputType.date,
                decoration: const InputDecoration(
                  labelText: 'Earliest start date',
                  border: OutlineInputBorder(),
                ),
                validator: FormBuilderValidators.compose([
                  FormBuilderValidators.required(),
                  (value) {
                    if (value == null) return null;
                    // Truncate both to midnight, so picking today counts
                    // as valid rather than failing on time-of-day alone.
                    final selectedDay = value.copyWith(
                      hour: 0,
                      minute: 0,
                      second: 0,
                      millisecond: 0,
                      microsecond: 0,
                    );
                    final today = DateTime.now().copyWith(
                      hour: 0,
                      minute: 0,
                      second: 0,
                      millisecond: 0,
                      microsecond: 0,
                    );
                    if (selectedDay.isBefore(today)) {
                      return 'Pick today or a future date.';
                    }
                    return null;
                  },
                ]),
              ),
              const SizedBox(height: 16),
              FormBuilderTextField(
                name: 'portfolio_url',
                keyboardType: TextInputType.url,
                decoration: const InputDecoration(
                  labelText: 'Portfolio URL (optional)',
                  border: OutlineInputBorder(),
                ),
                // No required() - handles the empty case itself, since
                // this field is optional. FormBuilderValidators.url()
                // alone would wrongly flag an empty field as an invalid
                // URL, so the empty check has to come first, inline.
                validator: (value) {
                  if (value == null || value.isEmpty) return null;
                  return FormBuilderValidators.url()(value);
                },
              ),
              const SizedBox(height: 16),
              FormBuilderCheckbox(
                name: 'terms',
                title: const Text(
                  'I confirm my application is accurate and complete.',
                ),
                validator: (value) {
                  if (value != true) {
                    return 'You must confirm before submitting.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: submit,
                child: const Text('Submit Application'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}