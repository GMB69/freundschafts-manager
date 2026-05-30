import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/friend.dart';
import '../services/database_service.dart';
import '../app_theme.dart';

class ImportBirthdaysScreen extends StatefulWidget {
  const ImportBirthdaysScreen({super.key});

  @override
  State<ImportBirthdaysScreen> createState() => _ImportBirthdaysScreenState();
}

class _ImportBirthdaysScreenState extends State<ImportBirthdaysScreen> {
  static const _channel = MethodChannel('calendar_channel');

  List<Map<String, dynamic>> _calendars = [];
  Map<String, dynamic>? _selectedCalendar;
  List<_BirthdayMatch> _matches = [];
  bool _loading = true;
  bool _permissionDenied = false;
  bool _loadingEvents = false;

  @override
  void initState() {
    super.initState();
    _loadCalendars();
  }

  Future<void> _loadCalendars() async {
    try {
      final result = await _channel.invokeMethod('getCalendars');
      final List<dynamic> raw = result as List<dynamic>;
      setState(() {
        _calendars = raw
            .map((e) => Map<String, dynamic>.from(e as Map))
            .toList();
        _loading = false;
      });
    } on PlatformException catch (e) {
      if (e.code == 'PERMISSION_DENIED') {
        setState(() {
          _permissionDenied = true;
          _loading = false;
        });
      } else {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _loadEvents(Map<String, dynamic> calendar) async {
    setState(() {
      _loadingEvents = true;
      _matches = [];
    });

    try {
      final result = await _channel.invokeMethod('getEvents', {
        'calendarId': calendar['id'],
      });
      final List<dynamic> raw = result as List<dynamic>;
      final events = raw
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
      final friends = DatabaseService.getAllFriends();
      final matches = <_BirthdayMatch>[];

      for (final event in events) {
        final title = (event['title'] as String? ?? '').trim();
        if (title.isEmpty) continue;
        final dateStr = event['date'] as String? ?? '';

        final matchingFriends = friends.where((f) {
          final firstName = f.name.split(' ').first.toLowerCase();
          return f.name.toLowerCase().contains(title.toLowerCase()) ||
              title.toLowerCase().contains(firstName);
        }).toList();

        matches.add(
          _BirthdayMatch(
            eventTitle: title,
            eventDateStr: dateStr,
            matchingFriends: matchingFriends,
            selectedFriend: matchingFriends.length == 1
                ? matchingFriends.first
                : null,
          ),
        );
      }

      matches.sort((a, b) => a.eventDateStr.compareTo(b.eventDateStr));

      setState(() {
        _matches = matches;
        _loadingEvents = false;
      });
    } on PlatformException {
      setState(() => _loadingEvents = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.greyLight,
      appBar: AppBar(title: const Text('Geburtstage importieren')),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: AppTheme.purple),
            )
          : _permissionDenied
          ? _buildPermissionDenied()
          : _selectedCalendar == null
          ? _buildCalendarPicker()
          : _buildMatchList(),
    );
  }

  Widget _buildPermissionDenied() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.calendar_today_outlined,
              size: 48,
              color: AppTheme.grey,
            ),
            const SizedBox(height: 16),
            const Text(
              'Zugriff auf den Kalender wurde verweigert.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppTheme.grey),
            ),
            const SizedBox(height: 16),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: AppTheme.purple),
              onPressed: _loadCalendars,
              child: const Text('Erneut versuchen'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCalendarPicker() {
    if (_calendars.isEmpty) {
      return const Center(
        child: Text(
          'Keine Kalender gefunden.',
          style: TextStyle(color: AppTheme.grey),
        ),
      );
    }
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Padding(
          padding: EdgeInsets.only(bottom: 12),
          child: Text(
            'Welcher Kalender enthält deine Geburtstage?',
            style: TextStyle(fontSize: 15, color: AppTheme.grey),
          ),
        ),
        ..._calendars.map((cal) {
          final name = cal['name'] as String? ?? '(kein Name)';
          final colorInt = cal['color'] as int? ?? AppTheme.purple.toARGB32();
          return Card(
            child: InkWell(
              onTap: () {
                setState(() => _selectedCalendar = cal);
                _loadEvents(cal);
              },
              borderRadius: BorderRadius.circular(12),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Container(
                      width: 16,
                      height: 16,
                      decoration: BoxDecoration(
                        color: Color(colorInt),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        name,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    const Icon(Icons.chevron_right, color: AppTheme.grey),
                  ],
                ),
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildMatchList() {
    if (_loadingEvents) {
      return const Center(
        child: CircularProgressIndicator(color: AppTheme.purple),
      );
    }

    final withMatches = _matches
        .where((m) => m.matchingFriends.isNotEmpty)
        .toList();
    final withoutMatches = _matches
        .where((m) => m.matchingFriends.isEmpty)
        .toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Row(
            children: [
              TextButton.icon(
                onPressed: () => setState(() => _selectedCalendar = null),
                icon: const Icon(Icons.arrow_back, size: 16),
                label: const Text('Kalender wechseln'),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 80),
            children: [
              if (withMatches.isNotEmpty) ...[
                _SectionLabel(
                  text: 'Gefunden (${withMatches.length})',
                  color: AppTheme.teal,
                ),
                ...withMatches.map(
                  (m) => _MatchCard(
                    match: m,
                    onFriendSelected: (f) =>
                        setState(() => m.selectedFriend = f),
                    onSave: () => _saveBirthday(m),
                  ),
                ),
              ],
              if (withoutMatches.isNotEmpty) ...[
                _SectionLabel(
                  text: 'Kein Treffer (${withoutMatches.length})',
                  color: AppTheme.grey,
                ),
                ...withoutMatches.map(
                  (m) => _MatchCard(
                    match: m,
                    onFriendSelected: (f) =>
                        setState(() => m.selectedFriend = f),
                    onSave: () => _saveBirthday(m),
                  ),
                ),
              ],
              if (_matches.isEmpty)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.only(top: 40),
                    child: Text(
                      'Keine Einträge in diesem Kalender gefunden.',
                      style: TextStyle(color: AppTheme.grey),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _saveBirthday(_BirthdayMatch match) async {
    if (match.selectedFriend == null || match.eventDateStr.isEmpty) return;
    final friend = match.selectedFriend!;
    friend.birthday = match.eventDateStr;
    await DatabaseService.saveFriend(friend);
    setState(() => _matches.remove(match));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Geburtstag von ${friend.name} gespeichert!')),
      );
    }
  }
}

class _BirthdayMatch {
  final String eventTitle;
  final String eventDateStr;
  final List<Friend> matchingFriends;
  Friend? selectedFriend;

  _BirthdayMatch({
    required this.eventTitle,
    required this.eventDateStr,
    required this.matchingFriends,
    this.selectedFriend,
  });
}

class _MatchCard extends StatelessWidget {
  final _BirthdayMatch match;
  final Function(Friend) onFriendSelected;
  final VoidCallback onSave;

  const _MatchCard({
    required this.match,
    required this.onFriendSelected,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.cake_outlined,
                  color: AppTheme.amber,
                  size: 18,
                ),
                const SizedBox(width: 8),
                Text(
                  match.eventTitle,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const Spacer(),
                Text(
                  match.eventDateStr,
                  style: const TextStyle(fontSize: 13, color: AppTheme.grey),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (match.matchingFriends.length == 1)
              Row(
                children: [
                  const Icon(
                    Icons.person_outline,
                    size: 16,
                    color: AppTheme.grey,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    match.matchingFriends.first.name,
                    style: const TextStyle(fontSize: 13, color: AppTheme.grey),
                  ),
                ],
              )
            else
              DropdownButtonFormField<Friend>(
                initialValue: match.selectedFriend,
                decoration: const InputDecoration(
                  labelText: 'Welchem Freund zuweisen?',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
                items: DatabaseService.getAllFriends()
                    .map((f) => DropdownMenuItem(value: f, child: Text(f.name)))
                    .toList(),
                onChanged: (f) {
                  if (f != null) onFriendSelected(f);
                },
              ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: match.selectedFriend != null
                      ? AppTheme.teal
                      : AppTheme.grey,
                ),
                onPressed: match.selectedFriend != null ? onSave : null,
                child: const Text('Geburtstag übernehmen'),
              ),
            ),
          ],
        ),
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
