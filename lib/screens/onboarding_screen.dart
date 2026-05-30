import 'package:flutter/material.dart';
import '../app_theme.dart';
import 'home_screen.dart';
import '../services/database_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _controller = PageController();
  int _currentPage = 0;

  final List<_OnboardingPage> _pages = [
    _OnboardingPage(
      icon: Icons.people_outline,
      color: AppTheme.purple,
      title: 'Willkommen!',
      text:
          'Der Freundschafts-Manager hilft dir, echte Freundschaften zu pflegen – ohne Social Media, ganz privat auf deinem Handy.',
    ),
    _OnboardingPage(
      icon: Icons.access_time_outlined,
      color: AppTheme.redColor,
      title: 'Bleib im Rhythmus',
      text:
          'Lege für jeden Freund einen Kontaktrhythmus fest. Die App erinnert dich wenn es Zeit ist, wieder Kontakt aufzunehmen – überfällige Kontakte erscheinen rot.',
    ),
    _OnboardingPage(
      icon: Icons.group_outlined,
      color: AppTheme.amber,
      title: 'Kategorien & Filter',
      text:
          'Ordne jeden Freund einer Kategorie zu – Familie, enge Freunde, Freundeskreis und mehr. Filtere nach Kategorie, Region oder Tags um gezielt den Überblick zu behalten.',
    ),
    _OnboardingPage(
      icon: Icons.notes_outlined,
      color: AppTheme.teal,
      title: 'Notizen & Erinnerungen',
      text:
          'Halte Vorlieben, Geburtstage und Vorhaben fest. Erstelle Erinnerungen direkt im Kalender – damit du nichts vergisst.',
    ),
    _OnboardingPage(
      icon: Icons.cloud_outlined,
      color: AppTheme.blue,
      title: 'Deine Daten gehören dir',
      text:
          'Exportiere deine Daten als JSON oder CSV. Synchronisiere mit deinem eigenen Server oder Owncloud/Nextcloud. Keine Cloud-Abhängigkeit.',
    ),
    _OnboardingPage(
      icon: Icons.contacts_outlined,
      color: AppTheme.purple,
      title: 'Schnell loslegen',
      text:
          'Importiere deine Kontakte aus dem Telefonbuch und Geburtstage aus dem Kalender. Du findest beides in den Einstellungen unter "Importieren".\n\nDie drei Beispiel-Freunde zeigen dir was die App kann – oder lösche sie gleich!',
      showDeleteButton: true,
    ),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _finish({bool deleteSamples = false}) async {
    if (deleteSamples) {
      await DatabaseService.deleteSampleData();
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('onboarding_done', true);
    if (mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const HomeScreen()),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.greyLight,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _controller,
                onPageChanged: (i) => setState(() => _currentPage = i),
                itemCount: _pages.length,
                itemBuilder: (context, index) =>
                    _PageContent(page: _pages[index], onFinish: _finish),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      _pages.length,
                      (i) => AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: i == _currentPage ? 20 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: i == _currentPage
                              ? AppTheme.purple
                              : AppTheme.grey.withValues(alpha: 0.3),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (_currentPage < _pages.length - 1)
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: AppTheme.purple,
                        ),
                        onPressed: () => _controller.nextPage(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                        ),
                        child: const Text('Weiter'),
                      ),
                    )
                  else
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: AppTheme.purple,
                        ),
                        onPressed: () => _finish(),
                        child: const Text('Loslegen!'),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PageContent extends StatelessWidget {
  final _OnboardingPage page;
  final Function({bool deleteSamples}) onFinish;

  const _PageContent({required this.page, required this.onFinish});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: page.color.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(page.icon, size: 48, color: page.color),
          ),
          const SizedBox(height: 32),
          Text(
            page.title,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w500),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Text(
            page.text,
            style: const TextStyle(
              fontSize: 15,
              color: AppTheme.grey,
              height: 1.6,
            ),
            textAlign: TextAlign.center,
          ),
          if (page.showDeleteButton) ...[
            const SizedBox(height: 32),
            OutlinedButton.icon(
              onPressed: () => onFinish(deleteSamples: true),
              icon: const Icon(Icons.delete_outline, color: AppTheme.redColor),
              label: const Text(
                'Beispiele löschen und starten',
                style: TextStyle(color: AppTheme.redColor),
              ),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppTheme.redColor),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _OnboardingPage {
  final IconData icon;
  final Color color;
  final String title;
  final String text;
  final bool showDeleteButton;

  const _OnboardingPage({
    required this.icon,
    required this.color,
    required this.title,
    required this.text,
    this.showDeleteButton = false,
  });
}
