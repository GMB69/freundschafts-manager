import 'package:flutter/material.dart';
import '../services/database_service.dart';
import '../app_theme.dart';
import 'import_contacts_screen.dart';
import 'import_birthdays_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.greyLight,
      appBar: AppBar(title: const Text('Einstellungen')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _SectionHeader(title: 'Server-Sync'),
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
          _SectionHeader(title: 'Owncloud / Nextcloud'),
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
          _SectionHeader(title: 'Daten'),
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
          _SectionHeader(title: 'Über die App'),
          Card(
            child: ListTile(
              leading: const Icon(Icons.info_outline, color: AppTheme.grey),
              title: const Text('Freundschafts-Manager'),
              subtitle: const Text('Version 1.0 · gebaut mit Flutter'),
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
      if (context.mounted) {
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
