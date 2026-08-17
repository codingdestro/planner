import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_dimens.dart';

class TaskFormArgs {
  const TaskFormArgs({
    this.title,
    this.notes,
    this.dueDate,
  });

  final String? title;
  final String? notes;
  final DateTime? dueDate;
}

class TaskFormResult {
  const TaskFormResult({
    required this.title,
    this.notes,
    this.dueDate,
  });

  final String title;
  final String? notes;
  final DateTime? dueDate;
}

class TaskFormScreen extends StatefulWidget {
  const TaskFormScreen({super.key, this.args});

  final TaskFormArgs? args;

  @override
  State<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends State<TaskFormScreen> {
  late final TextEditingController _titleController;
  late final TextEditingController _notesController;
  DateTime? _dueDate;
  final _formKey = GlobalKey<FormState>();

  bool get _isEditing => widget.args?.title != null;

  @override
  void initState() {
    super.initState();
    final args = widget.args;
    _titleController = TextEditingController(text: args?.title ?? '');
    _notesController = TextEditingController(text: args?.notes ?? '');
    _dueDate = args?.dueDate;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Task' : 'New Task'),
        actions: [
          TextButton(
            onPressed: _save,
            child: const Text('Save'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppDimens.screenPadding),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _titleController,
                autofocus: !_isEditing,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Title',
                  hintText: 'What do you want to get done?',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Title is required';
                  }
                  return null;
                },
                onFieldSubmitted: (_) => _save(),
              ),
              const SizedBox(height: AppDimens.md),
              TextFormField(
                controller: _notesController,
                textCapitalization: TextCapitalization.sentences,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Notes',
                  hintText: 'Add optional details',
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: AppDimens.md),
              _DueDateField(
                dueDate: _dueDate,
                onChanged: (date) => setState(() => _dueDate = date),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _save() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    Navigator.of(context).pop(
      TaskFormResult(
        title: _titleController.text.trim(),
        notes: _notesController.text.trim().isEmpty
            ? null
            : _notesController.text.trim(),
        dueDate: _dueDate,
      ),
    );
  }
}

class _DueDateField extends StatelessWidget {
  const _DueDateField({
    required this.dueDate,
    required this.onChanged,
  });

  final DateTime? dueDate;
  final ValueChanged<DateTime?> onChanged;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return InkWell(
      borderRadius: BorderRadius.circular(AppDimens.buttonRadius),
      onTap: () async {
        final now = DateTime.now();
        final today = DateTime(now.year, now.month, now.day);
        final isEditingPastDue = dueDate != null && dueDate!.isBefore(today);
        final picked = await showDatePicker(
          context: context,
          initialDate: dueDate ?? today,
          firstDate: isEditingPastDue
              ? today.subtract(const Duration(days: 365))
              : today,
          lastDate: today.add(const Duration(days: 365 * 5)),
        );
        if (picked != null) {
          onChanged(picked);
        }
      },
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: 'Due date',
          suffixIcon: dueDate == null
              ? const Icon(Icons.calendar_today_outlined)
              : IconButton(
                  tooltip: 'Clear due date',
                  icon: const Icon(Icons.close),
                  onPressed: () => onChanged(null),
                ),
        ),
        child: Text(
          dueDate == null ? 'No due date' : DateFormat('EEE, MMM d, y').format(dueDate!),
          style: dueDate == null
              ? TextStyle(color: colorScheme.onSurface.withValues(alpha: 0.5))
              : null,
        ),
      ),
    );
  }
}
