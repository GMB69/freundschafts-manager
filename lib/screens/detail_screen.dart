import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:share_plus/share_plus.dart';
import '../models/friend.dart';
import '../services/database_service.dart';
import '../services/launcher_service.dart';
import '../app_theme.dart';
import 'edit_friend_screen.dart';

class DetailScreen extends StatefulWidget {
  final Friend friend;
  const DetailScreen({super.key, required this.friend});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  late Friend friend;

  @override
  void initState() {
    super.initState();
    friend = widget.friend;
  }

  @override
  Widget build(BuildContext context) {
    final status = friend.statusColor;
    final counterColor = AppTheme.counterColor(status);
    final dateFormatter = DateFormat('dd.MM.yyyy');

    return Scaffold(
      backgroundColor: AppTheme.greyLight,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(friend.name),
            Text(
              friend.rhythmDays == 1
                  ? 'Rhythmus: täglich'
                  : 'Rhythmus: alle ${friend.rhythmDays} Tage',
              style: const TextStyle(fontSize: 12, color: AppTheme.grey),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(
              friend.isHidden ? Icons.visibility : Icons.visibility_off,
              color: friend.isHidden ? AppTheme.teal : AppTheme.grey,
            ),
            tooltip: friend.isHidden ? 'Wieder anzeigen' : 'Passiv schalten',
            onPressed: () async {
              friend.isHidden = !friend.isHidden;
              await friend.save();
              setState(() {});
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      friend.isHidden
                          ? '${friend.name} ist jetzt passiv (ausgeblendet)'
                          : '${friend.name} wird wieder angezeigt',
                    ),
                    duration: const Duration(seconds: 2),
                  ),
                );
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => EditFriendScreen(friend: friend),
                ),
              );
              if (result == true) setState(() {});
              if (result == 'deleted' && mounted) Navigator.pop(context, true);
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: [
          _HeaderCard(friend: friend, counterColor: counterColor),
          const SizedBox(height: 8),
          _ActionButtons(
            friend: friend,
            onContactLogged: _onContactLogged,
            onNoteAdded: _onNoteAdded,
            onMeetingPlanned: _onMeetingPlanned,
          ),
          const SizedBox(height: 8),
          _InfoCard(friend: friend, dateFormatter: dateFormatter),
          const SizedBox(height: 8),
          _LogCard(
            friend: friend,
            dateFormatter: dateFormatter,
            onChanged: () => setState(() {}),
          ),
          const SizedBox(height: 8),
          _NotesCard(friend: friend, onChanged: () => setState(() {})),
        ],
      ),
    );
  }

  void _onContactLogged(ContactEntry entry) async {
    await DatabaseService.logContact(friend, entry);
    setState(() {});
  }

  void _onNoteAdded(FriendNote note) async {
    await DatabaseService.addNote(friend, note);
    setState(() {});
  }

  void _onMeetingPlanned({
    required String title,
    required DateTime dateTime,
    required String location,
    required int durationMinutes,
  }) async {
    // Als ContactEntry im Log speichern
    final entry = ContactEntry()
      ..description = title
      ..date = dateTime
      ..channel = 'Geplant';
    friend.contactLog.insert(0, entry);
    friend.contactLog.sort((a, b) => b.date.compareTo(a.date));
    await friend.save();
    setState(() {});

    // ICS exportieren
    await DatabaseService.exportAndOpenIcs(
      title: title,
      date: dateTime,
      location: location,
      description: 'Geplant mit Freundschafts-Manager',
      durationMinutes: durationMinutes,
    );
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Treffen gespeichert & Kalender wird geöffnet...'),
        ),
      );
    }
  }
}

class _HeaderCard extends StatelessWidget {
  final Friend friend;
  final Color counterColor;
  const _HeaderCard({required this.friend, required this.counterColor});

