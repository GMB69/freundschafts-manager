import 'package:hive_flutter/hive_flutter.dart';
import '../models/friend.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:open_filex/open_filex.dart';
import 'dart:convert';
import 'package:file_picker/file_picker.dart';
import 'package:csv/csv.dart' as csvlib;
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:webdav_client/webdav_client.dart' as webdav;
import 'auth_service.dart';

class DatabaseService {
  static const String _friendsBoxName = 'friends';

  static Future<void> init() async {
    await Hive.initFlutter();
    Hive.registerAdapter(FriendAdapter());
    Hive.registerAdapter(ContactEntryAdapter());
    Hive.registerAdapter(FriendNoteAdapter());
    await Hive.openBox<Friend>(_friendsBoxName);
  }

  static Box<Friend> get _box => Hive.box<Friend>(_friendsBoxName);

  static List<Friend> getAllFriends() {
    return _box.values.map((f) {
      if (!f.isInBox) return f;
      try {
        f.tags;
      } catch (_) {
        f.tags = [];
      }
      return f;
    }).toList();
  }

  static Future<void> saveFriend(Friend friend) async {
    await _box.put(friend.id, friend);
  }

  static Future<void> deleteFriend(String id) async {
    await _box.delete(id);
  }

  static Future<void> logContact(Friend friend, ContactEntry entry) async {
    friend.contactLog.insert(0, entry);
    friend.contactLog.sort((a, b) => b.date.compareTo(a.date));
    // lastContact nur auf echte (vergangene) Kontakte setzen, nicht auf geplante Treffen
    final realLogs = friend.contactLog
        .where((e) => e.channel != 'Geplant')
        .toList();
    friend.lastContact = realLogs.isNotEmpty ? realLogs.first.date : null;
    await friend.save();
  }

  static Future<void> addNote(Friend friend, FriendNote note) async {
    friend.notes.insert(0, note);
    await friend.save();
  }

  static List<Friend> getOverdueFriends({
    bool showHidden = false,
    bool onlyHidden = false,
  }) {
    return getAllFriends()
        .where(
          (f) =>
              f.isOverdue &&
              (onlyHidden ? f.isHidden : (showHidden || !f.isHidden)),
        )
        .toList()
      ..sort((a, b) => b.daysSinceContact.compareTo(a.daysSinceContact));
  }

  static List<Friend> getDueSoonFriends({
    bool showHidden = false,
    bool onlyHidden = false,
  }) {
    return getAllFriends()
        .where(
          (f) =>
              !f.isOverdue &&
              f.isDueSoon &&
              (onlyHidden ? f.isHidden : (showHidden || !f.isHidden)),
        )
        .toList()
      ..sort((a, b) => a.daysSinceContact.compareTo(b.daysSinceContact));
  }

  static List<Friend> getOnTrackFriends({
    bool showHidden = false,
    bool onlyHidden = false,
  }) {
    return getAllFriends()
        .where(
          (f) =>
              !f.isOverdue &&
              !f.isDueSoon &&
              (onlyHidden ? f.isHidden : (showHidden || !f.isHidden)),
        )
        .toList()
      ..sort((a, b) => a.daysSinceContact.compareTo(b.daysSinceContact));
  }

