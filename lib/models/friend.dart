import 'package:hive/hive.dart';

part 'friend.g.dart';

@HiveType(typeId: 0)
class Friend extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String name;

  @HiveField(2)
  late String initials; // deprecated – wird automatisch aus Name berechnet

  @HiveField(3)
  late String location;

  @HiveField(4)
  late String friendSince; // deprecated – nicht mehr verwendet

  @HiveField(5)
  late String birthday; // z.B. "03.04"

  @HiveField(6)
  late int rhythmDays; // Kontaktrhythmus in Tagen

  @HiveField(7)
  late String primaryChannel; // z.B. "Signal", "Mail"

  @HiveField(8)
  late String secondaryChannel; // z.B. "Anruf", "SMS"

  @HiveField(9)
  late String avatarColor; // z.B. "coral", "teal", "purple"

  @HiveField(10)
  late String webLink; // optional, kann leer sein

  @HiveField(11)
  late String webLinkLabel; // z.B. "Band-Website"

  @HiveField(12)
  late DateTime? lastContact; // null = noch nie

  @HiveField(13)
  late List<ContactEntry> contactLog;

  @HiveField(14)
  late List<FriendNote> notes;

  @HiveField(15)
  late String phone; // Telefonnummer, kann leer sein

  @HiveField(16)
  late String email; // E-Mail, kann leer sein

  @HiveField(17)
  late List<String> tags;

  @HiveField(18)
  String? friendCategory;

  @HiveField(19)
  bool isHidden = false;

  /// Nächstes geplantes Treffen (ContactEntry mit channel == 'Geplant' und Datum in der Zukunft oder heute)
  ContactEntry? get nextMeeting {
    final today = DateTime.now();
    final todayDate = DateTime(today.year, today.month, today.day);
    final upcoming = contactLog.where((e) {
      if (e.channel != 'Geplant') return false;
      final d = DateTime(e.date.year, e.date.month, e.date.day);
      return !d.isBefore(todayDate);
    }).toList();
    if (upcoming.isEmpty) return null;
    upcoming.sort((a, b) => a.date.compareTo(b.date));
    return upcoming.first;
  }

  /// Tage seit letztem Kontakt (negativ = Tage bis geplantem Treffen)
  int get daysSinceContact {
    final meeting = nextMeeting;
    if (meeting != null) {
      final today = DateTime.now();
      final todayDate = DateTime(today.year, today.month, today.day);
      final meetingDate = DateTime(
        meeting.date.year,
        meeting.date.month,
        meeting.date.day,
      );
      return todayDate.difference(meetingDate).inDays;
    }

    // Kein zukünftiges Treffen – prüfe ob ein vergangener Geplant-Eintrag
    // neuerer als lastContact ist (Treffen hat stattgefunden aber wurde nicht markiert)
    final today = DateTime.now();
    final todayDate = DateTime(today.year, today.month, today.day);
    final pastMeetings = contactLog.where((e) {
      if (e.channel != 'Geplant') return false;
      final d = DateTime(e.date.year, e.date.month, e.date.day);
      return d.isBefore(todayDate);
    }).toList();

    if (pastMeetings.isNotEmpty) {
      pastMeetings.sort((a, b) => b.date.compareTo(a.date));
      final latestPastMeeting = pastMeetings.first.date;
      // Nehme das neuere Datum: vergangenes Treffen oder lastContact
      final effectiveLastContact = lastContact == null
          ? latestPastMeeting
          : latestPastMeeting.isAfter(lastContact!)
          ? latestPastMeeting
          : lastContact!;
      return DateTime.now().difference(effectiveLastContact).inDays;
    }

    if (lastContact == null) return 9999;
    return DateTime.now().difference(lastContact!).inDays;
  }

  bool get isOverdue => nextMeeting == null && daysSinceContact > rhythmDays;

  bool get isDueSoon {
    if (nextMeeting != null) return false;
    final daysRemaining = rhythmDays - daysSinceContact;
    return daysRemaining >= 0 && daysRemaining <= 7;
  }

  String get statusColor {
    if (nextMeeting != null) return 'planned';
    if (isOverdue) return 'red';
    if (isDueSoon) return 'soon';
    return 'green';
  }

  String get calculatedInitials {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
    } else if (parts.isNotEmpty && parts.first.isNotEmpty) {
      return parts.first[0].toUpperCase();
    }
    return '?';
  }
}

@HiveType(typeId: 1)
class ContactEntry extends HiveObject {
  @HiveField(0)
  late String description; // z.B. "Anruf · 35 Min"

  @HiveField(1)
  late DateTime date;

  @HiveField(2)
  late String channel; // z.B. "Signal"
}

@HiveType(typeId: 2)
class FriendNote extends HiveObject {
  @HiveField(0)
  late String category; // z.B. "Geburtstag", "Geschenkidee"

  @HiveField(1)
  late String text;

  @HiveField(2)
  late String subText; // optional, kann leer sein

  @HiveField(3)
  late DateTime createdAt;

  @HiveField(4)
  DateTime? reminderDate;
}
