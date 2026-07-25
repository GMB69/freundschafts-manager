import 'lock_screen.dart';
import 'package:flutter/material.dart';
import '../models/friend.dart';
import '../services/database_service.dart';
import '../app_theme.dart';
import '../widgets/friend_card.dart';
import 'detail_screen.dart';
import 'notes_screen.dart';
import 'reminders_screen.dart';
import 'edit_friend_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  int _currentTab = 0;

  DateTime? _pausedAt;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) async {
    if (state == AppLifecycleState.paused) {
      _pausedAt = DateTime.now();
    } else if (state == AppLifecycleState.resumed) {
      if (_pausedAt != null) {
        final timeout = await DatabaseService.getPinTimeout();
        final elapsed = DateTime.now().difference(_pausedAt!).inSeconds;
        if (elapsed >= timeout) {
          if (mounted) {
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (_) => LockScreen()),
              (route) => false,
            );
          }
        }
        _pausedAt = null;
      }
    }
  }

  void _reload() => setState(() {});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentTab,
        children: [
          _FriendsTab(onReload: _reload),
          RemindersScreen(onReload: _reload),
          NotesScreen(onReload: _reload),
          SettingsScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentTab,
        backgroundColor: Colors.white,
        indicatorColor: AppTheme.purpleLight,
        onDestinationSelected: (i) => setState(() => _currentTab = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.people_outline),
            selectedIcon: Icon(Icons.people, color: AppTheme.purple),
            label: 'Freunde',
          ),
          NavigationDestination(
            icon: Icon(Icons.notifications_outlined),
            selectedIcon: Icon(Icons.notifications, color: AppTheme.purple),
            label: 'Erinnerungen',
          ),
          NavigationDestination(
            icon: Icon(Icons.notes_outlined),
            selectedIcon: Icon(Icons.notes, color: AppTheme.purple),
            label: 'Notizen',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings, color: AppTheme.purple),
            label: 'Einstellungen',
          ),
        ],
      ),
      floatingActionButton: _currentTab == 0
          ? FloatingActionButton(
              backgroundColor: AppTheme.purple,
              foregroundColor: Colors.white,
              onPressed: () async {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const EditFriendScreen()),
                );
                if (result == true) _reload();
              },
              child: const Icon(Icons.person_add),
            )
          : null,
    );
  }
}

class _FriendsTab extends StatefulWidget {
  final VoidCallback onReload;
  const _FriendsTab({required this.onReload});

  @override
  State<_FriendsTab> createState() => _FriendsTabState();
}

class _FriendsTabState extends State<_FriendsTab> {
  String _search = '';
  bool _searching = false;
  String _filterTag = '';
  bool _sortAlpha = false;
  String _filterCategory = '';
  String _filterRegion = '';
  int _filterMode = 1; // 0=alle, 1=nur aktive, 2=nur passive

  @override
  void initState() {
    super.initState();
    DatabaseService.getShowHidden().then(
      (v) => setState(() => _filterMode = v ? 0 : 1),
    );
  }

  void _cycleFilter() async {
    final newMode = (_filterMode + 1) % 3;
    setState(() => _filterMode = newMode);
    await DatabaseService.saveShowHidden(newMode == 0);
  }

