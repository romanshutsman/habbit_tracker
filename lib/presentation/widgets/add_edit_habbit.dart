import 'package:flex_color_picker/flex_color_picker.dart';
import 'package:flutter/material.dart';
import 'package:habbit_tracker/core/core.dart';

import '../../domain/models/model.dart';

class AddEditHabbit extends StatefulWidget {
  const AddEditHabbit({super.key, this.habbit, required this.saveHabbit});

  final Habbit? habbit;
  final void Function(Habbit habbit) saveHabbit;

  @override
  State<AddEditHabbit> createState() => _AddEditHabbitState();
}

class _AddEditHabbitState extends State<AddEditHabbit> {
  final _formKey = GlobalKey<FormState>();
  var _habbitTitleController = TextEditingController();
  var _habbitDescriptionController = TextEditingController();
  var _habbbitColor = AppConstants.defaultColor;
  DateTime? _remindAt;
  bool _validateOnSaveAttempt = false;

  bool get isCompleted => widget.habbit?.isCompleted ?? false;

  bool get _fieldsEnabled => !isCompleted;

  @override
  void initState() {
    super.initState();
    if (widget.habbit?.name != null) {
      _habbitTitleController = TextEditingController(text: widget.habbit?.name);
    }

    if (widget.habbit?.description != null) {
      _habbitDescriptionController = TextEditingController(
        text: widget.habbit?.description,
      );
    }

    if (widget.habbit?.color != null) {
      _habbbitColor = widget.habbit!.color;
    }
    if (widget.habbit?.remindAt != null) {
      _remindAt = widget.habbit?.remindAt;
    }
  }

  @override
  void dispose() {
    _habbitTitleController.dispose();
    _habbitDescriptionController.dispose();
    super.dispose();
  }

  void saveHabbit() {
    setState(() => _validateOnSaveAttempt = true);
    final form = _formKey.currentState;
    if (form == null || !form.validate()) {
      return;
    }
    form.save();
    final habbit = updatedHabbit();
    Navigator.pop(context);
    widget.saveHabbit(habbit);
  }

  Habbit updatedHabbit() {
    final id = widget.habbit?.id ?? getId();
    final name = _habbitTitleController.text.trim();
    final description = _habbitDescriptionController.text.trim();

    return Habbit(
      id: id,
      name: name,
      description: description,
      color: _habbbitColor,
      remindAt: _remindAt!,
      isCompleted: isCompleted,
    );
  }

  static const _buttonMinHeight = 48.0;

  Future<void> _pickColor() async {
    var selectedColor = _habbbitColor;
    final ok = await ColorPicker(
      color: Color(_habbbitColor),
      onColorChanged: (c) => selectedColor = c.toARGB32(),
      pickersEnabled: const {ColorPickerType.accent: false},
    ).showPickerDialog(context);
    if (ok == true) {
      setState(() => _habbbitColor = selectedColor);
    }
  }

  DateTime _reminderDateTimeAt(TimeOfDay time) {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day, time.hour, time.minute);
  }

  Future<void> _pickRemindTime(FormFieldState<DateTime?> field) async {
    final current = field.value;
    final picked = await showTimePicker(
      context: context,
      initialTime: current != null
          ? TimeOfDay(hour: current.hour, minute: current.minute)
          : TimeOfDay.now(),
    );
    if (picked == null) return;

    field.didChange(_reminderDateTimeAt(picked));
  }

  Widget _buildBottomActions(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Material(
      color: colorScheme.surface,
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Divider(height: 1, color: colorScheme.outlineVariant),
            Padding(
              padding: const EdgeInsets.fromLTRB(0, 12, 0, 0),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(_buttonMinHeight),
                      ),
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(_buttonMinHeight),
                      ),
                      onPressed: isCompleted ? null : saveHabbit,
                      child: const Text('Save'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Form(
                key: _formKey,
                autovalidateMode: _validateOnSaveAttempt
                    ? AutovalidateMode.always
                    : AutovalidateMode.onUserInteraction,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      isCompleted
                          ? 'Habbit (completed)'
                          : widget.habbit == null
                          ? 'New Habbit'
                          : 'Edit Habbit',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _habbitTitleController,
                      enabled: _fieldsEnabled,
                      validator: (value) => Validators.validateTextField(
                        ValidationType.requiredNameField,
                        value,
                      ),
                      maxLength: ValidatingConstants.maxTitleLength,
                      decoration: const InputDecoration(
                        labelText: 'Habbit Title',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _habbitDescriptionController,
                      enabled: _fieldsEnabled,
                      maxLength: ValidatingConstants.maxDescriptionLength,
                      validator: (value) => Validators.validateTextField(
                        ValidationType.requiredDescriptionField,
                        value,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Habbit Description',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 16),
                    FormField<DateTime?>(
                      enabled: _fieldsEnabled,
                      initialValue: _remindAt,
                      validator: (value) => Validators.validateTimeField(
                        ValidationType.reminderTimeField,
                        value,
                      ),
                      onSaved: (value) => _remindAt = value,
                      builder: (field) {
                        return InkWell(
                          onTap: _fieldsEnabled
                              ? () => _pickRemindTime(field)
                              : null,
                          child: InputDecorator(
                            decoration: InputDecoration(
                              enabled: _fieldsEnabled,
                              labelText: 'Reminder Time',
                              border: const OutlineInputBorder(),
                              errorText: field.errorText,
                              suffixIcon: IconButton(
                                icon: const Icon(Icons.alarm, size: 25),
                                onPressed: _fieldsEnabled
                                    ? () => _pickRemindTime(field)
                                    : null,
                              ),
                            ),
                            child: Text(
                              field.value != null
                                  ? TimeFormatter.formatTime(field.value!)
                                  : 'Please select a reminder time',
                              style: TextStyle(
                                color: field.value != null
                                    ? null
                                    : Theme.of(context).hintColor,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 16),
                    ListTile(
                      enabled: _fieldsEnabled,
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Color'),
                      trailing: CircleAvatar(
                        backgroundColor: Color(_habbbitColor),
                      ),
                      onTap: _fieldsEnabled ? _pickColor : null,
                    ),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            ),
          ),
          _buildBottomActions(context),
        ],
      ),
    );
  }
}
