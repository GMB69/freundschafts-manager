import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/friend.dart';
import '../app_theme.dart';

class FriendCardWidget extends StatelessWidget {
  final Friend friend;
  final VoidCallback onTap;

  const FriendCardWidget({
    super.key,
    required this.friend,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final status = friend.statusColor;
    final counterColor = AppTheme.counterColor(status);
    final lastContactText = _buildLastContactText();

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              _Avatar(friend: friend),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      friend.name,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF2C2C2A),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      lastContactText,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.grey,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    _ChannelPills(friend: friend),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              _Counter(days: friend.daysSinceContact, color: counterColor),
            ],
          ),
        ),
      ),
    );
  }

  String _buildLastContactText() {
    final meeting = friend.nextMeeting;
    if (meeting != null) {
      final fmt = DateFormat('dd.MM.yyyy');
      return 'Geplant: ${meeting.description} · ${fmt.format(meeting.date)}';
    }
    if (friend.lastContact == null) return 'Noch kein Kontakt';
    final formatter = DateFormat('dd.MM');
    // Neuesten echten (nicht geplanten) Log-Eintrag nach Datum sortiert nehmen
    final realLogs =
        friend.contactLog.where((e) => e.channel != 'Geplant').toList()
          ..sort((a, b) => b.date.compareTo(a.date));
    if (realLogs.isNotEmpty) {
      final dateStr = formatter.format(realLogs.first.date);
      return 'Zuletzt: ${realLogs.first.description} · $dateStr';
    }
    return 'Zuletzt: ${formatter.format(friend.lastContact!)}';
  }
}

class _Avatar extends StatelessWidget {
  final Friend friend;
  const _Avatar({required this.friend});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        color: (friend.friendCategory ?? '').isNotEmpty
            ? AppTheme.categoryColorLight(friend.friendCategory!)
            : AppTheme.avatarBackground(friend.avatarColor),
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Text(
          friend.calculatedInitials,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: (friend.friendCategory ?? '').isNotEmpty
                ? AppTheme.categoryColor(friend.friendCategory!)
                : AppTheme.avatarForeground(friend.avatarColor),
          ),
        ),
      ),
    );
  }
}

class _ChannelPills extends StatelessWidget {
  final Friend friend;
  const _ChannelPills({required this.friend});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _Pill(label: friend.primaryChannel),
        const SizedBox(width: 4),
        _Pill(label: friend.secondaryChannel),
      ],
    );
  }
}

class _Pill extends StatelessWidget {
  final String label;
  const _Pill({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: const Color(0x26000000), width: 0.5),
      ),
      child: Text(
        label,
        style: const TextStyle(fontSize: 10, color: AppTheme.grey),
      ),
    );
  }
}

class _Counter extends StatelessWidget {
  final int days;
  final Color color;
  const _Counter({required this.days, required this.color});

  @override
  Widget build(BuildContext context) {
    final String displayDays;
    if (days == 9999) {
      displayDays = '?';
    } else if (days < 0) {
      displayDays = '\u2212${(-days).toString()}'; // Unicode minus
    } else {
      displayDays = days.toString();
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          displayDays,
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w500,
            color: color,
          ),
        ),
        Text(
          'Tage',
          style: TextStyle(fontSize: 10, color: color.withValues(alpha: 0.7)),
        ),
      ],
    );
  }
}