  static Future<void> addSampleData() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool('sample_data_added') == true) return;
    if (_box.isNotEmpty) {
      await prefs.setBool('sample_data_added', true);
      return;
    }

    final marcus = Friend()
      ..id = '1'
      ..name = 'Marcus A.'
      ..initials = 'MA'
      ..location = 'Wien'
      ..friendSince = '2015'
      ..birthday = '03.04'
      ..rhythmDays = 14
      ..primaryChannel = 'Signal'
      ..secondaryChannel = 'Anruf'
      ..avatarColor = 'coral'
      ..webLink = 'marcusband.at'
      ..webLinkLabel = 'Band-Website'
      ..phone = '+43 699 12345678'
      ..email = 'marcus@example.at'
      ..lastContact = DateTime.now().subtract(const Duration(days: 47))
      ..tags = ['Musik', 'Klettern']
      ..friendCategory = 'Enge Freunde'
      ..contactLog = [
        ContactEntry()
          ..description = 'Anruf · 35 Min'
          ..date = DateTime.now().subtract(const Duration(days: 47))
          ..channel = 'Anruf',
        ContactEntry()
          ..description = 'Treffen · Bier Prater'
          ..date = DateTime.now().subtract(const Duration(days: 72))
          ..channel = 'Treffen',
      ]
      ..notes = [
        FriendNote()
          ..category = 'Vorlieben'
          ..text = 'Craft Beer, Berge, Klettern'
          ..subText = ''
          ..createdAt = DateTime.now(),
        FriendNote()
          ..category = 'Geburtstag/Geschenk'
          ..text = 'Geburtstag: 3. April'
          ..subText = 'Craft-Beer-Set Salzburger Brauerei, ~35€'
          ..createdAt = DateTime.now(),
        FriendNote()
          ..category = 'Erinnerung'
          ..text = 'Gemeinsam Klettern gehen'
          ..subText = ''
          ..createdAt = DateTime.now()
          ..reminderDate = null,
      ];

    final sarah = Friend()
      ..id = '2'
      ..name = 'Sarah L.'
      ..initials = 'SL'
      ..location = 'Graz'
      ..friendSince = '2018'
      ..birthday = '17.06'
      ..rhythmDays = 21
      ..primaryChannel = 'Signal'
      ..secondaryChannel = 'Treffen'
      ..avatarColor = 'amber'
      ..webLink = ''
      ..webLinkLabel = ''
      ..phone = '+43 650 98765432'
      ..email = 'sarah@example.at'
      ..lastContact = DateTime.now().subtract(const Duration(days: 31))
      ..tags = ['Graz']
      ..friendCategory = 'Freundeskreis'
      ..contactLog = [
        ContactEntry()
          ..description = 'Signal-Nachricht'
          ..date = DateTime.now().subtract(const Duration(days: 31))
          ..channel = 'Signal',
      ]
      ..notes = [
        FriendNote()
          ..category = 'Vorlieben'
          ..text = 'Vegetarierin · ruhige Locations'
          ..subText = 'Tee statt Kaffee · mag keine Lautstärke'
          ..createdAt = DateTime.now(),
      ];

    final thomas = Friend()
      ..id = '3'
      ..name = 'Thomas K.'
      ..initials = 'TK'
      ..location = 'Wien'
      ..friendSince = '2010'
      ..birthday = '22.11'
      ..rhythmDays = 14
      ..primaryChannel = 'WhatsApp'
      ..secondaryChannel = 'Treffen'
      ..avatarColor = 'teal'
      ..webLink = 'thequiethours.at'
      ..webLinkLabel = 'Band: The Quiet Hours'
      ..phone = '+43 676 11223344'
      ..email = 'thomas@example.at'
      ..lastContact = DateTime.now().subtract(const Duration(days: 8))
      ..tags = ['Musik', 'Wien']
      ..friendCategory = 'Enge Freunde'
      ..contactLog = [
        ContactEntry()
          ..description = 'Treffen · Kaffee Café Central'
          ..date = DateTime.now().subtract(const Duration(days: 8))
          ..channel = 'Treffen',
      ]
      ..notes = [
        FriendNote()
          ..category = 'Weblink'
          ..text = 'Band: The Quiet Hours'
          ..subText = 'thequiethours.at'
          ..createdAt = DateTime.now(),
      ];

    await saveFriend(marcus);
    await saveFriend(sarah);
    await saveFriend(thomas);
    await prefs.setBool('sample_data_added', true);
  }

  static Future<void> deleteSampleData() async {
    await _box.delete('1');
    await _box.delete('2');
    await _box.delete('3');
  }

  static Future<void> exportAndOpenIcs({
    required String title,
    required DateTime date,
    required String location,
    required String description,
    int durationMinutes = 60,
  }) async {
    final now = DateTime.now();
    final stamp = _formatIcsDate(now);
    final start = _formatIcsDate(date);
    final end = _formatIcsDate(date.add(Duration(minutes: durationMinutes)));
    final uid = '${now.millisecondsSinceEpoch}@freundschaftsmanager';

    final ics =
        '''BEGIN:VCALENDAR
VERSION:2.0
PRODID:-//Freundschafts-Manager//DE
BEGIN:VEVENT
UID:$uid
DTSTAMP:$stamp
DTSTART:$start
DTEND:$end
SUMMARY:$title
LOCATION:$location
DESCRIPTION:$description
BEGIN:VALARM
TRIGGER:-PT0M
ACTION:DISPLAY
DESCRIPTION:$title
END:VALARM
END:VEVENT
END:VCALENDAR''';

    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/treffen.ics');
    await file.writeAsString(ics);

    await OpenFilex.open(file.path, type: 'text/calendar');
  }

  static String _formatIcsDate(DateTime dt) {
    final utc = dt.toUtc();
    final y = utc.year.toString().padLeft(4, '0');
    final mo = utc.month.toString().padLeft(2, '0');
    final d = utc.day.toString().padLeft(2, '0');
    final h = utc.hour.toString().padLeft(2, '0');
    final mi = utc.minute.toString().padLeft(2, '0');
    final s = utc.second.toString().padLeft(2, '0');
    return '$y$mo${d}T$h$mi${s}Z';
  }

  static Future<String?> exportToJson() async {
    final friends = getAllFriends();
    final exportMeta = {
      'exportedAt': DateTime.now().toIso8601String(),
      'version': '1.0',
    };
    final data = friends
        .map(
          (f) => {
            'id': f.id,
            'name': f.name,
            'initials': f.initials,
            'location': f.location,
            'friendSince': f.friendSince,
            'birthday': f.birthday,
            'rhythmDays': f.rhythmDays,
            'primaryChannel': f.primaryChannel,
            'secondaryChannel': f.secondaryChannel,
            'avatarColor': f.avatarColor,
            'webLink': f.webLink,
            'webLinkLabel': f.webLinkLabel,
            'phone': f.phone,
            'email': f.email,
            'lastContact': f.lastContact?.toIso8601String(),
            'contactLog': f.contactLog
                .map(
                  (e) => {
                    'description': e.description,
                    'date': e.date.toIso8601String(),
                    'channel': e.channel,
                  },
                )
                .toList(),
            'notes': f.notes
                .map(
                  (n) => {
                    'category': n.category,
                    'text': n.text,
                    'subText': n.subText,
                    'createdAt': n.createdAt.toIso8601String(),
                  },
                )
                .toList(),
          },
        )
        .toList();

    final export = {'meta': exportMeta, 'friends': data};
    final json = jsonEncode(export);
    final String? path = await FilePicker.saveFile(
      dialogTitle: 'Freunde exportieren',
      fileName: 'freunde_backup_${DateTime.now().millisecondsSinceEpoch}.json',
      bytes: utf8.encode(json),
    );
    return path;
  }

  static Future<int?> importFromJson({bool skipTimestampCheck = false}) async {
    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['json'],
      dialogTitle: 'Freunde importieren',
      withData: true,
    );
    if (result == null || result.files.isEmpty) return null;

    final bytes = result.files.first.bytes;
    if (bytes == null) return null;

    final json = utf8.decode(bytes);
    final decoded = jsonDecode(json);

    List<dynamic> data;
    String? exportedAt;

    if (decoded is Map && decoded.containsKey('friends')) {
      data = decoded['friends'] as List<dynamic>;
      exportedAt = decoded['meta']?['exportedAt'] as String?;
    } else {
      data = decoded as List<dynamic>;
    }

    if (data.isEmpty) return 0;

    if (exportedAt != null && !skipTimestampCheck) {
      final exportDate = DateTime.parse(exportedAt);
      final lastModified = _getLastModified();
      if (lastModified != null && lastModified.isAfter(exportDate)) {
        return -(lastModified.millisecondsSinceEpoch ~/ 1000);
      }
    }

    int count = 0;
    for (final item in data) {
      final friend = Friend()
        ..id = item['id'] as String
        ..name = item['name'] as String
        ..initials = item['initials'] as String
        ..location = item['location'] as String? ?? ''
        ..friendSince = item['friendSince'] as String? ?? ''
        ..birthday = item['birthday'] as String? ?? ''
        ..rhythmDays = item['rhythmDays'] as int? ?? 14
        ..primaryChannel = item['primaryChannel'] as String? ?? 'Signal'
        ..secondaryChannel = item['secondaryChannel'] as String? ?? 'Anruf'
        ..avatarColor = item['avatarColor'] as String? ?? 'teal'
        ..webLink = item['webLink'] as String? ?? ''
        ..webLinkLabel = item['webLinkLabel'] as String? ?? ''
        ..phone = item['phone'] as String? ?? ''
        ..email = item['email'] as String? ?? ''
        ..lastContact = item['lastContact'] != null
            ? DateTime.parse(item['lastContact'] as String)
            : null
        ..tags = (item['tags'] as List<dynamic>? ?? [])
            .map((t) => t.toString())
            .toList()
        ..friendCategory = item['friendCategory'] as String? ?? ''
        ..isHidden = item['isHidden'] as bool? ?? false
        ..contactLog = (item['contactLog'] as List<dynamic>? ?? [])
            .map(
              (e) => ContactEntry()
                ..description = e['description'] as String
                ..date = DateTime.parse(e['date'] as String)
                ..channel = e['channel'] as String,
            )
            .toList()
        ..notes = (item['notes'] as List<dynamic>? ?? [])
            .map(
              (n) => FriendNote()
                ..category = n['category'] as String
                ..text = n['text'] as String
                ..subText = n['subText'] as String? ?? ''
                ..createdAt = DateTime.parse(n['createdAt'] as String),
            )
            .toList();

      await saveFriend(friend);
      count++;
    }
    return count;
  }

  static Future<String?> exportToCsv() async {
    final friends = getAllFriends();
    final rows = <List<dynamic>>[
      [
        'id',
        'name',
        'initials',
        'location',
        'friendSince',
        'birthday',
        'rhythmDays',
        'primaryChannel',
        'secondaryChannel',
        'avatarColor',
        'phone',
        'email',
        'webLink',
        'webLinkLabel',
        'lastContact',
        'tags',
        'friendCategory',
      ],
      ...friends.map(
        (f) => [
          f.id,
          f.name,
          f.initials,
          f.location,
          f.friendSince,
          f.birthday,
          f.rhythmDays,
          f.primaryChannel,
          f.secondaryChannel,
          f.avatarColor,
          f.phone,
          f.email,
          f.webLink,
          f.webLinkLabel,
          f.lastContact?.toIso8601String() ?? '',
          f.tags.join(';'),
          f.friendCategory ?? '',
        ],
      ),
    ];

    final csvStr = csvlib.csv.encode(rows);
    final path = await FilePicker.saveFile(
      dialogTitle: 'Freunde als CSV exportieren',
      fileName: 'freunde_${DateTime.now().millisecondsSinceEpoch}.csv',
      bytes: utf8.encode(csvStr),
    );
    return path;
  }

  static Future<int?> importFromCsv() async {
    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['csv'],
      dialogTitle: 'Freunde aus CSV importieren',
      withData: true,
    );
    if (result == null || result.files.isEmpty) return null;

    final bytes = result.files.first.bytes;
    if (bytes == null) return null;

    final csvStr = utf8.decode(bytes);
    final rows = csvlib.csv.decode(csvStr);
    if (rows.length < 2) return 0;

    final header = rows.first.map((e) => e.toString()).toList();
    int count = 0;

    for (final row in rows.skip(1)) {
      if (row.isEmpty) continue;
      String val(String key) {
        final i = header.indexOf(key);
        return i >= 0 && i < row.length ? row[i].toString() : '';
      }

      final existing = _box.get(val('id'));
      final friend = existing ?? Friend();

      friend
        ..id = val('id').isNotEmpty
            ? val('id')
            : DateTime.now().millisecondsSinceEpoch.toString()
        ..name = val('name')
        ..initials = val('initials')
        ..location = val('location')
        ..friendSince = val('friendSince')
        ..birthday = val('birthday')
        ..rhythmDays = int.tryParse(val('rhythmDays')) ?? 14
        ..primaryChannel = val('primaryChannel')
        ..secondaryChannel = val('secondaryChannel')
        ..avatarColor = val('avatarColor')
        ..phone = val('phone')
        ..email = val('email')
        ..webLink = val('webLink')
        ..webLinkLabel = val('webLinkLabel')
        ..lastContact = val('lastContact').isNotEmpty
            ? DateTime.tryParse(val('lastContact'))
            : null;

      final tagsStr = val('tags');
      friend.tags = tagsStr.isNotEmpty
          ? tagsStr
                .split(';')
                .map((t) => t.trim())
                .where((t) => t.isNotEmpty)
                .toList()
          : (existing?.tags ?? []);
      friend.friendCategory = val('friendCategory');

      if (existing == null) {
        friend
          ..contactLog = []
          ..notes = [];
      }

      await saveFriend(friend);
      count++;
    }
    return count;
  }

  static String _serverUrl = 'http://10.0.0.15:8766';

  static Future<void> loadServerUrl() async {
    final prefs = await SharedPreferences.getInstance();
    _serverUrl = prefs.getString('server_url') ?? '';
  }

  static Future<void> saveServerUrl(String url) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('server_url', url);
    _serverUrl = url;
  }

  static String get serverUrl => _serverUrl;
  static bool get hasServer => _serverUrl.isNotEmpty;

  static Future<bool> syncToServer() async {
    try {
      debugPrint('Server URL: $_serverUrl');
      final testResponse = await http
          .get(Uri.parse('$_serverUrl/timestamp'))
          .timeout(const Duration(seconds: 5));
      debugPrint('Test response: ${testResponse.statusCode}');
      final friends = getAllFriends();
      final data = friends
          .map(
            (f) => {
              'id': f.id,
              'name': f.name,
              'initials': f.initials,
              'location': f.location,
              'friendSince': f.friendSince,
              'birthday': f.birthday,
              'rhythmDays': f.rhythmDays,
              'primaryChannel': f.primaryChannel,
              'secondaryChannel': f.secondaryChannel,
              'avatarColor': f.avatarColor,
              'webLink': f.webLink,
              'webLinkLabel': f.webLinkLabel,
              'phone': f.phone,
              'email': f.email,
              'lastContact': f.lastContact?.toIso8601String(),
              'tags': f.tags,
              'friendCategory': f.friendCategory ?? '',
              'isHidden': f.isHidden,
              'contactLog': f.contactLog
                  .map(
                    (e) => {
                      'description': e.description,
                      'date': e.date.toIso8601String(),
                      'channel': e.channel,
                    },
                  )
                  .toList(),
              'notes': f.notes
                  .map(
                    (n) => {
                      'category': n.category,
                      'text': n.text,
                      'subText': n.subText,
                      'createdAt': n.createdAt.toIso8601String(),
                    },
                  )
                  .toList(),
            },
          )
          .toList();

      final response = await http
          .post(
            Uri.parse('$_serverUrl/freunde'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(data),
          )
          .timeout(const Duration(seconds: 10));

      return response.statusCode == 200;
    } catch (e) {
      debugPrint('Sync-Fehler: $e');
      return false;
    }
  }

  static Future<int?> syncFromServer() async {
    try {
      final response = await http
          .get(Uri.parse('$_serverUrl/freunde'))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode != 200) return null;

      final List<dynamic> data = jsonDecode(response.body);
      if (data.isEmpty) return 0;

      int count = 0;
      for (final item in data) {
        final existing = _box.get(item['id'] as String);
        final friend = existing ?? Friend();

        friend
          ..id = item['id'] as String
          ..name = item['name'] as String
          ..initials = item['initials'] as String
          ..location = item['location'] as String? ?? ''
          ..friendSince = item['friendSince'] as String? ?? ''
          ..birthday = item['birthday'] as String? ?? ''
          ..rhythmDays = item['rhythmDays'] as int? ?? 14
          ..primaryChannel = item['primaryChannel'] as String? ?? 'Signal'
          ..secondaryChannel = item['secondaryChannel'] as String? ?? 'Anruf'
          ..avatarColor = item['avatarColor'] as String? ?? 'teal'
          ..webLink = item['webLink'] as String? ?? ''
          ..webLinkLabel = item['webLinkLabel'] as String? ?? ''
          ..phone = item['phone'] as String? ?? ''
          ..email = item['email'] as String? ?? ''
          ..tags = (item['tags'] as List<dynamic>? ?? [])
              .map((t) => t.toString())
              .toList()
          ..friendCategory = item['friendCategory'] as String? ?? ''
          ..isHidden = item['isHidden'] as bool? ?? false
          ..lastContact = item['lastContact'] != null
              ? DateTime.parse(item['lastContact'] as String)
              : null
          ..contactLog = (item['contactLog'] as List<dynamic>? ?? [])
              .map(
                (e) => ContactEntry()
                  ..description = e['description'] as String
                  ..date = DateTime.parse(e['date'] as String)
                  ..channel = e['channel'] as String,
              )
              .toList()
          ..notes = (item['notes'] as List<dynamic>? ?? [])
              .map(
                (n) => FriendNote()
                  ..category = n['category'] as String
                  ..text = n['text'] as String
                  ..subText = n['subText'] as String? ?? ''
                  ..createdAt = DateTime.parse(n['createdAt'] as String),
              )
              .toList();

        await saveFriend(friend);
        count++;
      }
      return count;
    } catch (_) {
      return null;
    }
  }

  static Future<DateTime?> getServerTimestamp() async {
    try {
      final response = await http
          .get(Uri.parse('$_serverUrl/timestamp'))
          .timeout(const Duration(seconds: 5));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final ts = data['timestamp'] as double;
        return DateTime.fromMillisecondsSinceEpoch((ts * 1000).toInt());
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  static List<Map<String, dynamic>> getDueVorhaben() {
    final today = DateTime.now();
    final result = <Map<String, dynamic>>[];
    for (final friend in getAllFriends()) {
      for (final note in friend.notes) {
        if (note.category == 'Erinnerung' &&
            note.reminderDate != null &&
            !note.reminderDate!.isAfter(today)) {
          result.add({'friend': friend, 'note': note});
        }
      }
    }
    return result;
  }

  static const String _webdavUrlKey = 'webdav_url';
  static const String _webdavUserKey = 'webdav_user';
  static const String _webdavPasswordKey = 'webdav_password';
  static const String _webdavPathKey = 'webdav_path';

  static Future<Map<String, String>> getWebdavConfig() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'url': prefs.getString(_webdavUrlKey) ?? '',
      'user': prefs.getString(_webdavUserKey) ?? '',
      'password': prefs.getString(_webdavPasswordKey) ?? '',
      'path': prefs.getString(_webdavPathKey) ?? '/freundschafts_manager/',
    };
  }

  static Future<void> saveWebdavConfig({
    required String url,
    required String user,
    required String password,
    required String path,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_webdavUrlKey, url);
    await prefs.setString(_webdavUserKey, user);
    await prefs.setString(_webdavPasswordKey, password);
    await prefs.setString(_webdavPathKey, path);
  }

  static Future<bool> syncToWebdav() async {
    try {
      final config = await getWebdavConfig();
      if (config['url']!.isEmpty) return false;

      final client = webdav.newClient(
        config['url']!,
        user: config['user']!,
        password: config['password']!,
        debug: false,
      );

      final friends = getAllFriends();
      final data = friends
          .map(
            (f) => {
              'id': f.id,
              'name': f.name,
              'initials': f.initials,
              'location': f.location,
              'friendSince': f.friendSince,
              'birthday': f.birthday,
              'rhythmDays': f.rhythmDays,
              'primaryChannel': f.primaryChannel,
              'secondaryChannel': f.secondaryChannel,
              'avatarColor': f.avatarColor,
              'webLink': f.webLink,
              'webLinkLabel': f.webLinkLabel,
              'phone': f.phone,
              'email': f.email,
              'lastContact': f.lastContact?.toIso8601String(),
              'tags': f.tags,
              'friendCategory': f.friendCategory ?? '',
              'isHidden': f.isHidden,
              'contactLog': f.contactLog
                  .map(
                    (e) => {
                      'description': e.description,
                      'date': e.date.toIso8601String(),
                      'channel': e.channel,
                    },
                  )
                  .toList(),
              'notes': f.notes
                  .map(
                    (n) => {
                      'category': n.category,
                      'text': n.text,
                      'subText': n.subText,
                      'createdAt': n.createdAt.toIso8601String(),
                      'reminderDate': n.reminderDate?.toIso8601String(),
                    },
                  )
                  .toList(),
            },
          )
          .toList();

      final json = jsonEncode(data);
      final bytes = utf8.encode(json);

      try {
        await client.mkdir(config['path']!);
      } catch (_) {}

      await client.write(
        '${config['path']}freunde_backup.json',
        Uint8List.fromList(bytes),
      );
      return true;
    } catch (e) {
      debugPrint('WebDAV Sync-Fehler: $e');
      return false;
    }
  }

  static Future<int?> syncFromWebdav() async {
    try {
      final config = await getWebdavConfig();
      if (config['url']!.isEmpty) return null;

      final client = webdav.newClient(
        config['url']!,
        user: config['user']!,
        password: config['password']!,
        debug: false,
      );

      final bytes = await client.read('${config['path']}freunde_backup.json');
      final json = utf8.decode(bytes);
      final List<dynamic> data = jsonDecode(json);

      int count = 0;
      for (final item in data) {
        final existing = _box.get(item['id'] as String);
        final friend = existing ?? Friend();

        friend
          ..id = item['id'] as String
          ..name = item['name'] as String
          ..initials = item['initials'] as String
          ..location = item['location'] as String? ?? ''
          ..friendSince = item['friendSince'] as String? ?? ''
          ..birthday = item['birthday'] as String? ?? ''
          ..rhythmDays = item['rhythmDays'] as int? ?? 14
          ..primaryChannel = item['primaryChannel'] as String? ?? 'Signal'
          ..secondaryChannel = item['secondaryChannel'] as String? ?? 'Anruf'
          ..avatarColor = item['avatarColor'] as String? ?? 'teal'
          ..webLink = item['webLink'] as String? ?? ''
          ..webLinkLabel = item['webLinkLabel'] as String? ?? ''
          ..phone = item['phone'] as String? ?? ''
          ..email = item['email'] as String? ?? ''
          ..tags = (item['tags'] as List<dynamic>? ?? [])
              .map((t) => t.toString())
              .toList()
          ..friendCategory = item['friendCategory'] as String? ?? ''
          ..isHidden = item['isHidden'] as bool? ?? false
          ..lastContact = item['lastContact'] != null
              ? DateTime.parse(item['lastContact'] as String)
              : null
          ..contactLog = (item['contactLog'] as List<dynamic>? ?? [])
              .map(
                (e) => ContactEntry()
                  ..description = e['description'] as String
                  ..date = DateTime.parse(e['date'] as String)
                  ..channel = e['channel'] as String,
              )
              .toList()
          ..notes = (item['notes'] as List<dynamic>? ?? [])
              .map(
                (n) => FriendNote()
                  ..category = n['category'] as String
                  ..text = n['text'] as String
                  ..subText = n['subText'] as String? ?? ''
                  ..createdAt = DateTime.parse(n['createdAt'] as String)
                  ..reminderDate = n['reminderDate'] != null
                      ? DateTime.parse(n['reminderDate'] as String)
                      : null,
              )
              .toList();

        await saveFriend(friend);
        count++;
      }
      return count;
    } catch (e) {
      debugPrint('WebDAV Import-Fehler: $e');
      return null;
    }
  }

  static const String _pinTimeoutKey = 'pin_timeout';
  static const String _showHiddenKey = 'show_hidden';

  static Future<int> getPinTimeout() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_pinTimeoutKey) ?? 0;
  }

  static Future<void> savePinTimeout(int seconds) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_pinTimeoutKey, seconds);
  }

  static Future<bool> getShowHidden() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_showHiddenKey) ?? false;
  }

  static Future<void> saveShowHidden(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_showHiddenKey, value);
  }

  static DateTime? _getLastModified() {
    DateTime? latest;
    for (final friend in getAllFriends()) {
      if (friend.lastContact != null) {
        if (latest == null || friend.lastContact!.isAfter(latest)) {
          latest = friend.lastContact;
        }
      }
    }
    return latest;
  }

  static Future<String?> exportSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final settings = {
      'exportedAt': DateTime.now().toIso8601String(),
      'server_url': prefs.getString('server_url') ?? '',
      'webdav_url': prefs.getString('webdav_url') ?? '',
      'webdav_user': prefs.getString('webdav_user') ?? '',
      'webdav_password': prefs.getString('webdav_password') ?? '',
      'webdav_path': prefs.getString('webdav_path') ?? '',
      'pin_timeout': prefs.getInt('pin_timeout') ?? 0,
    };
    final json = jsonEncode(settings);
    final path = await FilePicker.saveFile(
      dialogTitle: 'Einstellungen exportieren',
      fileName: 'freundschafts_manager_einstellungen.json',
      bytes: utf8.encode(json),
    );
    return path;
  }

  static Future<bool> importSettings() async {
    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['json'],
      dialogTitle: 'Einstellungen importieren',
      withData: true,
    );
    if (result == null || result.files.isEmpty) return false;
    final bytes = result.files.first.bytes;
    if (bytes == null) return false;

    final json = utf8.decode(bytes);
    final Map<String, dynamic> settings = jsonDecode(json);
    final prefs = await SharedPreferences.getInstance();

    if (settings.containsKey('server_url'))
      await prefs.setString('server_url', settings['server_url'] as String);
    if (settings.containsKey('webdav_url'))
      await prefs.setString('webdav_url', settings['webdav_url'] as String);
    if (settings.containsKey('webdav_user'))
      await prefs.setString('webdav_user', settings['webdav_user'] as String);
    if (settings.containsKey('webdav_password'))
      await prefs.setString(
        'webdav_password',
        settings['webdav_password'] as String,
      );
    if (settings.containsKey('webdav_path'))
      await prefs.setString('webdav_path', settings['webdav_path'] as String);
    if (settings.containsKey('pin_timeout'))
      await prefs.setInt('pin_timeout', settings['pin_timeout'] as int);

    // Server URL auch in memory aktualisieren
    _serverUrl = prefs.getString('server_url') ?? '';
    return true;
  }

  static Future<void> resetApp() async {
    // Alle Freunde löschen
    await _box.clear();
    // Alle Einstellungen löschen
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    // Sample data flag zurücksetzen
    // PIN löschen
    await AuthService.deletePin();
  }
}
