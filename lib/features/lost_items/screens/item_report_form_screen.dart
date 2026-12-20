import 'dart:io';

import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/item_categories.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../models/item_report_draft.dart';

class ItemReportFormScreen extends StatefulWidget {
  const ItemReportFormScreen({required this.reportType, super.key});

  final ItemReportType reportType;

  @override
  State<ItemReportFormScreen> createState() => _ItemReportFormScreenState();
}

class _ItemReportFormScreenState extends State<ItemReportFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _locationController = TextEditingController();
  final _detailsController = TextEditingController();
  final _imagePicker = ImagePicker();

  String? _selectedCategory;
  String _contactPreference = 'In-app messages only';
  DateTime _eventDate = DateTime.now();
  XFile? _photo;

  bool get _isLostReport => widget.reportType == ItemReportType.lost;

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    _detailsController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final now = DateTime.now();
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: _eventDate,
      firstDate: DateTime(now.year - 10),
      lastDate: now,
      helpText: _isLostReport ? 'Date lost' : 'Date found',
    );
    if (selectedDate != null && mounted) {
      setState(() => _eventDate = selectedDate);
    }
  }

  Future<void> _selectPhoto() async {
    try {
      final photo = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1600,
        maxHeight: 1600,
      );
      if (photo != null && mounted) {
        setState(() => _photo = photo);
      }
    } on PlatformException {
      if (mounted) {
        _showMessage(
          'Could not open your photo library. Check the app permissions and '
          'try again.',
        );
      }
    }
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final report = ItemReportDraft(
      type: widget.reportType,
      name: _nameController.text.trim(),
      category: _selectedCategory!,
      description: _descriptionController.text.trim(),
      eventDate: _eventDate,
      location: _locationController.text.trim(),
      contactPreference: _contactPreference,
      identifyingDetails: _detailsController.text.trim().isEmpty
          ? null
          : _detailsController.text.trim(),
      photoPath: _photo?.path,
      photoMimeType: _photo?.mimeType,
    );
    Navigator.of(context).pop(report);
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  String? _requiredText(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required.';
    }
    return null;
  }

  String? _validateName(String? value) {
    final name = value?.trim() ?? '';
    if (name.length < 2) {
      return 'Enter an item name with at least 2 characters.';
    }
    if (name.length > 80) {
      return 'Keep the item name under 80 characters.';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final reportLabel = widget.reportType.label.toLowerCase();

    return Scaffold(
      appBar: AppBar(
        title: Text('Report ${widget.reportType.label.toLowerCase()} item'),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: colorScheme.surface,
            border: Border(top: BorderSide(color: colorScheme.outlineVariant)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      PrimaryButton(
                        label: 'Submit $reportLabel report',
                        icon: Icons.cloud_upload_outlined,
                        expanded: true,
                        onPressed: _submit,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Nothing is uploaded or saved until you submit.',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.labelSmall
                            ?.copyWith(color: colorScheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
            children: [
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 640),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        _isLostReport
                            ? 'Help us recognize what you lost'
                            : 'Help its owner find it',
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Add a few helpful details. You can review everything '
                        'before leaving this screen.',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                          height: 1.45,
                        ),
                      ),
                      const SizedBox(height: 20),
                      const _SubmissionNotice(),
                      const SizedBox(height: 24),
                      Text(
                        'Item details',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _nameController,
                        textCapitalization: TextCapitalization.sentences,
                        textInputAction: TextInputAction.next,
                        maxLength: 80,
                        validator: _validateName,
                        decoration: const InputDecoration(
                          labelText: 'Item name',
                          hintText: 'For example, blue water bottle',
                          prefixIcon: Icon(Icons.inventory_2_outlined),
                        ),
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: _selectedCategory,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Category',
                          prefixIcon: Icon(Icons.category_outlined),
                        ),
                        hint: const Text('Choose a category'),
                        items: ItemCategories.all
                            .map(
                              (category) => DropdownMenuItem(
                                value: category,
                                child: Text(category),
                              ),
                            )
                            .toList(),
                        validator: (value) =>
                            value == null ? 'Choose an item category.' : null,
                        onChanged: (value) {
                          setState(() => _selectedCategory = value);
                        },
                      ),
                      const SizedBox(height: 16),
                      _DateField(
                        label: _isLostReport ? 'Date lost' : 'Date found',
                        value: MaterialLocalizations.of(context)
                            .formatMediumDate(_eventDate),
                        onTap: _selectDate,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _locationController,
                        textCapitalization: TextCapitalization.sentences,
                        textInputAction: TextInputAction.next,
                        maxLength: 120,
                        validator: (value) =>
                            _requiredText(value, 'Campus location'),
                        decoration: InputDecoration(
                          labelText: _isLostReport
                              ? 'Where did you lose it?'
                              : 'Where did you find it?',
                          hintText: 'Building, room, or campus area',
                          prefixIcon: const Icon(Icons.location_on_outlined),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _descriptionController,
                        textCapitalization: TextCapitalization.sentences,
                        minLines: 3,
                        maxLines: 5,
                        maxLength: 500,
                        validator: (value) =>
                            _requiredText(value, 'Description'),
                        decoration: const InputDecoration(
                          labelText: 'Description',
                          hintText: 'Describe its color, brand, or other visible details',
                          alignLabelWithHint: true,
                          prefixIcon: Padding(
                            padding: EdgeInsets.only(bottom: 48),
                            child: Icon(Icons.notes_rounded),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _detailsController,
                        textCapitalization: TextCapitalization.sentences,
                        minLines: 2,
                        maxLines: 4,
                        maxLength: 300,
                        decoration: InputDecoration(
                          labelText: _isLostReport
                              ? 'Private identifying details (optional)'
                              : 'Additional information (optional)',
                          hintText: _isLostReport
                              ? 'Details only the owner would know'
                              : 'Safe details that may help identify the owner',
                          alignLabelWithHint: true,
                          prefixIcon: const Padding(
                            padding: EdgeInsets.only(bottom: 24),
                            child: Icon(Icons.lock_outline_rounded),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      _PhotoPicker(
                        photo: _photo,
                        onPick: _selectPhoto,
                        onRemove: () => setState(() => _photo = null),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        'Contact preference',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<String>(
                        initialValue: _contactPreference,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          prefixIcon: Icon(Icons.chat_bubble_outline_rounded),
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: 'In-app messages only',
                            child: Text('In-app messages only'),
                          ),
                          DropdownMenuItem(
                            value: 'University email',
                            child: Text('University email'),
                          ),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            setState(() => _contactPreference = value);
                          }
                        },
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'This preference does not share your email address or '
                        'phone number in the session preview.',
                        style: Theme.of(context).textTheme.bodySmall
                            ?.copyWith(color: colorScheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SubmissionNotice extends StatelessWidget {
  const _SubmissionNotice();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colorScheme.tertiaryContainer,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.info_outline_rounded,
            color: colorScheme.onTertiaryContainer,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Submitting saves the public item details and your private '
              'report details to Firebase.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: colorScheme.onTertiaryContainer,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DateField extends StatelessWidget {
  const _DateField({
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '$label, $value',
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: const Icon(Icons.calendar_today_outlined),
          suffixIcon: const Icon(Icons.arrow_drop_down_rounded),
        ),
        child: InkWell(onTap: onTap, child: Text(value)),
      ),
    );
  }
}

class _PhotoPicker extends StatelessWidget {
  const _PhotoPicker({
    required this.photo,
    required this.onPick,
    required this.onRemove,
  });

  final XFile? photo;
  final VoidCallback onPick;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    if (photo == null) {
      return OutlinedButton.icon(
        onPressed: onPick,
        icon: const Icon(Icons.add_photo_alternate_outlined),
        label: const Text('Add a photo (optional)'),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.file(
                File(photo!.path),
                width: 72,
                height: 72,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return ColoredBox(
                    color: colorScheme.surfaceContainerHighest,
                    child: const SizedBox.square(
                      dimension: 72,
                      child: Icon(Icons.broken_image_outlined),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Photo selected',
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ),
            IconButton(
              tooltip: 'Remove photo',
              onPressed: onRemove,
              icon: const Icon(Icons.close_rounded),
            ),
          ],
        ),
      ),
    );
  }
}
