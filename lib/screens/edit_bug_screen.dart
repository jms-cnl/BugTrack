import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/bug.dart';
import '../providers/bug_provider.dart';
import '../utils/constants.dart';
import '../utils/helpers.dart';

class EditBugScreen extends StatefulWidget {
  const EditBugScreen({
    super.key,
    required this.bug,
  });

  final Bug bug;

  @override
  State<EditBugScreen> createState() => _EditBugScreenState();
}

class _EditBugScreenState extends State<EditBugScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _reporterController;
  late final TextEditingController _assignedToController;
  late final TextEditingController _resolutionController;

  late String _severity;
  late String _status;

  String? _screenshotPath;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();

    _titleController =
        TextEditingController(text: widget.bug.title);

    _descriptionController =
        TextEditingController(text: widget.bug.description);

    _reporterController =
        TextEditingController(text: widget.bug.reporter);

    _assignedToController =
        TextEditingController(text: widget.bug.assignedTo ?? '');

    _resolutionController =
        TextEditingController(text: widget.bug.resolutionNotes ?? '');

    _severity = widget.bug.severity;
    _status = widget.bug.status;
    _screenshotPath = widget.bug.screenshotPath;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _reporterController.dispose();
    _assignedToController.dispose();
    _resolutionController.dispose();
    super.dispose();
  }

  Future<void> _pickScreenshot() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
    );

    if (result != null &&
        result.files.isNotEmpty &&
        result.files.first.path != null) {
      setState(() {
        _screenshotPath = result.files.first.path!;
      });
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      final updatedBug = widget.bug.copyWith(
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        severity: _severity,
        status: _status,
        reporter: _reporterController.text.trim(),
        assignedTo: _assignedToController.text.trim().isEmpty
            ? null
            : _assignedToController.text.trim(),
        resolutionNotes:
            _resolutionController.text.trim().isEmpty
                ? null
                : _resolutionController.text.trim(),
        screenshotPath: _screenshotPath,
      );

      await context.read<BugProvider>().updateBug(
            updatedBug,
            previousBug: widget.bug,
          );

      if (!mounted) return;

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
        ),
      );
    }

    if (mounted) {
      setState(() {
        _isSaving = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Edit ${widget.bug.bugId}'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _titleController,
                decoration:
                    const InputDecoration(labelText: 'Title'),
                validator: Helpers.validateTitle,
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _descriptionController,
                maxLines: 4,
                decoration:
                    const InputDecoration(labelText: 'Description'),
                validator: Helpers.validateDescription,
              ),
              const SizedBox(height: 16),

              DropdownButtonFormField<String>(
                value: _severity,
                decoration:
                    const InputDecoration(labelText: 'Severity'),
                items: BugSeverity.values
                    .map(
                      (e) => DropdownMenuItem(
                        value: e,
                        child: Text(e),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _severity = value;
                    });
                  }
                },
              ),
              const SizedBox(height: 16),

              DropdownButtonFormField<String>(
                value: _status,
                decoration:
                    const InputDecoration(labelText: 'Status'),
                items: BugStatus.values
                    .map(
                      (e) => DropdownMenuItem(
                        value: e,
                        child: Text(e),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _status = value;
                    });
                  }
                },
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _reporterController,
                decoration:
                    const InputDecoration(labelText: 'Reporter'),
                validator: Helpers.validateReporter,
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _assignedToController,
                decoration: const InputDecoration(
                  labelText: 'Assigned Developer',
                ),
                validator: Helpers.validateAssignedTo,
              ),

              const SizedBox(height: 16),

              OutlinedButton.icon(
                onPressed: _pickScreenshot,
                icon: const Icon(Icons.image),
                label: const Text('Replace Screenshot'),
              ),

              if (_screenshotPath != null) ...[
                const SizedBox(height: 8),
                Text(
                  _screenshotPath!,
                  style: const TextStyle(fontSize: 12),
                ),
              ],

              if (Helpers.requiresResolutionNotes(_status))
                Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: TextFormField(
                    controller: _resolutionController,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Resolution Notes',
                    ),
                    validator: (value) =>
                        Helpers.validateResolutionNotes(
                      status: _status,
                      notes: value,
                    ),
                  ),
                ),

              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _save,
                  child: const Text('Save Changes'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}