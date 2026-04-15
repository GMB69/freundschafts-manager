import 'package:flutter/material.dart';
import '../models/friend.dart';
import '../services/database_service.dart';
import '../app_theme.dart';

class EditFriendScreen extends StatefulWidget {
  final Friend? friend; // null = neuer Freund, sonst bearbeiten
  const EditFriendScreen({super.key, this.friend});

  @override
  State<EditFriendScreen> createState() => _EditFriendScreenState();
}

class _EditFriendScreenState extends State<EditFriendScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameController;
  late TextEditingController _locationController;
  late TextEditingController _birthdayController;
  late TextEditingController _primaryChannelController;
  late TextEditingController _secondaryChannelController;
  late TextEditingController _webLinkController;
  late TextEditingController _webLinkLabelController;
  late TextEditingController _phoneController;
  late TextEditingController _emailController;
  late List<String> _tags;
  final TextEditingController _tagInputController = TextEditingController();
  late int _rhythmDays;
  late String _avatarColor;
  String _friendCategory = '';

  final List<String> _colorOptions = [
    'coral',
    'teal',
    'amber',
    'purple',
    'blue',
  ];

  final List<String> _colorLabels = [
    'Koralle',
    'Türkis',
    'Amber',
    'Lila',
    'Blau',
  ];

  final List<int> _rhythmOptions = [14, 21, 30, 60, 90, 180];
  final List<String> _rhythmLabels = [
    '2 Wochen',
    '3 Wochen',
    'Monatlich',
    '2 Monate',
    'Vierteljährlich',
    'Halbjährlich',
  ];

  @override
  void initState() {
    super.initState();
    final f = widget.friend;
    _nameController = TextEditingController(text: f?.name ?? '');
    _locationController = TextEditingController(text: f?.location ?? '');
    _birthdayController = TextEditingController(text: f?.birthday ?? '');
    _primaryChannelController = TextEditingController(
      text: f?.primaryChannel ?? 'Signal',
    );
    _secondaryChannelController = TextEditingController(
      text: f?.secondaryChannel ?? 'Anruf',
    );
    _webLinkController = TextEditingController(text: f?.webLink ?? '');
    _phoneController = TextEditingController(text: f?.phone ?? '');
    _emailController = TextEditingController(text: f?.email ?? '');
    _tags = List<String>.from(f?.tags ?? []);
    _webLinkLabelController = TextEditingController(
      text: f?.webLinkLabel ?? '',
    );
    _rhythmDays = f?.rhythmDays ?? 14;
    _avatarColor = f?.avatarColor ?? 'teal';
    _friendCategory = f?.friendCategory ?? '';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _locationController.dispose();
    _birthdayController.dispose();
    _primaryChannelController.dispose();
    _secondaryChannelController.dispose();
    _webLinkController.dispose();
    _webLinkLabelController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _tagInputController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isNew = widget.friend == null;

    return Scaffold(
      backgroundColor: AppTheme.greyLight,
      appBar: AppBar(
        title: Text(isNew ? 'Neuer Freund' : 'Bearbeiten'),
        actions: [
          if (!isNew)
            IconButton(
              icon: const Icon(Icons.delete_outline, color: AppTheme.redColor),
              onPressed: _confirmDelete,
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
          children: [
            _SectionHeader(title: 'Person'),
            _Card(
              children: [
                _Field(
                  controller: _nameController,
                  label: 'Name',
                  hint: 'z.B. Marcus A.',
                  required: true,
                ),
                _Field(
                  controller: _locationController,
                  label: 'Wohnort',
                  hint: 'z.B. Wien',
                ),
                _Field(
                  controller: _birthdayController,
                  label: 'Geburtstag',
                  hint: 'TT.MM – z.B. 03.04',
                ),
              ],
            ),

            _SectionHeader(title: 'Freundschaftskategorie'),
            _Card(
              children: [
                DropdownButtonFormField<String>(
                  value: _friendCategory.isEmpty ? null : _friendCategory,
                  decoration: const InputDecoration(
                    hintText: 'Kategorie auswählen (optional)',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                  items: [
                    const DropdownMenuItem(value: '', child: Text('– keine –')),
                    ...AppTheme.friendCategories.keys.map(
                      (cat) => DropdownMenuItem(
                        value: cat,
                        child: Row(
                          children: [
                            Container(
                              width: 12,
                              height: 12,
                              decoration: BoxDecoration(
                                color: AppTheme.categoryColor(cat),
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(cat),
                          ],
                        ),
                      ),
                    ),
                  ],
                  onChanged: (v) => setState(() => _friendCategory = v ?? ''),
                ),
              ],
            ),

            _SectionHeader(title: 'Avatar-Farbe'),
            _Card(
              children: [
                _ColorPicker(
                  selected: _avatarColor,
                  options: _colorOptions,
                  labels: _colorLabels,
                  onChanged: (v) => setState(() => _avatarColor = v),
                ),
              ],
            ),

            _SectionHeader(title: 'Kontakt-Rhythmus'),
            _Card(
              children: [
                _RhythmPicker(
                  selected: _rhythmDays,
                  options: _rhythmOptions,
                  labels: _rhythmLabels,
                  onChanged: (v) => setState(() => _rhythmDays = v),
                ),
              ],
            ),

            _SectionHeader(title: 'Kommunikations-Kanäle'),
            _Card(
              children: [
                _ChannelField(
                  controller: _primaryChannelController,
                  label: 'Hauptkanal',
                  hint: 'z.B. Signal, WhatsApp, Mail',
                ),
                _ChannelField(
                  controller: _secondaryChannelController,
                  label: 'Weiterer Kanal',
                  hint: 'z.B. Anruf, SMS, Treffen',
                ),
              ],
            ),
            _SectionHeader(title: 'Kontakt-Details'),
            _Card(
              children: [
                _Field(
                  controller: _phoneController,
                  label: 'Telefonnummer',
                  hint: 'z.B. +43 699 12345678',
                  keyboardType: TextInputType.phone,
                ),
                _Field(
                  controller: _emailController,
                  label: 'E-Mail',
                  hint: 'z.B. name@example.at',
                  keyboardType: TextInputType.emailAddress,
                ),
              ],
            ),
            _SectionHeader(title: 'Tags'),
            _Card(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _tagInputController,
                              decoration: const InputDecoration(
                                hintText: 'z.B. Schulfreund, Klettern...',
                                border: OutlineInputBorder(),
                                isDense: true,
                              ),
                              onSubmitted: (v) => _addTag(v),
                            ),
                          ),
                          const SizedBox(width: 8),
                          IconButton(
                            icon: const Icon(Icons.add, color: AppTheme.purple),
                            onPressed: () => _addTag(_tagInputController.text),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      StatefulBuilder(
                        builder: (context, setInnerState) => Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: _tags
                              .map(
                                (tag) => Chip(
                                  label: Text(
                                    tag,
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                  deleteIcon: const Icon(Icons.close, size: 14),
                                  onDeleted: () {
                                    setInnerState(() => _tags.remove(tag));
                                    setState(() {});
                                  },
                                  backgroundColor: AppTheme.purpleLight,
                                  labelStyle: const TextStyle(
                                    color: AppTheme.purpleDark,
                                  ),
                                  side: BorderSide.none,
                                ),
                              )
                              .toList(),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            _SectionHeader(title: 'Weblink (optional)'),
            _Card(
              children: [
                _Field(
                  controller: _webLinkController,
                  label: 'URL',
                  hint: 'z.B. thequiethours.at',
                  keyboardType: TextInputType.url,
                ),
                _Field(
                  controller: _webLinkLabelController,
                  label: 'Bezeichnung',
                  hint: 'z.B. Band-Website',
                ),
              ],
            ),

            const SizedBox(height: 24),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: AppTheme.purple,
                minimumSize: const Size.fromHeight(50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: _save,
              child: Text(
                isNew ? 'Freund hinzufügen' : 'Änderungen speichern',
                style: const TextStyle(fontSize: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _addTag(String tag) {
    final t = tag.trim();
    if (t.isEmpty || _tags.contains(t)) return;
    setState(() => _tags.add(t));
    _tagInputController.clear();
  }

  void _save() async {
    if (!_formKey.currentState!.validate()) return;

    final isNew = widget.friend == null;
    final friend = widget.friend ?? Friend();

    friend
      ..id = isNew
          ? DateTime.now().millisecondsSinceEpoch.toString()
          : friend.id
      ..name = _nameController.text.trim()
      ..initials = ''
      ..location = _locationController.text.trim()
      ..friendSince = ''
      ..birthday = _birthdayController.text.trim()
      ..rhythmDays = _rhythmDays
      ..primaryChannel = _primaryChannelController.text.trim()
      ..secondaryChannel = _secondaryChannelController.text.trim()
      ..avatarColor = _avatarColor
      ..friendCategory = _friendCategory
      ..webLink = _webLinkController.text.trim()
      ..webLinkLabel = _webLinkLabelController.text.trim()
      ..phone = _phoneController.text.trim()
      ..email = _emailController.text.trim()
      ..tags = _tags;

    if (isNew) {
      friend
        ..lastContact = null
        ..contactLog = []
        ..notes = [];
    }

    await DatabaseService.saveFriend(friend);
    if (mounted) Navigator.pop(context, true);
  }

  void _confirmDelete() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Freund löschen?'),
        content: Text(
          '${widget.friend!.name} und alle zugehörigen Daten werden unwiderruflich gelöscht.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Abbrechen'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppTheme.redColor),
            onPressed: () async {
              await DatabaseService.deleteFriend(widget.friend!.id);
              if (mounted) {
                Navigator.pop(context);
                Navigator.pop(context, 'deleted');
              }
            },
            child: const Text('Löschen'),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 8),
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w500,
          color: AppTheme.grey,
          letterSpacing: 0.6,
        ),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  final List<Widget> children;
  const _Card({required this.children});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
        child: Column(children: children),
      ),
    );
  }
}

class _Field extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String hint;
  final bool required;
  final int? maxLength;
  final TextInputType? keyboardType;
  final Function(String)? onChanged;

  const _Field({
    required this.controller,
    required this.label,
    required this.hint,
    this.required = false,
    this.maxLength,
    this.keyboardType,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: TextFormField(
        controller: controller,
        maxLength: maxLength,
        keyboardType: keyboardType,
        onChanged: onChanged,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          counterText: '',
          border: const OutlineInputBorder(),
          isDense: true,
        ),
        validator: required
            ? (v) => (v == null || v.trim().isEmpty)
                  ? '$label ist erforderlich'
                  : null
            : null,
      ),
    );
  }
}

class _ChannelField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String hint;

  const _ChannelField({
    required this.controller,
    required this.label,
    required this.hint,
  });

  final List<String> _suggestions = const [
    'Signal',
    'WhatsApp',
    'Anruf',
    'SMS',
    'Mail',
    'Treffen',
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextFormField(
            controller: controller,
            decoration: InputDecoration(
              labelText: label,
              hintText: hint,
              border: const OutlineInputBorder(),
              isDense: true,
            ),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            children: _suggestions
                .map(
                  (s) => GestureDetector(
                    onTap: () => controller.text = s,
                    child: Chip(
                      label: Text(s, style: const TextStyle(fontSize: 11)),
                      padding: EdgeInsets.zero,
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      backgroundColor: AppTheme.greyLight,
                      side: const BorderSide(
                        color: Color(0x26000000),
                        width: 0.5,
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }
}

class _ColorPicker extends StatelessWidget {
  final String selected;
  final List<String> options;
  final List<String> labels;
  final Function(String) onChanged;

  const _ColorPicker({
    required this.selected,
    required this.options,
    required this.labels,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(options.length, (i) {
          final isSelected = options[i] == selected;
          return GestureDetector(
            onTap: () => onChanged(options[i]),
            child: Column(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppTheme.avatarBackground(options[i]),
                    shape: BoxShape.circle,
                    border: isSelected
                        ? Border.all(
                            color: AppTheme.avatarForeground(options[i]),
                            width: 2.5,
                          )
                        : null,
                  ),
                  child: Center(
                    child: Text(
                      'A',
                      style: TextStyle(
                        fontWeight: FontWeight.w500,
                        color: AppTheme.avatarForeground(options[i]),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  labels[i],
                  style: const TextStyle(fontSize: 10, color: AppTheme.grey),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}

class _RhythmPicker extends StatelessWidget {
  final int selected;
  final List<int> options;
  final List<String> labels;
  final Function(int) onChanged;

  const _RhythmPicker({
    required this.selected,
    required this.options,
    required this.labels,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: List.generate(options.length, (i) {
          final isSelected = options[i] == selected;
          return GestureDetector(
            onTap: () => onChanged(options[i]),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected ? AppTheme.purpleLight : Colors.transparent,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: isSelected ? AppTheme.purple : const Color(0x26000000),
                  width: isSelected ? 1.5 : 0.5,
                ),
              ),
              child: Column(
                children: [
                  Text(
                    labels[i],
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: isSelected
                          ? FontWeight.w500
                          : FontWeight.normal,
                      color: isSelected ? AppTheme.purple : AppTheme.grey,
                    ),
                  ),
                  Text(
                    '${options[i]}d',
                    style: TextStyle(
                      fontSize: 10,
                      color: isSelected ? AppTheme.purpleDark : AppTheme.grey,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}