  Future<void> _toggleHidden(Friend friend) async {
    friend.isHidden = !friend.isHidden;
    await friend.save();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final showHidden = _filterMode != 1;
    final onlyHidden = _filterMode == 2;
    final overdue = DatabaseService.getOverdueFriends(
      showHidden: showHidden,
      onlyHidden: onlyHidden,
    );
    final soon = DatabaseService.getDueSoonFriends(
      showHidden: showHidden,
      onlyHidden: onlyHidden,
    );
    final onTrack = DatabaseService.getOnTrackFriends(
      showHidden: showHidden,
      onlyHidden: onlyHidden,
    );
    final overdueCount = overdue.length;
    final soonCount = soon.length;

    final allFriends = [...overdue, ...soon, ...onTrack];
    List<Friend>? filtered;
    if (_search.isNotEmpty ||
        _filterTag.isNotEmpty ||
        _filterCategory.isNotEmpty ||
        _filterRegion.isNotEmpty ||
        _sortAlpha) {
      filtered = allFriends.where((f) {
        final matchSearch =
            _search.isEmpty ||
            f.name.toLowerCase().contains(_search.toLowerCase());
        final matchTag = _filterTag.isEmpty || f.tags.contains(_filterTag);
        final matchCategory =
            _filterCategory.isEmpty ||
            (f.friendCategory ?? '') == _filterCategory;
        final matchRegion =
            _filterRegion.isEmpty || f.location == _filterRegion;
        final matchHidden = _filterMode == 0
            ? true
            : _filterMode == 1
            ? !f.isHidden
            : f.isHidden;
        return matchSearch &&
            matchTag &&
            matchCategory &&
            matchRegion &&
            matchHidden;
      }).toList();
      if (_sortAlpha) {
        filtered.sort((a, b) => a.name.compareTo(b.name));
      } else {
        filtered.sort(
          (a, b) => b.daysSinceContact.compareTo(a.daysSinceContact),
        );
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: _searching
            ? TextField(
                autofocus: true,
                decoration: const InputDecoration(
                  hintText: 'Name suchen...',
                  border: InputBorder.none,
                  hintStyle: TextStyle(color: AppTheme.grey),
                ),
                style: const TextStyle(fontSize: 16),
                onChanged: (v) => setState(() => _search = v),
              )
            : const Text('Freunde'),
        actions: [
          IconButton(
            icon: Icon(
              _filterMode == 0 ? Icons.visibility : Icons.visibility_off,
              color: _filterMode == 0
                  ? null
                  : _filterMode == 1
                  ? AppTheme.plannedBlue
                  : AppTheme.purple,
            ),
            tooltip: _filterMode == 0
                ? 'Alle angezeigt'
                : _filterMode == 1
                ? 'Nur Aktive'
                : 'Nur Passive',
            onPressed: _cycleFilter,
          ),
          IconButton(
            icon: Icon(_sortAlpha ? Icons.sort_by_alpha : Icons.access_time),
            tooltip: _sortAlpha ? 'Alphabetisch' : 'Nach Dringlichkeit',
            onPressed: () => setState(() => _sortAlpha = !_sortAlpha),
          ),
          PopupMenuButton<String>(
            icon: Icon(
              Icons.people_outline,
              color: _filterCategory.isNotEmpty ? AppTheme.purple : null,
            ),
            tooltip: 'Nach Kategorie filtern',
            onSelected: (v) =>
                setState(() => _filterCategory = v == _filterCategory ? '' : v),
            itemBuilder: (_) => [
              const PopupMenuItem(value: '', child: Text('Alle anzeigen')),
              ...AppTheme.friendCategories.keys.map(
                (cat) => PopupMenuItem(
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
                      if (_filterCategory == cat)
                        const Icon(
                          Icons.check,
                          size: 16,
                          color: AppTheme.purple,
                        ),
                      if (_filterCategory == cat) const SizedBox(width: 6),
                      Text(cat),
                    ],
                  ),
                ),
              ),
            ],
          ),
          PopupMenuButton<String>(
            icon: Icon(
              Icons.public,
              color: _filterRegion.isNotEmpty ? AppTheme.purple : null,
            ),
            tooltip: 'Nach Region filtern',
            onSelected: (v) =>
                setState(() => _filterRegion = v == _filterRegion ? '' : v),
            itemBuilder: (_) {
              final allRegions =
                  DatabaseService.getAllFriends()
                      .map((f) => f.location)
                      .where((l) => l.isNotEmpty)
                      .toSet()
                      .toList()
                    ..sort();
              return [
                const PopupMenuItem(value: '', child: Text('Alle anzeigen')),
                ...allRegions.map(
                  (r) => PopupMenuItem(
                    value: r,
                    child: Row(
                      children: [
                        if (_filterRegion == r)
                          const Icon(
                            Icons.check,
                            size: 16,
                            color: AppTheme.purple,
                          ),
                        if (_filterRegion == r) const SizedBox(width: 6),
                        Text(r),
                      ],
                    ),
                  ),
                ),
              ];
            },
          ),
          PopupMenuButton<String>(
            icon: Icon(
              Icons.filter_list,
              color: _filterTag.isNotEmpty ? AppTheme.purple : null,
            ),
            tooltip: 'Nach Tag filtern',
            onSelected: (v) =>
                setState(() => _filterTag = v == _filterTag ? '' : v),
            itemBuilder: (_) {
              final allTags =
                  DatabaseService.getAllFriends()
                      .expand((f) => f.tags)
                      .toSet()
                      .toList()
                    ..sort();
              return [
                const PopupMenuItem(value: '', child: Text('Alle anzeigen')),
                ...allTags.map(
                  (t) => PopupMenuItem(
                    value: t,
                    child: Row(
                      children: [
                        if (_filterTag == t)
                          const Icon(
                            Icons.check,
                            size: 16,
                            color: AppTheme.purple,
                          ),
                        if (_filterTag == t) const SizedBox(width: 6),
                        Text(t),
                      ],
                    ),
                  ),
                ),
              ];
            },
          ),
          IconButton(
            icon: Icon(_searching ? Icons.close : Icons.search),
            onPressed: () => setState(() {
              _searching = !_searching;
              if (!_searching) _search = '';
            }),
          ),
        ],
      ),
      backgroundColor: AppTheme.greyLight,
      body: filtered != null
          ? filtered.isEmpty
                ? const Center(
                    child: Text(
                      'Kein Freund gefunden.',
                      style: TextStyle(color: AppTheme.grey, fontSize: 15),
                    ),
                  )
                : Builder(
                    builder: (context) {
                      final list = filtered!;
                      return ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 80),
                        itemCount: list.length,
                        itemBuilder: (context, index) =>
                            _dismissibleCard(list[index]),
                      );
                    },
                  )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 80),
              children: [
                if (overdue.isNotEmpty) ...[
                  _SectionLabel(text: 'Überfällig', color: AppTheme.redColor),
                  ...overdue.map((f) => _dismissibleCard(f)),
                ],
                if (soon.isNotEmpty) ...[
                  _SectionLabel(
                    text: 'Demnächst fällig',
                    color: AppTheme.purple,
                    suffix: '(7 Tage)',
                  ),
                  ...soon.map((f) => _dismissibleCard(f)),
                ],
                if (onTrack.isNotEmpty) ...[
                  _SectionLabel(text: 'Gut im Rhythmus', color: AppTheme.teal),
                  ...onTrack.map((f) => _dismissibleCard(f)),
                ],
                if (overdue.isEmpty && soon.isEmpty && onTrack.isEmpty)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.only(top: 80),
                      child: Text(
                        'Noch keine Freunde eingetragen.\nTippe auf + um zu beginnen!',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: AppTheme.grey, fontSize: 15),
                      ),
                    ),
                  ),
              ],
            ),
    );
  }

  void _openDetail(BuildContext context, Friend friend) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => DetailScreen(friend: friend)),
    );
    widget.onReload();
  }

  Widget _dismissibleCard(Friend f) {
    return Dismissible(
      key: ValueKey(f.id),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) async {
        await _toggleHidden(f);
        final label = f.isHidden ? 'ausgeblendet' : 'wieder angezeigt';
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('${f.name} $label'),
              duration: const Duration(seconds: 3),
              action: SnackBarAction(
                label: 'Rückgängig',
                onPressed: () => _toggleHidden(f),
              ),
            ),
          );
        }
        return false; // Karte bleibt in der Liste (nur Flag geändert)
      },
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: f.isHidden ? AppTheme.teal : AppTheme.grey,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(
          f.isHidden ? Icons.visibility : Icons.visibility_off,
          color: Colors.white,
        ),
      ),
      child: FriendCardWidget(friend: f, onTap: () => _openDetail(context, f)),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  final Color color;
  final String? suffix;

  const _SectionLabel({required this.text, required this.color, this.suffix});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 8),
      child: Row(
        children: [
          Text(
            text.toUpperCase(),
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: color,
              letterSpacing: 0.6,
            ),
          ),
          if (suffix != null) ...[
            const SizedBox(width: 6),
            Text(
              suffix!,
              style: const TextStyle(fontSize: 11, color: AppTheme.grey),
            ),
          ],
        ],
      ),
    );
  }
}
