import 'detail_screen.dart';
import 'package:flutter/material.dart';
import '../app_theme.dart';
import '../services/database_service.dart';
import '../models/friend.dart';

class NotesScreen extends StatelessWidget {
  final VoidCallback onReload;
  const NotesScreen({super.key, required this.onReload});

  @override
  Widget build(BuildContext context) {
    final friends = DatabaseService.getAllFriends();
    final allNotes = <Map<String, dynamic>>[];

    for (final friend in friends) {
      for (final note in friend.notes) {
        allNotes.add({'friend': friend, 'note': note});
      }
    }

    return Scaffold(
      backgroundColor: AppTheme.greyLight,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Notizen & Ideen'),
            Text(
              '${allNotes.length} Einträge',
              style: const TextStyle(fontSize: 12, color: AppTheme.grey),
            ),
          ],
        ),
      ),
      body: allNotes.isEmpty
          ? const Center(
              child: Text(
                'Noch keine Notizen.\nÖffne einen Freund und füge eine Notiz hinzu.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppTheme.grey, fontSize: 15),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 80),
              itemCount: allNotes.length,
              itemBuilder: (context, index) {
                final friend = allNotes[index]['friend'] as Friend;
                final note = allNotes[index]['note'] as FriendNote;
                return _NoteCard(friend: friend, note: note);
              },
            ),
    );
  }
}

class _NoteCard extends StatelessWidget {
  final Friend friend;
  final FriendNote note;
  const _NoteCard({required this.friend, required this.note});

  Color get _tagColor {
    switch (note.category) {
      case 'Erinnerung':
        return AppTheme.purpleLight;
      case 'Geburtstag/Geschenk':
        return AppTheme.amberLight;
      case 'Weblink':
        return AppTheme.blueLight;
      default:
        return AppTheme.coralLight;
    }
  }

  Color get _tagTextColor {
    switch (note.category) {
      case 'Erinnerung':
        return AppTheme.purpleDark;
      case 'Geburtstag/Geschenk':
        return AppTheme.amberDark;
      case 'Weblink':
        return AppTheme.blueDark;
      default:
        return AppTheme.coralDark;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => DetailScreen(friend: friend)),
          );
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: _tagColor,
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Text(
                      note.category,
                      style: TextStyle(fontSize: 10, color: _tagTextColor),
                    ),
                  ),
                  Text(
                    friend.name,
                    style: const TextStyle(fontSize: 11, color: AppTheme.grey),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                note.text,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF2C2C2A),
                ),
              ),
              if (note.subText.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(
                  note.subText,
                  style: const TextStyle(fontSize: 12, color: AppTheme.grey),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
