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
                child: InkWell(
                  onTap: () async {
                    await DatabaseService.exportAndOpenIcs(
                      title: note.text,
                      date: note.reminderDate ?? DateTime.now(),
                      location: '',
                      description:
                          'Erinnerung mit ${friend.name} – Freundschafts-Manager',
                    );
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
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
                        const Icon(
                          Icons.calendar_today_outlined,
                          size: 16,
                          color: AppTheme.amber,
                        ),
                      ],
                    ),
                  ),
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
