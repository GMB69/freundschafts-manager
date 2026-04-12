import 'package:flutter/material.dart';
import 'package:flutter_contacts/flutter_contacts.dart';
import '../models/friend.dart';
import '../services/database_service.dart';
import '../app_theme.dart';

class ImportContactsScreen extends StatefulWidget {
  const ImportContactsScreen({super.key});

  @override
  State<ImportContactsScreen> createState() => _ImportContactsScreenState();
}

class _ImportContactsScreenState extends State<ImportContactsScreen> {
  List<Contact> _contacts = [];
  final Set<String> _selected = {};
  bool _loading = true;
  bool _permissionDenied = false;
  String _search = '';

  @override
  void initState() {
    super.initState();
    _loadContacts();
  }

  Future<void> _loadContacts() async {
    final status = await FlutterContacts.permissions.request(
      PermissionType.read,
    );
    final granted =
        status == PermissionStatus.granted ||
        status == PermissionStatus.limited;
    if (!granted) {
      setState(() {
        _permissionDenied = true;
        _loading = false;
      });
      return;
    }
    final contacts = await FlutterContacts.getAll(
      properties: {ContactProperty.phone, ContactProperty.email},
    );
    contacts.sort(
      (a, b) => (a.displayName ?? '').compareTo(b.displayName ?? ''),
    );
    setState(() {
      _contacts = contacts;
      _loading = false;
    });
  }

  List<Contact> get _filtered {
    if (_search.isEmpty) return _contacts;
    return _contacts
        .where(
          (c) => (c.displayName ?? '').toLowerCase().contains(
            _search.toLowerCase(),
          ),
        )
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.greyLight,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Kontakte importieren'),
            Text(
              '${_selected.length} ausgewählt',
              style: const TextStyle(fontSize: 12, color: AppTheme.grey),
            ),
          ],
        ),
        actions: [
          if (_selected.isNotEmpty)
            TextButton(
              onPressed: _importSelected,
              child: const Text(
                'Importieren',
                style: TextStyle(
                  color: AppTheme.purple,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
        ],
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: AppTheme.purple),
            )
          : _permissionDenied
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.contacts_outlined,
                      size: 48,
                      color: AppTheme.grey,
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Zugriff auf Kontakte wurde verweigert.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppTheme.grey),
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppTheme.purple,
                      ),
                      onPressed: _loadContacts,
                      child: const Text('Erneut versuchen'),
                    ),
                  ],
                ),
              ),
            )
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: TextField(
                    decoration: const InputDecoration(
                      hintText: 'Kontakt suchen...',
                      prefixIcon: Icon(Icons.search),
                      border: OutlineInputBorder(),
                      isDense: true,
                      filled: true,
                      fillColor: Colors.white,
                    ),
                    onChanged: (v) => setState(() => _search = v),
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 80),
                    itemCount: _filtered.length,
                    itemBuilder: (context, index) {
                      final contact = _filtered[index];
                      final contactId = contact.id ?? '';
                      final isSelected = _selected.contains(contactId);
                      final displayName = (contact.displayName ?? '').trim();
                      final phone = contact.phones.isNotEmpty
                          ? contact.phones.first.number
                          : '';
                      final email = contact.emails.isNotEmpty
                          ? contact.emails.first.address
                          : '';

                      return Card(
                        child: InkWell(
                          onTap: () {
                            if (contactId.isEmpty) return;
                            setState(() {
                              if (isSelected) {
                                _selected.remove(contactId);
                              } else {
                                _selected.add(contactId);
                              }
                            });
                          },
                          borderRadius: BorderRadius.circular(12),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? AppTheme.purpleLight
                                        : AppTheme.greyLight,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Center(
                                    child: isSelected
                                        ? const Icon(
                                            Icons.check,
                                            color: AppTheme.purple,
                                            size: 20,
                                          )
                                        : Text(
                                            displayName.isNotEmpty
                                                ? displayName[0].toUpperCase()
                                                : '?',
                                            style: const TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w500,
                                              color: AppTheme.grey,
                                            ),
                                          ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        displayName.isNotEmpty
                                            ? displayName
                                            : '(kein Name)',
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w500,
                                          color: isSelected
                                              ? AppTheme.purple
                                              : const Color(0xFF2C2C2A),
                                        ),
                                      ),
                                      if (phone.isNotEmpty)
                                        Text(
                                          phone,
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: AppTheme.grey,
                                          ),
                                        ),
                                      if (email.isNotEmpty)
                                        Text(
                                          email,
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: AppTheme.grey,
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }

  Future<void> _importSelected() async {
    final toImport = _contacts
        .where((c) => _selected.contains(c.id ?? ''))
        .toList();

    for (final contact in toImport) {
      final name = (contact.displayName ?? '').trim();
      if (name.isEmpty) continue;

      final parts = name.split(' ');
      String initials;
      if (parts.length >= 2) {
        initials = '${parts.first[0]}${parts.last[0]}'.toUpperCase();
      } else if (parts.isNotEmpty && parts.first.isNotEmpty) {
        initials = parts.first[0].toUpperCase();
      } else {
        initials = '?';
      }

      final colors = ['coral', 'teal', 'amber', 'purple', 'blue'];
      final color = colors[name.codeUnitAt(0) % colors.length];

      final phone = contact.phones.isNotEmpty
          ? contact.phones.first.number
          : '';
      final email = contact.emails.isNotEmpty
          ? contact.emails.first.address
          : '';

      final friend = Friend()
        ..id = '${DateTime.now().millisecondsSinceEpoch}${contact.id ?? ''}'
        ..name = name
        ..initials = initials
        ..location = ''
        ..friendSince = ''
        ..birthday = ''
        ..rhythmDays = 14
        ..primaryChannel = phone.isNotEmpty ? 'Anruf' : 'Mail'
        ..secondaryChannel = phone.isNotEmpty ? 'SMS' : 'Signal'
        ..avatarColor = color
        ..webLink = ''
        ..webLinkLabel = ''
        ..phone = phone
        ..email = email
        ..lastContact = null
        ..contactLog = []
        ..notes = []
        ..tags = [];

      await DatabaseService.saveFriend(friend);
    }

    if (mounted) {
      Navigator.pop(context, true);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${toImport.length} Kontakt${toImport.length == 1 ? '' : 'e'} importiert!',
          ),
        ),
      );
    }
  }
}