  @override
  Widget build(BuildContext context) {
    final days = friend.daysSinceContact;
    final String displayDays;
    final String displayLabel;
    if (days == 9999) {
      displayDays = '?';
      displayLabel = 'Tage';
    } else if (days < 0) {
      displayDays = '−${(-days).toString()}';
      displayLabel = 'Tage';
    } else {
      displayDays = days.toString();
      displayLabel = 'Tage';
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: AppTheme.avatarBackground(friend.avatarColor),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  friend.calculatedInitials,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                    color: AppTheme.avatarForeground(friend.avatarColor),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    friend.name,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    friend.location,
                    style: const TextStyle(fontSize: 13, color: AppTheme.grey),
                  ),
                ],
              ),
            ),
            Column(
              children: [
                Text(
                  displayDays,
                  style: TextStyle(
                    fontSize: 42,
                    fontWeight: FontWeight.w500,
                    color: counterColor,
                  ),
                ),
                Text(
                  displayLabel,
                  style: TextStyle(
                    fontSize: 12,
                    color: counterColor.withValues(alpha: 0.7),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionButtons extends StatelessWidget {
  final Friend friend;
  final Function(ContactEntry) onContactLogged;
  final Function(FriendNote) onNoteAdded;
  final Function({
    required String title,
    required DateTime dateTime,
    required String location,
    required int durationMinutes,
  })
  onMeetingPlanned;

  const _ActionButtons({
    required this.friend,
    required this.onContactLogged,
    required this.onNoteAdded,
    required this.onMeetingPlanned,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _ActionBtn(
          icon: _iconForChannel(friend.primaryChannel),
          label: friend.primaryChannel,
          onTap: () => _handlePrimaryChannel(context),
        ),
        const SizedBox(width: 8),
        _ActionBtn(
          icon: _iconForChannel(friend.secondaryChannel),
          label: friend.secondaryChannel,
          onTap: () => _handleSecondaryChannel(context),
        ),
        const SizedBox(width: 8),
        _ActionBtn(
          icon: Icons.calendar_today_outlined,
          label: 'Treffen',
          onTap: () => _meetingDialog(context),
        ),
        const SizedBox(width: 8),
        _ActionBtn(
          icon: Icons.edit_note_outlined,
          label: 'Notiz',
          onTap: () => _addNoteDialog(context),
        ),
      ],
    );
  }

  IconData _iconForChannel(String channel) {
    switch (channel.toLowerCase().trim()) {
      case 'anruf':
        return Icons.phone_outlined;
      case 'sms':
        return Icons.sms_outlined;
      case 'whatsapp':
        return Icons.chat_outlined;
      case 'signal':
      case 'molly':
      case 'whatsapp':
        return Icons.message_outlined;
      case 'mail':
        return Icons.email_outlined;
      case 'treffen':
        return Icons.handshake_outlined;
      default:
        return Icons.chat_outlined;
    }
  }

  void _handlePrimaryChannel(BuildContext context) async {
    final channel = friend.primaryChannel.toLowerCase().trim();
    if (channel == 'signal' || channel == 'molly') {
      _showSignalDialog(context);
    } else if (channel == 'anruf') {
      if (friend.phone.isNotEmpty) await LauncherService.call(friend.phone);
      if (context.mounted) _logContactDialog(context, friend.primaryChannel);
    } else if (channel == 'sms') {
      await SharePlus.instance.share(
        ShareParams(text: 'Hallo ${friend.name.split(' ').first}!'),
      );
      if (context.mounted) _logContactDialog(context, friend.primaryChannel);
    } else if (channel == 'whatsapp') {
      if (friend.phone.isNotEmpty) await LauncherService.whatsapp(friend.phone);
      if (context.mounted) _logContactDialog(context, friend.primaryChannel);
    } else if (channel == 'mail') {
      if (friend.email.isNotEmpty) await LauncherService.email(friend.email);
      if (context.mounted) _logContactDialog(context, friend.primaryChannel);
    } else {
      _logContactDialog(context, friend.primaryChannel);
    }
  }

  void _handleSecondaryChannel(BuildContext context) async {
    final channel = friend.secondaryChannel.toLowerCase().trim();
    if (channel == 'anruf') {
      if (friend.phone.isNotEmpty) await LauncherService.call(friend.phone);
      if (context.mounted) _logContactDialog(context, friend.secondaryChannel);
    } else if (channel == 'sms') {
      await SharePlus.instance.share(
        ShareParams(text: 'Hallo ${friend.name.split(' ').first}!'),
      );
      if (context.mounted) _logContactDialog(context, friend.secondaryChannel);
    } else if (channel == 'whatsapp') {
      if (friend.phone.isNotEmpty) await LauncherService.whatsapp(friend.phone);
      if (context.mounted) _logContactDialog(context, friend.secondaryChannel);
    } else if (channel == 'mail') {
      if (friend.email.isNotEmpty) await LauncherService.email(friend.email);
      if (context.mounted) _logContactDialog(context, friend.secondaryChannel);
    } else if (channel == 'signal' || channel == 'molly') {
      _showSignalDialog(context);
    } else {
      _logContactDialog(context, friend.secondaryChannel);
    }
  }

  void _showSignalDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('${friend.primaryChannel} öffnen'),
        content: const Text(
          'Signal/Molly wird geöffnet. Danach hier den Kontakt loggen.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Abbrechen'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppTheme.purple),
            onPressed: () async {
              Navigator.pop(context);
              try {
                await launchUrl(
                  Uri.parse('molly://'),
                  mode: LaunchMode.externalApplication,
                );
              } catch (_) {
                try {
                  await launchUrl(
                    Uri.parse('sgnl://'),
                    mode: LaunchMode.externalApplication,
                  );
                } catch (_) {
                  await SharePlus.instance.share(
                    ShareParams(text: 'Hallo ${friend.name.split(' ').first}!'),
                  );
                }
              }
              if (context.mounted) {
                _logContactDialog(context, friend.primaryChannel);
              }
            },
            child: Text('${friend.primaryChannel} öffnen'),
          ),
        ],
      ),
    );
  }

  void _logContactDialog(BuildContext context, String channel) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('$channel loggen'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: 'Kurze Beschreibung (optional)',
            border: OutlineInputBorder(),
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Abbrechen'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppTheme.purple),
            onPressed: () {
              final entry = ContactEntry()
                ..description = controller.text.isEmpty
                    ? channel
                    : '$channel · ${controller.text}'
                ..date = DateTime.now()
                ..channel = channel;
              onContactLogged(entry);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Kontakt gespeichert!')),
              );
            },
            child: const Text('Speichern'),
          ),
        ],
      ),
    );
  }

  void _meetingDialog(BuildContext context) {
    final titleController = TextEditingController(
      text: 'Treffen mit ${friend.name}',
    );
    final locationController = TextEditingController();
    DateTime selectedDate = DateTime.now().add(const Duration(days: 7));
    TimeOfDay selectedTime = const TimeOfDay(hour: 18, minute: 0);
    int selectedDuration = 60; // Minuten

    final durationOptions = [60, 90, 120, 180];
    final durationLabels = {
      '60': '1 Std',
      '90': '1,5 Std',
      '120': '2 Std',
      '180': '3 Std',
    };

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Treffen planen'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Titel',
                  style: TextStyle(fontSize: 12, color: AppTheme.grey),
                ),
                const SizedBox(height: 4),
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Datum & Uhrzeit',
                  style: TextStyle(fontSize: 12, color: AppTheme.grey),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: selectedDate,
                            firstDate: DateTime.now().subtract(
                              const Duration(days: 365),
                            ),
                            lastDate: DateTime.now().add(
                              const Duration(days: 365),
                            ),
                          );
                          if (picked != null) {
                            setDialogState(() => selectedDate = picked);
                          }
                        },
                        icon: const Icon(Icons.calendar_today, size: 16),
                        label: Text(
                          DateFormat('dd.MM.yyyy').format(selectedDate),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          final picked = await showTimePicker(
                            context: context,
                            initialTime: selectedTime,
                          );
                          if (picked != null) {
                            setDialogState(() => selectedTime = picked);
                          }
                        },
                        icon: const Icon(Icons.access_time, size: 16),
                        label: Text(
                          '${selectedTime.hour.toString().padLeft(2, '0')}:${selectedTime.minute.toString().padLeft(2, '0')} Uhr',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Text(
                  'Dauer',
                  style: TextStyle(fontSize: 12, color: AppTheme.grey),
                ),
                const SizedBox(height: 4),
                DropdownButtonFormField<int>(
                  value: selectedDuration,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                  ),
                  items: durationOptions
                      .map(
                        (d) => DropdownMenuItem(
                          value: d,
                          child: Text(durationLabels[d.toString()] ?? '$d Min'),
                        ),
                      )
                      .toList(),
                  onChanged: (v) => setDialogState(() => selectedDuration = v!),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Ort / Idee',
                  style: TextStyle(fontSize: 12, color: AppTheme.grey),
                ),
                const SizedBox(height: 4),
                TextField(
                  controller: locationController,
                  decoration: const InputDecoration(
                    hintText: 'z.B. Café Hawelka...',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Abbrechen'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: AppTheme.purple),
              onPressed: () {
                final dateTime = DateTime(
                  selectedDate.year,
                  selectedDate.month,
                  selectedDate.day,
                  selectedTime.hour,
                  selectedTime.minute,
                );
                Navigator.pop(context);
                onMeetingPlanned(
                  title: titleController.text,
                  dateTime: dateTime,
                  location: locationController.text,
                  durationMinutes: selectedDuration,
                );
              },
              child: const Text('Speichern & in Kalender'),
            ),
          ],
        ),
      ),
    );
  }

  void _addNoteDialog(BuildContext context) {
    final textController = TextEditingController();
    final subController = TextEditingController();
    String selectedCategory = 'Erinnerung';
    DateTime? reminderDate;
    final categories = [
      'Erinnerung',
      'Vorlieben',
      'Geburtstag/Geschenk',
      'Weblink',
      'Sonstiges',
    ];

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Notiz hinzufügen'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Kein Kontakt-Reset · nur Notiz',
                  style: TextStyle(fontSize: 12, color: AppTheme.grey),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Kategorie',
                  style: TextStyle(fontSize: 12, color: AppTheme.grey),
                ),
                const SizedBox(height: 4),
                DropdownButtonFormField<String>(
                  initialValue: selectedCategory,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                  ),
                  items: categories
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (v) => setDialogState(() => selectedCategory = v!),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Notiz',
                  style: TextStyle(fontSize: 12, color: AppTheme.grey),
                ),
                const SizedBox(height: 4),
                TextField(
                  controller: textController,
                  decoration: const InputDecoration(
                    hintText: 'z.B. Klettersteig Raxalpe...',
                    border: OutlineInputBorder(),
                  ),
                  autofocus: true,
                ),
                if (selectedCategory != 'Erinnerung') ...[
                  const SizedBox(height: 8),
                  TextField(
                    controller: subController,
                    decoration: const InputDecoration(
                      hintText: 'Zusatz (optional)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ],
                if (selectedCategory == 'Erinnerung') ...[
                  const SizedBox(height: 12),
                  const Text(
                    'Erinnerung ab (optional)',
                    style: TextStyle(fontSize: 12, color: AppTheme.grey),
                  ),
                  const SizedBox(height: 4),
                  OutlinedButton.icon(
                    onPressed: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate:
                            reminderDate ??
                            DateTime.now().add(const Duration(days: 30)),
                        firstDate: DateTime.now().subtract(
                          const Duration(days: 365),
                        ),
                        lastDate: DateTime.now().add(const Duration(days: 365)),
                      );
                      if (picked != null) {
                        setDialogState(() => reminderDate = picked);
                      }
                    },
                    icon: const Icon(Icons.calendar_today, size: 16),
                    label: Text(
                      reminderDate != null
                          ? '${reminderDate!.day.toString().padLeft(2, '0')}.${reminderDate!.month.toString().padLeft(2, '0')}.${reminderDate!.year}'
                          : 'Kein Datum gesetzt',
                    ),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Abbrechen'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: AppTheme.purple),
              onPressed: () async {
                if (textController.text.isEmpty) return;
                final note = FriendNote()
                  ..category = selectedCategory
                  ..text = textController.text
                  ..subText = subController.text
                  ..createdAt = DateTime.now()
                  ..reminderDate = selectedCategory == 'Erinnerung'
                      ? reminderDate
                      : null;
                onNoteAdded(note);
                if (selectedCategory == 'Erinnerung' && reminderDate != null) {
                  TimeOfDay? selectedTime = const TimeOfDay(hour: 9, minute: 0);
                  final exportNow = await showDialog<bool>(
                    context: context,
                    builder: (dialogContext) => StatefulBuilder(
                      builder: (context, setDialogState) => AlertDialog(
                        title: const Text('Kalender-Eintrag erstellen?'),
                        content: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '"${textController.text}" am ${reminderDate!.day.toString().padLeft(2, '0')}.${reminderDate!.month.toString().padLeft(2, '0')}.${reminderDate!.year}',
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              'Uhrzeit der Erinnerung:',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppTheme.grey,
                              ),
                            ),
                            const SizedBox(height: 4),
                            OutlinedButton.icon(
                              onPressed: () async {
                                final picked = await showTimePicker(
                                  context: context,
                                  initialTime: selectedTime!,
                                );
                                if (picked != null) {
                                  setDialogState(() => selectedTime = picked);
                                }
                              },
                              icon: const Icon(Icons.access_time, size: 16),
                              label: Text(
                                '${selectedTime!.hour.toString().padLeft(2, '0')}:${selectedTime!.minute.toString().padLeft(2, '0')} Uhr',
                              ),
                            ),
                          ],
                        ),
                        actions: [
                          TextButton(
                            onPressed: () =>
                                Navigator.pop(dialogContext, false),
                            child: const Text('Nein'),
                          ),
                          FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: AppTheme.purple,
                            ),
                            onPressed: () => Navigator.pop(dialogContext, true),
                            child: const Text('Ja, eintragen'),
                          ),
                        ],
                      ),
                    ),
                  );
                  if (context.mounted) Navigator.pop(context);
                  if (exportNow == true && context.mounted) {
                    final exportDate = DateTime(
                      reminderDate!.year,
                      reminderDate!.month,
                      reminderDate!.day,
                      selectedTime?.hour ?? 9,
                      selectedTime?.minute ?? 0,
                    );
                    await DatabaseService.exportAndOpenIcs(
                      title: '${textController.text} mit ${friend.name}',
                      date: exportDate,
                      location: '',
                      description: 'Erinnerung – Freundschafts-Manager',
                    );
                  }
                } else {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Notiz gespeichert · Counter unverändert'),
                    ),
                  );
                }
              },
              child: const Text('Speichern'),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final Friend friend;
  final DateFormat dateFormatter;
  const _InfoCard({required this.friend, required this.dateFormatter});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'KONTAKT-INFO',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: AppTheme.grey,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 8),
            _InfoRow(
              label: 'Rhythmus',
              value: 'alle ${friend.rhythmDays} Tage',
            ),
            _InfoRow(
              label: 'Geburtstag',
              value: friend.birthday.isEmpty ? '—' : friend.birthday,
            ),
            _InfoRow(label: 'Hauptkanal', value: friend.primaryChannel),
            _InfoRow(label: 'Weiterer Kanal', value: friend.secondaryChannel),
            _InfoRow(label: 'Region', value: friend.location),
            if (friend.phone.isNotEmpty)
              _InfoRow(
                label: 'Telefon',
                value: friend.phone,
                isLink: true,
                onTap: () => LauncherService.call(friend.phone),
              ),
            if (friend.email.isNotEmpty)
              _InfoRow(
                label: 'E-Mail',
                value: friend.email,
                isLink: true,
                onTap: () => LauncherService.email(friend.email),
              ),
            if (friend.webLink.isNotEmpty)
              _InfoRow(label: 'URL', value: friend.webLink, isLink: true),
            if (friend.webLink.isNotEmpty && friend.webLinkLabel.isNotEmpty)
              _InfoRow(label: 'Bezeichnung', value: friend.webLinkLabel),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isLink;
  final VoidCallback? onTap;

  const _InfoRow({
    required this.label,
    required this.value,
    this.isLink = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(4),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: const TextStyle(fontSize: 13, color: AppTheme.grey),
            ),
            Row(
              children: [
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 13,
                    color: isLink ? AppTheme.blue : const Color(0xFF2C2C2A),
                    decoration: isLink ? TextDecoration.underline : null,
                  ),
                ),
                if (onTap != null) ...[
                  const SizedBox(width: 4),
                  const Icon(Icons.open_in_new, size: 12, color: AppTheme.blue),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _LogCard extends StatelessWidget {
  final Friend friend;
  final DateFormat dateFormatter;
  final VoidCallback onChanged;

  const _LogCard({
    required this.friend,
    required this.dateFormatter,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'KONTAKT-VERLAUF',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: AppTheme.grey,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 8),
            if (friend.contactLog.isEmpty)
              const Text(
                'Noch kein Kontakt geloggt.',
                style: TextStyle(fontSize: 13, color: AppTheme.grey),
              )
            else
              ...friend.contactLog.asMap().entries.map((entry) {
                final i = entry.key;
                final log = entry.value;
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        margin: const EdgeInsets.only(top: 4, right: 10),
                        decoration: BoxDecoration(
                          color: log.channel == 'Geplant'
                              ? AppTheme.plannedBlue
                              : AppTheme.grey,
                          shape: BoxShape.circle,
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              log.description,
                              style: const TextStyle(fontSize: 13),
                            ),
                            Text(
                              dateFormatter.format(log.date),
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppTheme.grey,
                              ),
                            ),
                            const Divider(height: 12, thickness: 0.5),
                          ],
                        ),
                      ),
                      Column(
                        children: [
                          IconButton(
                            icon: const Icon(
                              Icons.edit_outlined,
                              size: 16,
                              color: AppTheme.grey,
                            ),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                            onPressed: () => _editLogDialog(context, i, log),
                          ),
                          const SizedBox(height: 4),
                          IconButton(
                            icon: const Icon(
                              Icons.delete_outline,
                              size: 16,
                              color: AppTheme.redColor,
                            ),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                            onPressed: () => _deleteLog(context, i, log),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }

  void _editLogDialog(BuildContext context, int index, ContactEntry log) {
    final descController = TextEditingController(text: log.description);
    DateTime selectedDate = log.date;

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Eintrag bearbeiten'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Beschreibung',
                style: TextStyle(fontSize: 12, color: AppTheme.grey),
              ),
              const SizedBox(height: 4),
              TextField(
                controller: descController,
                decoration: const InputDecoration(border: OutlineInputBorder()),
                autofocus: true,
              ),
              const SizedBox(height: 12),
              const Text(
                'Datum',
                style: TextStyle(fontSize: 12, color: AppTheme.grey),
              ),
              const SizedBox(height: 4),
              OutlinedButton.icon(
                onPressed: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: selectedDate,
                    firstDate: DateTime.now().subtract(
                      const Duration(days: 365),
                    ),
                    lastDate: DateTime.now().add(const Duration(days: 365)),
                  );
                  if (picked != null) {
                    setDialogState(() => selectedDate = picked);
                  }
                },
                icon: const Icon(Icons.calendar_today, size: 16),
                label: Text(DateFormat('dd.MM.yyyy').format(selectedDate)),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Abbrechen'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: AppTheme.purple),
              onPressed: () async {
                log.description = descController.text.trim();
                log.date = selectedDate;
                friend.contactLog.sort((a, b) => b.date.compareTo(a.date));
                final realLogs = friend.contactLog
                    .where((e) => e.channel != 'Geplant')
                    .toList();
                friend.lastContact = realLogs.isNotEmpty
                    ? realLogs.first.date
                    : null;
                await friend.save();
                Navigator.pop(context);
                onChanged();
              },
              child: const Text('Speichern'),
            ),
          ],
        ),
      ),
    );
  }

  void _deleteLog(BuildContext context, int index, ContactEntry log) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Eintrag löschen?'),
        content: Text('"${log.description}" wird unwiderruflich gelöscht.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Abbrechen'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppTheme.redColor),
            onPressed: () async {
              friend.contactLog.removeAt(index);
              friend.contactLog.sort((a, b) => b.date.compareTo(a.date));
              final realLogs = friend.contactLog
                  .where((e) => e.channel != 'Geplant')
                  .toList();
              friend.lastContact = realLogs.isNotEmpty
                  ? realLogs.first.date
                  : null;
              await friend.save();
              Navigator.pop(context);
              onChanged();
            },
            child: const Text('Löschen'),
          ),
        ],
      ),
    );
  }
}

