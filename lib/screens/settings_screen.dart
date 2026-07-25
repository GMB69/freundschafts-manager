import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import '../services/database_service.dart';
import '../app_theme.dart';
import 'import_contacts_screen.dart';
import 'import_birthdays_screen.dart';
import 'package:http/http.dart' as http;
import 'package:webdav_client/webdav_client.dart' as webdav;
import '../services/auth_service.dart';
import 'lock_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String _version = '';

  @override
  void initState() {
    super.initState();
    PackageInfo.fromPlatform().then((info) {
      setState(() => _version = info.version);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.greyLight,
      appBar: AppBar(title: const Text('Einstellungen')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _SectionHeader(
            title: 'Server-Sync (Heimnetz: Samba, NAS, Raspberry Pi)',
          ),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.dns_outlined, color: AppTheme.grey),
                  title: const Text('Server-URL'),
                  subtitle: Text(
                    DatabaseService.serverUrl.isNotEmpty
                        ? DatabaseService.serverUrl
                        : 'Nicht konfiguriert',
                    style: TextStyle(
                      color: DatabaseService.hasServer
                          ? AppTheme.teal
                          : AppTheme.grey,
                    ),
                  ),
                  trailing: const Icon(
                    Icons.edit_outlined,
                    color: AppTheme.grey,
                  ),
                  onTap: () => _editServerUrl(context),
                ),
                if (DatabaseService.hasServer) ...[
                  const Divider(height: 0.5, thickness: 0.5),
                  ListTile(
                    leading: const Icon(
                      Icons.cloud_upload_outlined,
                      color: AppTheme.teal,
                    ),
                    title: const Text('Auf Server sichern'),
                    subtitle: const Text('Daten an Server senden'),
                    trailing: const Icon(
                      Icons.chevron_right,
                      color: AppTheme.grey,
                    ),
                    onTap: () => _syncToServer(context),
                  ),
                  const Divider(height: 0.5, thickness: 0.5),
                  ListTile(
                    leading: const Icon(
                      Icons.cloud_download_outlined,
                      color: AppTheme.purple,
                    ),
                    title: const Text('Vom Server laden'),
                    subtitle: const Text('Daten vom Server holen'),
                    trailing: const Icon(
                      Icons.chevron_right,
                      color: AppTheme.grey,
                    ),
                    onTap: () => _syncFromServer(context),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
          _SectionHeader(title: 'Cloud-Sync (Owncloud, Nextcloud)'),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(
                    Icons.cloud_outlined,
                    color: AppTheme.blue,
                  ),
                  title: const Text('WebDAV konfigurieren'),
                  subtitle: FutureBuilder<Map<String, String>>(
                    future: DatabaseService.getWebdavConfig(),
                    builder: (context, snapshot) {
                      final url = snapshot.data?['url'] ?? '';
                      return Text(
                        url.isNotEmpty ? url : 'Nicht konfiguriert',
                        style: TextStyle(
                          color: url.isNotEmpty ? AppTheme.teal : AppTheme.grey,
                        ),
                      );
                    },
                  ),
                  trailing: const Icon(
                    Icons.edit_outlined,
                    color: AppTheme.grey,
                  ),
                  onTap: () => _editWebdavConfig(context),
                ),
                const Divider(height: 0.5, thickness: 0.5),
                ListTile(
                  leading: const Icon(
                    Icons.cloud_upload_outlined,
                    color: AppTheme.teal,
                  ),
                  title: const Text('Auf Owncloud sichern'),
                  subtitle: const Text('Daten an Owncloud/Nextcloud senden'),
                  trailing: const Icon(
                    Icons.chevron_right,
                    color: AppTheme.grey,
                  ),
                  onTap: () => _syncToWebdav(context),
                ),
                const Divider(height: 0.5, thickness: 0.5),
                ListTile(
                  leading: const Icon(
                    Icons.cloud_download_outlined,
                    color: AppTheme.purple,
                  ),
                  title: const Text('Von Owncloud laden'),
                  subtitle: const Text('Daten von Owncloud/Nextcloud holen'),
                  trailing: const Icon(
                    Icons.chevron_right,
                    color: AppTheme.grey,
                  ),
                  onTap: () => _syncFromWebdav(context),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _SectionHeader(title: 'Importieren'),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(
                    Icons.contacts_outlined,
                    color: AppTheme.purple,
                  ),
                  title: const Text('Freunde importieren'),
                  subtitle: const Text(
                    'Aus dem Telefonbuch auswählen und importieren',
                  ),
                  trailing: const Icon(
                    Icons.chevron_right,
                    color: AppTheme.grey,
                  ),
                  onTap: () async {
                    final result = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ImportContactsScreen(),
                      ),
                    );
                    if (result == true) setState(() {});
                  },
                ),
                const Divider(height: 0.5, thickness: 0.5),
                ListTile(
                  leading: const Icon(
                    Icons.cake_outlined,
                    color: AppTheme.amber,
                  ),
                  title: const Text('Geburtstage importieren'),
                  subtitle: const Text(
                    'Aus einem Kalender auswählen und zuweisen',
                  ),
                  trailing: const Icon(
                    Icons.chevron_right,
                    color: AppTheme.grey,
                  ),
                  onTap: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ImportBirthdaysScreen(),
                      ),
                    );
                    setState(() {});
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _SectionHeader(title: 'Lokale Sicherung'),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(
                    Icons.upload_outlined,
                    color: AppTheme.teal,
                  ),
                  title: const Text('Export als JSON'),
                  subtitle: const Text('Vollständiges Backup inkl. Verlauf'),
                  trailing: const Icon(
                    Icons.chevron_right,
                    color: AppTheme.grey,
                  ),
                  onTap: () => _export(context),
                ),
                const Divider(height: 0.5, thickness: 0.5),
                ListTile(
                  leading: const Icon(
                    Icons.download_outlined,
                    color: AppTheme.purple,
                  ),
                  title: const Text('Import aus JSON'),
                  subtitle: const Text('Backup wiederherstellen'),
                  trailing: const Icon(
                    Icons.chevron_right,
                    color: AppTheme.grey,
                  ),
                  onTap: () => _import(context),
                ),
                const Divider(height: 0.5, thickness: 0.5),
                ListTile(
                  leading: const Icon(
                    Icons.table_chart_outlined,
                    color: AppTheme.teal,
                  ),
                  title: const Text('Export als CSV'),
                  subtitle: const Text('In LibreOffice Calc bearbeiten'),
                  trailing: const Icon(
                    Icons.chevron_right,
                    color: AppTheme.grey,
                  ),
                  onTap: () => _exportCsv(context),
                ),
                const Divider(height: 0.5, thickness: 0.5),
                ListTile(
                  leading: const Icon(
                    Icons.table_chart_outlined,
                    color: AppTheme.purple,
                  ),
                  title: const Text('Import aus CSV'),
                  subtitle: const Text('Bearbeitete Tabelle einlesen'),
                  trailing: const Icon(
                    Icons.chevron_right,
                    color: AppTheme.grey,
                  ),
                  onTap: () => _importCsv(context),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _SectionHeader(title: 'Sicherheit'),
          Card(
            child: ListTile(
              leading: const Icon(Icons.lock_outline, color: AppTheme.purple),
              title: const Text('PIN-Timeout'),
              subtitle: FutureBuilder<int>(
                future: DatabaseService.getPinTimeout(),
                builder: (context, snapshot) {
                  final seconds = snapshot.data ?? 0;
                  return Text(_timeoutLabel(seconds));
                },
              ),
              trailing: const Icon(Icons.chevron_right, color: AppTheme.grey),
              onTap: () => _editPinTimeout(context),
            ),
          ),
          const SizedBox(height: 16),
          _SectionHeader(title: 'App-Verwaltung'),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(
                    Icons.settings_backup_restore_outlined,
                    color: AppTheme.teal,
                  ),
                  title: const Text('Einstellungen exportieren'),
                  subtitle: const Text('Server, Owncloud, PIN-Timeout sichern'),
                  trailing: const Icon(
                    Icons.chevron_right,
                    color: AppTheme.grey,
                  ),
                  onTap: () => _exportSettings(context),
                ),
                const Divider(height: 0.5, thickness: 0.5),
                ListTile(
                  leading: const Icon(
                    Icons.settings_suggest_outlined,
                    color: AppTheme.purple,
                  ),
                  title: const Text('Einstellungen importieren'),
                  subtitle: const Text(
                    'Gesicherte Einstellungen wiederherstellen',
                  ),
                  trailing: const Icon(
                    Icons.chevron_right,
                    color: AppTheme.grey,
                  ),
                  onTap: () => _importSettings(context),
                ),
                const Divider(height: 0.5, thickness: 0.5),
                ListTile(
                  leading: const Icon(
                    Icons.lock_outline,
                    color: AppTheme.purple,
                  ),
                  title: const Text('PIN ändern'),
                  subtitle: const Text('Aktuellen PIN ändern'),
                  trailing: const Icon(
                    Icons.chevron_right,
                    color: AppTheme.grey,
                  ),
                  onTap: () => _changePin(context),
                ),
                const Divider(height: 0.5, thickness: 0.5),
                ListTile(
                  leading: const Icon(
                    Icons.delete_forever_outlined,
                    color: AppTheme.redColor,
                  ),
                  title: const Text(
                    'App zurücksetzen',
                    style: TextStyle(color: AppTheme.redColor),
                  ),
                  subtitle: const Text('Alle Daten und Einstellungen löschen'),
                  trailing: const Icon(
                    Icons.chevron_right,
                    color: AppTheme.grey,
                  ),
                  onTap: () => _resetApp(context),
                ),
                const Divider(height: 0.5, thickness: 0.5),
                ListTile(
                  leading: const Icon(
                    Icons.replay_outlined,
                    color: AppTheme.grey,
                  ),
                  title: const Text('Onboarding wiederholen'),
                  subtitle: const Text('Nur zum Testen'),
                  trailing: const Icon(
                    Icons.chevron_right,
                    color: AppTheme.grey,
                  ),
                  onTap: () async {
                    final prefs = await SharedPreferences.getInstance();
                    await prefs.setBool('onboarding_done', false);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Onboarding zurückgesetzt – App neu starten!',
                          ),
                        ),
                      );
                    }
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _SectionHeader(title: 'Über die App'),
          Card(
            child: ListTile(
              leading: const Icon(Icons.info_outline, color: AppTheme.grey),
              title: const Text('Freundschafts-Manager'),
              subtitle: Text('Version $_version'),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _editServerUrl(BuildContext context) async {
    final controller = TextEditingController(text: DatabaseService.serverUrl);
    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Server-URL'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'z.B. http://192.168.1.15:8766',
              style: TextStyle(fontSize: 12, color: AppTheme.grey),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: controller,
              decoration: const InputDecoration(
                hintText: 'http://...',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.url,
              autofocus: true,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Abbrechen'),
          ),
          TextButton(
            onPressed: () async {
              await DatabaseService.saveServerUrl('');
              if (context.mounted) {
                setState(() {});
                Navigator.pop(context);
              }
            },
            child: const Text(
              'Entfernen',
              style: TextStyle(color: AppTheme.redColor),
            ),
          ),
          TextButton.icon(
            icon: const Icon(Icons.wifi_find_outlined),
            label: const Text('Verbindung testen'),
            onPressed: () async {
              final url = controller.text.trim();
              if (url.isEmpty) return;
              try {
                final response = await http
                    .get(Uri.parse('$url/timestamp'))
                    .timeout(const Duration(seconds: 5));
                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        response.statusCode == 200
                            ? '✓ Verbindung erfolgreich!'
                            : '✗ Server antwortet nicht korrekt',
                      ),
                      backgroundColor: response.statusCode == 200
                          ? AppTheme.teal
                          : AppTheme.redColor,
                      duration: const Duration(seconds: 3),
                    ),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('✗ Server nicht erreichbar'),
                      backgroundColor: AppTheme.redColor,
                      duration: Duration(seconds: 3),
                    ),
                  );
                }
              }
            },
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppTheme.purple),
            onPressed: () async {
              await DatabaseService.saveServerUrl(controller.text.trim());
              if (context.mounted) {
                setState(() {});
                Navigator.pop(context);
              }
            },
            child: const Text('Speichern'),
          ),
        ],
      ),
    );
  }

  Future<void> _editWebdavConfig(BuildContext context) async {
    final config = await DatabaseService.getWebdavConfig();
    final urlController = TextEditingController(text: config['url']);
    final userController = TextEditingController(text: config['user']);
    final passController = TextEditingController(text: config['password']);
    final pathController = TextEditingController(text: config['path']);

    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('WebDAV konfigurieren'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Server-URL',
                style: TextStyle(fontSize: 12, color: AppTheme.grey),
              ),
              const SizedBox(height: 4),
              TextField(
                controller: urlController,
                decoration: const InputDecoration(
                  hintText: 'https://cloud.example.com',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.url,
              ),
              const SizedBox(height: 12),
              const Text(
                'Benutzername',
                style: TextStyle(fontSize: 12, color: AppTheme.grey),
              ),
              const SizedBox(height: 4),
              TextField(
                controller: userController,
                decoration: const InputDecoration(border: OutlineInputBorder()),
              ),
              const SizedBox(height: 12),
              const Text(
                'Passwort',
                style: TextStyle(fontSize: 12, color: AppTheme.grey),
              ),
              const SizedBox(height: 4),
              TextField(
                controller: passController,
                decoration: const InputDecoration(border: OutlineInputBorder()),
                obscureText: true,
              ),
              const SizedBox(height: 12),
              const Text(
                'Pfad auf dem Server',
                style: TextStyle(fontSize: 12, color: AppTheme.grey),
              ),
              const SizedBox(height: 4),
              TextField(
                controller: pathController,
                decoration: const InputDecoration(
                  hintText: '/freundschafts_manager/',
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
          TextButton.icon(
            icon: const Icon(Icons.wifi_find_outlined),
            label: const Text('Verbindung testen'),
            onPressed: () async {
              final url = urlController.text.trim();
              final user = userController.text.trim();
              final pass = passController.text;
              final path = pathController.text.trim();
              if (url.isEmpty) return;
              try {
                final client = webdav.newClient(
                  url,
                  user: user,
                  password: pass,
                  debug: false,
                );
                await client.readDir(path);
                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('✓ Verbindung erfolgreich!'),
                      backgroundColor: AppTheme.teal,
                      duration: Duration(seconds: 3),
                    ),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        '✗ Verbindung fehlgeschlagen – URL, Benutzer oder Passwort prüfen',
                      ),
                      backgroundColor: AppTheme.redColor,
                      duration: Duration(seconds: 4),
                    ),
                  );
                }
              }
            },
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppTheme.purple),
            onPressed: () async {
              await DatabaseService.saveWebdavConfig(
                url: urlController.text.trim(),
                user: userController.text.trim(),
                password: passController.text,
                path: pathController.text.trim(),
              );
              if (context.mounted) {
                setState(() {});
                Navigator.pop(context);
              }
            },
            child: const Text('Speichern'),
          ),
        ],
      ),
    );
  }

  Future<void> _syncToWebdav(BuildContext context) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const AlertDialog(
        content: Row(
          children: [
            CircularProgressIndicator(),
            SizedBox(width: 16),
            Text('Sende an Owncloud...'),
          ],
        ),
      ),
    );
    final success = await DatabaseService.syncToWebdav();
    if (context.mounted) Navigator.pop(context);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            success
                ? 'Erfolgreich auf Owncloud gesichert!'
                : 'Fehler – Verbindung prüfen',
          ),
          backgroundColor: success ? AppTheme.teal : AppTheme.redColor,
        ),
      );
    }
  }

  Future<void> _syncFromWebdav(BuildContext context) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const AlertDialog(
        content: Row(
          children: [
            CircularProgressIndicator(),
            SizedBox(width: 16),
            Text('Lade von Owncloud...'),
          ],
        ),
      ),
    );
    final count = await DatabaseService.syncFromWebdav();
    if (context.mounted) Navigator.pop(context);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            count != null
                ? '$count Freunde von Owncloud geladen!'
                : 'Fehler – Verbindung prüfen',
          ),
          backgroundColor: count != null ? AppTheme.teal : AppTheme.redColor,
        ),
      );
    }
  }

  String _timeoutLabel(int seconds) {
    switch (seconds) {
      case 0:
        return 'Sofort';
      case 30:
        return '30 Sekunden';
      case 60:
        return '1 Minute';
      case 120:
        return '2 Minuten';
      default:
        return 'Sofort';
    }
  }

  Future<void> _editPinTimeout(BuildContext context) async {
    final current = await DatabaseService.getPinTimeout();
    final options = [0, 30, 60, 120];

    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('PIN-Timeout'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: options
              .map(
                (seconds) => RadioListTile<int>(
                  title: Text(_timeoutLabel(seconds)),
                  value: seconds,
                  groupValue: current,
                  activeColor: AppTheme.purple,
                  onChanged: (v) async {
                    if (v != null) {
                      await DatabaseService.savePinTimeout(v);
                      if (context.mounted) {
                        setState(() {});
                        Navigator.pop(context);
                      }
                    }
                  },
                ),
              )
              .toList(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Abbrechen'),
          ),
        ],
      ),
    );
  }

  Future<void> _exportSettings(BuildContext context) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const AlertDialog(
        content: Row(
          children: [
            CircularProgressIndicator(),
            SizedBox(width: 16),
            Text('Exportiere Einstellungen...'),
          ],
        ),
      ),
    );
    final path = await DatabaseService.exportSettings();
    if (context.mounted) Navigator.pop(context);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            path != null ? 'Einstellungen exportiert!' : 'Export abgebrochen',
          ),
          backgroundColor: path != null ? AppTheme.teal : AppTheme.grey,
        ),
      );
    }
  }

  Future<void> _importSettings(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Einstellungen importieren'),
        content: const Text(
          'Bestehende Einstellungen werden überschrieben. Fortfahren?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Abbrechen'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppTheme.purple),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Importieren'),
          ),
        ],
      ),
    );
    if (confirm != true) return;

    final success = await DatabaseService.importSettings();
    if (context.mounted) {
      setState(() {});
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            success ? 'Einstellungen importiert!' : 'Import abgebrochen',
          ),
          backgroundColor: success ? AppTheme.teal : AppTheme.grey,
        ),
      );
    }
  }

  Future<void> _changePin(BuildContext context) async {
    final currentController = TextEditingController();
    final newController = TextEditingController();
    final confirmController = TextEditingController();

    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('PIN ändern'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: currentController,
              decoration: const InputDecoration(
                labelText: 'Aktueller PIN',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
              maxLength: 4,
              obscureText: true,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: newController,
              decoration: const InputDecoration(
                labelText: 'Neuer PIN',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
              maxLength: 4,
              obscureText: true,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: confirmController,
              decoration: const InputDecoration(
                labelText: 'Neuer PIN bestätigen',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
              maxLength: 4,
              obscureText: true,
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
              final current = currentController.text;
              final newPin = newController.text;
              final confirm = confirmController.text;

              if (!await AuthService.checkPin(current)) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Aktueller PIN ist falsch!'),
                      backgroundColor: AppTheme.redColor,
                    ),
                  );
                }
                return;
              }
              if (newPin.length != 4) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Neuer PIN muss 4 Stellen haben!'),
                      backgroundColor: AppTheme.redColor,
                    ),
                  );
                }
                return;
              }
              if (newPin != confirm) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('PINs stimmen nicht überein!'),
                      backgroundColor: AppTheme.redColor,
                    ),
                  );
                }
                return;
              }
              await AuthService.setPin(newPin);
              if (context.mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('PIN erfolgreich geändert!'),
                    backgroundColor: AppTheme.teal,
                  ),
                );
              }
            },
            child: const Text('Speichern'),
          ),
        ],
      ),
    );
  }

  Future<void> _resetApp(BuildContext context) async {
    final confirm1 = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('App zurücksetzen'),
        content: const Text(
          'Alle Freunde, Notizen, Einstellungen und der PIN werden unwiderruflich gelöscht.\n\nVorher Einstellungen und Daten exportieren!',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Abbrechen'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppTheme.redColor),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Weiter'),
          ),
        ],
      ),
    );
    if (confirm1 != true) return;

    final confirm2 = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Wirklich zurücksetzen?'),
        content: const Text(
          'Diese Aktion kann nicht rückgängig gemacht werden!\n\nAlle Daten werden permanent gelöscht.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Abbrechen'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppTheme.redColor),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Ja, alles löschen'),
          ),
        ],
      ),
    );
    if (confirm2 != true) return;

    await DatabaseService.resetApp();
    if (context.mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => LockScreen()),
        (route) => false,
      );
    }
  }

  Future<void> _export(BuildContext context) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const AlertDialog(
        content: Row(
          children: [
            CircularProgressIndicator(),
            SizedBox(width: 16),
            Text('Exportiere...'),
          ],
        ),
      ),
    );
    try {
      final path = await DatabaseService.exportToJson();
      if (context.mounted) Navigator.pop(context);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              path != null ? 'Exportiert: $path' : 'Export abgebrochen',
            ),
            duration: const Duration(seconds: 4),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) Navigator.pop(context);
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Fehler beim Export: $e')));
      }
    }
  }

  Future<void> _import(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Daten importieren'),
        content: const Text(
          'Bestehende Freunde mit gleicher ID werden überschrieben. Neue Einträge werden hinzugefügt. Fortfahren?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Abbrechen'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppTheme.purple),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Importieren'),
          ),
        ],
      ),
    );
    if (confirm != true) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const AlertDialog(
        content: Row(
          children: [
            CircularProgressIndicator(),
            SizedBox(width: 16),
            Text('Importiere...'),
          ],
        ),
      ),
    );
    try {
      final count = await DatabaseService.importFromJson();
      if (context.mounted) Navigator.pop(context);

      if (count != null && count < 0) {
        final localDate = DateTime.fromMillisecondsSinceEpoch((-count) * 1000);
        final dateStr =
            '${localDate.day.toString().padLeft(2, '0')}.${localDate.month.toString().padLeft(2, '0')}.${localDate.year} ${localDate.hour.toString().padLeft(2, '0')}:${localDate.minute.toString().padLeft(2, '0')}';
        if (context.mounted) {
          final confirm = await showDialog<bool>(
            context: context,
            builder: (_) => AlertDialog(
              title: const Text('Warnung'),
              content: Text(
                'Die Import-Datei ist älter als deine aktuellen Daten (zuletzt geändert: $dateStr).\n\nTrotzdem importieren?',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text('Abbrechen'),
                ),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppTheme.redColor,
                  ),
                  onPressed: () => Navigator.pop(context, true),
                  child: const Text('Trotzdem importieren'),
                ),
              ],
            ),
          );
          if (confirm == true && context.mounted) {
            showDialog(
              context: context,
              barrierDismissible: false,
              builder: (_) => const AlertDialog(
                content: Row(
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(width: 16),
                    Text('Importiere...'),
                  ],
                ),
              ),
            );
            final count2 = await DatabaseService.importFromJson(
              skipTimestampCheck: true,
            );
            if (context.mounted) Navigator.pop(context);
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('${count2 ?? 0} Freunde importiert!')),
              );
            }
          }
        }
      } else if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              count != null
                  ? '$count Freunde importiert!'
                  : 'Import abgebrochen',
            ),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) Navigator.pop(context);
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Fehler beim Import: $e')));
      }
    }
  }

  Future<void> _syncToServer(BuildContext context) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const AlertDialog(
        content: Row(
          children: [
            CircularProgressIndicator(),
            SizedBox(width: 16),
            Text('Sende Daten...'),
          ],
        ),
      ),
    );
    final success = await DatabaseService.syncToServer();
    if (context.mounted) Navigator.pop(context);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            success
                ? 'Daten erfolgreich auf Server gesichert!'
                : 'Fehler – Server erreichbar?',
          ),
          backgroundColor: success ? AppTheme.teal : AppTheme.redColor,
        ),
      );
    }
  }

  Future<void> _syncFromServer(BuildContext context) async {
    final timestamp = await DatabaseService.getServerTimestamp();
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Vom Server laden'),
        content: Text(
          timestamp != null
              ? 'Letzte Sicherung: ${timestamp.day.toString().padLeft(2, '0')}.${timestamp.month.toString().padLeft(2, '0')}.${timestamp.year} ${timestamp.hour.toString().padLeft(2, '0')}:${timestamp.minute.toString().padLeft(2, '0')}\n\nDaten vom Server laden?'
              : 'Keine Daten auf dem Server gefunden.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Abbrechen'),
          ),
          if (timestamp != null)
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: AppTheme.purple),
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Laden'),
            ),
        ],
      ),
    );

    if (confirm != true) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const AlertDialog(
        content: Row(
          children: [
            CircularProgressIndicator(),
            SizedBox(width: 16),
            Text('Lade Daten...'),
          ],
        ),
      ),
    );

    final count = await DatabaseService.syncFromServer();
    if (context.mounted) Navigator.pop(context);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            count != null
                ? '$count Freunde vom Server geladen!'
                : 'Fehler – Server erreichbar?',
          ),
          backgroundColor: count != null ? AppTheme.teal : AppTheme.redColor,
        ),
      );
    }
  }

  Future<void> _exportCsv(BuildContext context) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const AlertDialog(
        content: Row(
          children: [
            CircularProgressIndicator(),
            SizedBox(width: 16),
            Text('Exportiere CSV...'),
          ],
        ),
      ),
    );
    try {
      final path = await DatabaseService.exportToCsv();
      if (context.mounted) Navigator.pop(context);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              path != null ? 'CSV exportiert: $path' : 'Export abgebrochen',
            ),
            duration: const Duration(seconds: 4),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) Navigator.pop(context);
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Fehler: $e')));
      }
    }
  }

  Future<void> _importCsv(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('CSV importieren'),
        content: const Text(
          'Bestehende Freunde werden aktualisiert, neue hinzugefügt. Kontaktverlauf und Notizen bleiben erhalten. Fortfahren?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Abbrechen'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppTheme.purple),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Importieren'),
          ),
        ],
      ),
    );
    if (confirm != true) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const AlertDialog(
        content: Row(
          children: [
            CircularProgressIndicator(),
            SizedBox(width: 16),
            Text('Importiere CSV...'),
          ],
        ),
      ),
    );
    try {
      final count = await DatabaseService.importFromCsv();
      if (context.mounted) Navigator.pop(context);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              count != null
                  ? '$count Freunde importiert/aktualisiert!'
                  : 'Import abgebrochen',
            ),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) Navigator.pop(context);
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Fehler: $e')));
      }
    }
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, top: 4),
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w500,
          color: AppTheme.grey,
          letterSpacing: 0.6,
        ),
      ),
    );
  }
}
