import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/bug_provider.dart';
import '../utils/constants.dart';
import '../utils/helpers.dart';

class AddBugScreen extends StatefulWidget {
  const AddBugScreen({super.key});

  @override
  State<AddBugScreen> createState() => _AddBugScreenState();
}

class _AddBugScreenState extends State<AddBugScreen> {
  final _formKey = GlobalKey<FormState>();

  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _reporterController = TextEditingController();
  final _assignedToController = TextEditingController();

  String _severity = BugSeverity.medium;
  String? _screenshotPath;
  bool _isSaving = false;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _reporterController.dispose();
    _assignedToController.dispose();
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

  Future<void> _saveBug() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      await context.read<BugProvider>().createBug(
            title: _titleController.text,
            description: _descriptionController.text,
            severity: _severity,
            reporter: _reporterController.text,
            assignedTo: _assignedToController.text.isEmpty
                ? null
                : _assignedToController.text,
            screenshotPath: _screenshotPath,
          );

      if (!mounted) return;

      Navigator.pop(context);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Bug created successfully'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Bug'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Title',
                ),
                validator: Helpers.validateTitle,
              ),

              const SizedBox(height: 16),

              TextFormField(
                controller: _descriptionController,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Description',
                ),
                validator: Helpers.validateDescription,
              ),

              const SizedBox(height: 16),

              DropdownButtonFormField<String>(
                value: _severity,
                decoration: const InputDecoration(
                  labelText: 'Severity',
                ),
                items: BugSeverity.values
                    .map(
                      (severity) => DropdownMenuItem(
                        value: severity,
                        child: Text(severity),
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

              TextFormField(
                controller: _reporterController,
                decoration: const InputDecoration(
                  labelText: 'Reporter',
                ),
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
                label: const Text('Choose Screenshot'),
              ),

              if (_screenshotPath != null) ...[
                const SizedBox(height: 8),
                Text(
                  _screenshotPath!,
                  style: const TextStyle(fontSize: 12),
                ),
              ],

              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _saveBug,
                  child: _isSaving
                      ? const CircularProgressIndicator()
                      : const Text('Create Bug'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}