class _NotesCard extends StatelessWidget {
  final Friend friend;
  final VoidCallback onChanged;
  const _NotesCard({required this.friend, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'NOTIZEN',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: AppTheme.grey,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 8),
            if (friend.notes.isEmpty)
              const Text(
                'Noch keine Notizen.',
                style: TextStyle(fontSize: 13, color: AppTheme.grey),
              )
            else
              ...friend.notes.asMap().entries.map((entry) {
                final i = entry.key;
                final note = entry.value;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppTheme.purpleLight,
                                borderRadius: BorderRadius.circular(99),
                              ),
                              child: Text(
                                note.category,
                                style: const TextStyle(
                                  fontSize: 10,
                                  color: AppTheme.purpleDark,
                                ),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              note.text,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            if (note.subText.isNotEmpty)
                              Text(
                                note.subText,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppTheme.grey,
                                ),
                              ),
                            const Divider(height: 16, thickness: 0.5),
                          ],
                        ),
                      ),
                      Column(
                        children: [
                          IconButton(
                            icon: const Icon(
                              Icons.edit_outlined,
                              size: 16,
                              color: AppTheme.grey,
                            ),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                            onPressed: () => _editNoteDialog(context, i, note),
                          ),
                          const SizedBox(height: 4),
                          IconButton(
                            icon: const Icon(
                              Icons.delete_outline,
                              size: 16,
                              color: AppTheme.redColor,
                            ),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                            onPressed: () => _deleteNote(context, i, note),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }

  void _editNoteDialog(BuildContext context, int index, FriendNote note) {
    final textController = TextEditingController(text: note.text);
    final subController = TextEditingController(text: note.subText);
    String selectedCategory = note.category;
    DateTime? reminderDate = note.reminderDate;
    final categories = [
      'Erinnerung',
      'Vorlieben',
      'Geburtstag/Geschenk',
      'Weblink',
      'Sonstiges',
    ];

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Notiz bearbeiten'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Kategorie',
                  style: TextStyle(fontSize: 12, color: AppTheme.grey),
                ),
                const SizedBox(height: 4),
                DropdownButtonFormField<String>(
                  initialValue: selectedCategory,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                  ),
                  items: categories
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (v) => setDialogState(() => selectedCategory = v!),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Notiz',
                  style: TextStyle(fontSize: 12, color: AppTheme.grey),
                ),
                const SizedBox(height: 4),
                TextField(
                  controller: textController,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                  ),
                  autofocus: true,
                ),
                if (selectedCategory != 'Erinnerung') ...[
                  const SizedBox(height: 8),
                  TextField(
                    controller: subController,
                    decoration: const InputDecoration(
                      hintText: 'Zusatz (optional)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ],
                if (selectedCategory == 'Erinnerung') ...[
                  const SizedBox(height: 12),
                  const Text(
                    'Erinnerung ab (optional)',
                    style: TextStyle(fontSize: 12, color: AppTheme.grey),
                  ),
                  const SizedBox(height: 4),
                  OutlinedButton.icon(
                    onPressed: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate:
                            reminderDate ??
                            DateTime.now().add(const Duration(days: 30)),
                        firstDate: DateTime.now().subtract(
                          const Duration(days: 365),
                        ),
                        lastDate: DateTime.now().add(const Duration(days: 365)),
                      );
                      if (picked != null) {
                        setDialogState(() => reminderDate = picked);
                      }
                    },
                    icon: const Icon(Icons.calendar_today, size: 16),
                    label: Text(
                      reminderDate != null
                          ? '${reminderDate!.day.toString().padLeft(2, '0')}.${reminderDate!.month.toString().padLeft(2, '0')}.${reminderDate!.year}'
                          : 'Kein Datum gesetzt',
                    ),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Abbrechen'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: AppTheme.purple),
              onPressed: () async {
                final oldDate = note.reminderDate;
                note.category = selectedCategory;
                note.text = textController.text;
                note.subText = subController.text;
                note.reminderDate = selectedCategory == 'Erinnerung'
                    ? reminderDate
                    : null;
                await friend.save();
                onChanged();
                if (selectedCategory == 'Erinnerung' &&
                    reminderDate != null &&
                    reminderDate != oldDate &&
                    context.mounted) {
                  TimeOfDay? selectedTime = const TimeOfDay(hour: 9, minute: 0);
                  final exportNow = await showDialog<bool>(
                    context: context,
                    builder: (dialogContext) => StatefulBuilder(
                      builder: (context, setDialogState) => AlertDialog(
                        title: const Text('Kalender-Eintrag erstellen?'),
                        content: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '"${textController.text}" am ${reminderDate!.day.toString().padLeft(2, '0')}.${reminderDate!.month.toString().padLeft(2, '0')}.${reminderDate!.year}',
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              'Uhrzeit der Erinnerung:',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppTheme.grey,
                              ),
                            ),
                            const SizedBox(height: 4),
                            OutlinedButton.icon(
                              onPressed: () async {
                                final picked = await showTimePicker(
                                  context: context,
                                  initialTime: selectedTime!,
                                );
                                if (picked != null) {
                                  setDialogState(() => selectedTime = picked);
                                }
                              },
                              icon: const Icon(Icons.access_time, size: 16),
                              label: Text(
                                '${selectedTime!.hour.toString().padLeft(2, '0')}:${selectedTime!.minute.toString().padLeft(2, '0')} Uhr',
                              ),
                            ),
                          ],
                        ),
                        actions: [
                          TextButton(
                            onPressed: () =>
                                Navigator.pop(dialogContext, false),
                            child: const Text('Nein'),
                          ),
                          FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: AppTheme.purple,
                            ),
                            onPressed: () => Navigator.pop(dialogContext, true),
                            child: const Text('Ja, eintragen'),
                          ),
                        ],
                      ),
                    ),
                  );
                  if (context.mounted) Navigator.pop(context);
                  if (exportNow == true && context.mounted) {
                    final exportDate = DateTime(
                      reminderDate!.year,
                      reminderDate!.month,
                      reminderDate!.day,
                      selectedTime?.hour ?? 9,
                      selectedTime?.minute ?? 0,
                    );
                    await DatabaseService.exportAndOpenIcs(
                      title: '${textController.text} mit ${friend.name}',
                      date: exportDate,
                      location: '',
                      description: 'Erinnerung – Freundschafts-Manager',
                    );
                  }
                } else {
                  if (context.mounted) Navigator.pop(context);
                }
              },
              child: const Text('Speichern'),
            ),
          ],
        ),
      ),
    );
  }

  void _deleteNote(BuildContext context, int index, FriendNote note) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Notiz löschen?'),
        content: Text('"${note.text}" wird unwiderruflich gelöscht.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Abbrechen'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppTheme.redColor),
            onPressed: () async {
              friend.notes.removeAt(index);
              await friend.save();
              Navigator.pop(context);
              onChanged();
            },
            child: const Text('Löschen'),
          ),
        ],
      ),
    );
  }
}

class _ActionBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _ActionBtn({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: AppTheme.greyLight,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0x26000000), width: 0.5),
          ),
          child: Column(
            children: [
              Icon(icon, size: 20, color: AppTheme.grey),
              const SizedBox(height: 4),
              Text(
                label,
                style: const TextStyle(fontSize: 11, color: AppTheme.grey),
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
