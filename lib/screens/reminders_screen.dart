import 'package:flutter/material.dart';
import '../app_theme.dart';
import '../services/database_service.dart';
import '../models/friend.dart';
import '../widgets/friend_card.dart';
import 'detail_screen.dart';
import '../services/database_service.dart';

class RemindersScreen extends StatelessWidget {
  final VoidCallback onReload;
  const RemindersScreen({super.key, required this.onReload});

  @override
  Widget build(BuildContext context) {
    final overdue = DatabaseService.getOverdueFriends();
    final soon = DatabaseService.getDueSoonFriends();
    final vorhaben = DatabaseService.getDueVorhaben();

    return Scaffold(
      backgroundColor: AppTheme.greyLight,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Erinnerungen'),
            Text(
              '${overdue.length + soon.length} Aktionen fällig',
              style: const TextStyle(fontSize: 12, color: AppTheme.grey),
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 80),
        children: [
          if (vorhaben.isNotEmpty) ...[
            _SectionLabel(text: 'Erinnerungen fällig', color: AppTheme.amber),
            ...vorhaben.map((v) {
              final friend = v['friend'] as Friend;
              final note = v['note'] as FriendNote;
              return Card(
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(14, 14, 14, 8),
                      child: Row(
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: AppTheme.amberLight,
                              shape: BoxShape.circle,
                            ),
                            child: const Center(
                              child: Icon(
                                Icons.hiking_outlined,
                                size: 18,
                                color: AppTheme.amberDark,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: InkWell(
                              onTap: () async {
                                await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        DetailScreen(friend: friend),
                                  ),
                                );
                                onReload();
                              },
                              borderRadius: BorderRadius.circular(8),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    note.text,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  Text(
                                    'mit ${friend.name}',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppTheme.grey,
                                    ),
                                  ),
                                  if (note.reminderDate != null)
                                    Text(
                                      'ab ${note.reminderDate!.day.toString().padLeft(2, '0')}.${note.reminderDate!.month.toString().padLeft(2, '0')}.${note.reminderDate!.year}',
                                      style: const TextStyle(
                                        fontSize: 11,
                                        color: AppTheme.amber,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(
                              Icons.calendar_today_outlined,
                              size: 16,
                              color: AppTheme.amber,
                            ),
                            onPressed: () async {
                              TimeOfDay? selectedTime = const TimeOfDay(
                                hour: 9,
                                minute: 0,
                              );
                              final exportNow = await showDialog<bool>(
                                context: context,
                                builder: (dialogContext) => StatefulBuilder(
                                  builder: (context, setDialogState) => AlertDialog(
                                    title: const Text(
                                      'Kalender-Eintrag erstellen?',
                                    ),
                                    content: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          '"${note.text} mit ${friend.name}"',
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
                                              setDialogState(
                                                () => selectedTime = picked,
                                              );
                                            }
                                          },
                                          icon: const Icon(
                                            Icons.access_time,
                                            size: 16,
                                          ),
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
                                        child: const Text('Abbrechen'),
                                      ),
                                      FilledButton(
                                        style: FilledButton.styleFrom(
                                          backgroundColor: AppTheme.purple,
                                        ),
                                        onPressed: () =>
                                            Navigator.pop(dialogContext, true),
                                        child: const Text('Eintragen'),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                              if (exportNow == true && context.mounted) {
                                final exportDate = DateTime(
                                  (note.reminderDate ?? DateTime.now()).year,
                                  (note.reminderDate ?? DateTime.now()).month,
                                  (note.reminderDate ?? DateTime.now()).day,
                                  selectedTime?.hour ?? 9,
                                  selectedTime?.minute ?? 0,
                                );
                                await DatabaseService.exportAndOpenIcs(
                                  title: '${note.text} mit ${friend.name}',
                                  date: exportDate,
                                  location: '',
                                  description:
                                      'Erinnerung – Freundschafts-Manager',
                                );
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 0.5, thickness: 0.5),
                    InkWell(
                      onTap: () async {
                        note.reminderDate = null;
                        await friend.save();
                        onReload();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Erinnerung erledigt – Kalender-Eintrag bitte manuell löschen',
                            ),
                            duration: Duration(seconds: 4),
                          ),
                        );
                      },
                      borderRadius: const BorderRadius.vertical(
                        bottom: Radius.circular(12),
                      ),
                      child: const Padding(
                        padding: EdgeInsets.symmetric(vertical: 8),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.check_circle_outline,
                              size: 18,
                              color: AppTheme.teal,
                            ),
                            SizedBox(width: 6),
                            Text(
                              'Erledigt',
                              style: TextStyle(
                                fontSize: 13,
                                color: AppTheme.teal,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
          if (overdue.isNotEmpty) ...[
            _SectionLabel(text: 'Überfällig', color: AppTheme.redColor),
            ...overdue.map(
              (f) => FriendCardWidget(
                friend: f,
                onTap: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => DetailScreen(friend: f)),
                  );
                  onReload();
                },
              ),
            ),
          ],
          if (soon.isNotEmpty) ...[
            _SectionLabel(text: 'Diese Woche fällig', color: AppTheme.purple),
            ...soon.map(
              (f) => FriendCardWidget(
                friend: f,
                onTap: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => DetailScreen(friend: f)),
                  );
                  onReload();
                },
              ),
            ),
          ],
          if (overdue.isEmpty && soon.isEmpty && vorhaben.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.only(top: 80),
                child: Text(
                  'Alles erledigt!\nKein Handlungsbedarf im Moment.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppTheme.grey, fontSize: 15),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  final Color color;
  const _SectionLabel({required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 8),
      child: Text(
        text.toUpperCase(),
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w500,
          color: color,
          letterSpacing: 0.6,
        ),
      ),
    );
  }
}
