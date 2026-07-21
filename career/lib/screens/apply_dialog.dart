import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/api_result.dart';
import '../providers/applications_notifier.dart';

// Collects the fields the API needs to submit an application, then calls
// ApplicationsNotifier.apply(). Shown via showDialog from JobDetailScreen.
class ApplyDialog extends ConsumerStatefulWidget {
  final String jobId;

  const ApplyDialog({super.key, required this.jobId});

  @override
  ConsumerState<ApplyDialog> createState() => _ApplyDialogState();
}

class _ApplyDialogState extends ConsumerState<ApplyDialog> {
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _yearsController = TextEditingController();
  final _coverLetterController = TextEditingController();
  final _linkedInController = TextEditingController();
  final _noticePeriodController = TextEditingController(text: '0');

  bool _availableImmediately = false;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _yearsController.dispose();
    _coverLetterController.dispose();
    _linkedInController.dispose();
    _noticePeriodController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    final result = await ref
        .read(applicationsProvider.notifier)
        .apply(
          jobId: widget.jobId,
          fullName: _fullNameController.text.trim(),
          email: _emailController.text.trim(),
          phone: _phoneController.text.trim().isEmpty
              ? null
              : _phoneController.text.trim(),
          yearsOfExperience: int.tryParse(_yearsController.text.trim()) ?? 0,
          coverLetter: _coverLetterController.text.trim(),
          linkedInUrl: _linkedInController.text.trim().isEmpty
              ? null
              : _linkedInController.text.trim(),
          availableImmediately: _availableImmediately,
          noticePeriodWeeks:
              int.tryParse(_noticePeriodController.text.trim()) ?? 0,
        );

    if (!mounted) return;

    // Captured before popping: once the dialog closes, its own context is
    // no longer safe to use to look up ScaffoldMessenger.
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();

    switch (result) {
      case Success():
        messenger.showSnackBar(
          const SnackBar(content: Text('Application submitted!')),
        );
      case Failure(:final message):
        messenger.showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Apply for this job'),
      content: SizedBox(
        width: 400,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _fullNameController,
                  decoration: const InputDecoration(labelText: 'Full name'),
                  validator: (value) => (value == null || value.trim().isEmpty)
                      ? 'Required'
                      : null,
                ),
                TextFormField(
                  controller: _emailController,
                  decoration: const InputDecoration(labelText: 'Email'),
                  keyboardType: TextInputType.emailAddress,
                  validator: (value) => (value == null || value.trim().isEmpty)
                      ? 'Required'
                      : null,
                ),
                TextFormField(
                  controller: _phoneController,
                  decoration: const InputDecoration(
                    labelText: 'Phone (optional)',
                  ),
                  keyboardType: TextInputType.phone,
                ),
                TextFormField(
                  controller: _yearsController,
                  decoration: const InputDecoration(
                    labelText: 'Years of experience',
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) => (value == null || value.trim().isEmpty)
                      ? 'Required'
                      : null,
                ),
                TextFormField(
                  controller: _coverLetterController,
                  decoration: const InputDecoration(labelText: 'Cover letter'),
                  maxLines: 3,
                  validator: (value) => (value == null || value.trim().isEmpty)
                      ? 'Required'
                      : null,
                ),
                TextFormField(
                  controller: _linkedInController,
                  decoration: const InputDecoration(
                    labelText: 'LinkedIn URL (optional)',
                  ),
                ),
                TextFormField(
                  controller: _noticePeriodController,
                  decoration: const InputDecoration(
                    labelText: 'Notice period (weeks)',
                  ),
                  keyboardType: TextInputType.number,
                ),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _availableImmediately,
                  onChanged: (value) =>
                      setState(() => _availableImmediately = value ?? false),
                  title: const Text('Available immediately'),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSubmitting ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _isSubmitting ? null : _submit,
          child: _isSubmitting
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Submit'),
        ),
      ],
    );
  }
}
