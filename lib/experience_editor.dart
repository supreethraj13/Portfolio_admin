import 'package:flutter/material.dart';

class ExperienceDraft {
  ExperienceDraft({
    this.companyName = '',
    this.logoUrl = '',
    this.role = '',
    this.time = '',
    this.mode = '',
    this.about = '',
  });

  factory ExperienceDraft.fromMap(Map<dynamic, dynamic> data) {
    return ExperienceDraft(
      companyName: data['companyName']?.toString() ?? '',
      logoUrl: data['logoUrl']?.toString() ?? '',
      role: data['role']?.toString() ?? '',
      time: data['time']?.toString() ?? '',
      mode: data['mode']?.toString() ?? '',
      about: data['about']?.toString() ?? '',
    );
  }

  String companyName;
  String logoUrl;
  String role;
  String time;
  String mode;
  String about;

  Map<String, String> toMap() => {
    'companyName': companyName.trim(),
    if (logoUrl.trim().isNotEmpty) 'logoUrl': logoUrl.trim(),
    'role': role.trim(),
    'time': time.trim(),
    'mode': mode.trim(),
    'about': about.trim(),
  };
}

class ExperienceEditor extends StatelessWidget {
  const ExperienceEditor({
    required this.experiences,
    required this.onAdd,
    required this.onRemove,
    this.enabled = true,
    super.key,
  });

  final List<ExperienceDraft> experiences;
  final VoidCallback onAdd;
  final ValueChanged<ExperienceDraft> onRemove;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        Text('Experiences', style: textTheme.titleLarge),
        for (final experience in experiences)
          _ExperienceFields(
            key: ObjectKey(experience),
            experience: experience,
            onRemove: () => onRemove(experience),
            enabled: enabled,
          ),
        OutlinedButton.icon(
          onPressed: enabled ? onAdd : null,
          icon: const Icon(Icons.add),
          label: const Text('Add experience'),
        ),
      ],
    );
  }
}

class _ExperienceFields extends StatelessWidget {
  const _ExperienceFields({
    required this.experience,
    required this.onRemove,
    required this.enabled,
    super.key,
  });

  final ExperienceDraft experience;
  final VoidCallback onRemove;
  final bool enabled;

  Widget _field(
    String label,
    String initialValue,
    ValueChanged<String> onChanged, {
    bool required = false,
    int lines = 1,
  }) {
    return TextFormField(
      initialValue: initialValue,
      enabled: enabled,
      onChanged: onChanged,
      minLines: lines,
      maxLines: lines == 1 ? 1 : null,
      keyboardType: lines == 1 ? TextInputType.text : TextInputType.multiline,
      decoration: InputDecoration(
        labelText: label,
        alignLabelWithHint: lines > 1,
      ),
      validator: required
          ? (value) => (value?.trim().isEmpty ?? true) ? 'Required' : null
          : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: LayoutBuilder(
          builder: (context, constraints) {
            const gap = 12.0;
            final fieldWidth = constraints.maxWidth >= 520
                ? (constraints.maxWidth - gap) / 2
                : constraints.maxWidth;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: gap,
              children: [
                Wrap(
                  spacing: gap,
                  runSpacing: gap,
                  children: [
                    SizedBox(
                      width: fieldWidth,
                      child: _field(
                        'Company',
                        experience.companyName,
                        (value) => experience.companyName = value,
                        required: true,
                      ),
                    ),
                    SizedBox(
                      width: fieldWidth,
                      child: _field(
                        'Role',
                        experience.role,
                        (value) => experience.role = value,
                        required: true,
                      ),
                    ),
                    SizedBox(
                      width: fieldWidth,
                      child: _field(
                        'Dates',
                        experience.time,
                        (value) => experience.time = value,
                      ),
                    ),
                    SizedBox(
                      width: fieldWidth,
                      child: _field(
                        'Work mode',
                        experience.mode,
                        (value) => experience.mode = value,
                      ),
                    ),
                  ],
                ),
                _field(
                  'Description',
                  experience.about,
                  (value) => experience.about = value,
                  required: true,
                  lines: 4,
                ),
                _field(
                  'Company logo URL',
                  experience.logoUrl,
                  (value) => experience.logoUrl = value,
                ),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: TextButton.icon(
                    onPressed: enabled ? onRemove : null,
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('Remove experience'),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
