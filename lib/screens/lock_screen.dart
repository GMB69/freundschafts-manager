import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../app_theme.dart';
import 'home_screen.dart';

class LockScreen extends StatefulWidget {
  const LockScreen({super.key});

  @override
  State<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends State<LockScreen> {
  String _entered = '';
  bool _isSettingPin = false;
  String _firstPin = '';
  bool _error = false;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _checkIfPinExists();
  }

  Future<void> _checkIfPinExists() async {
    final has = await AuthService.hasPin();
    setState(() {
      _isSettingPin = !has;
      _loading = false;
    });
  }

  void _onKey(String digit) {
    if (_entered.length >= 4) return;
    setState(() {
      _entered += digit;
      _error = false;
    });
    if (_entered.length == 4) {
      Future.delayed(const Duration(milliseconds: 200), _handlePin);
    }
  }

  void _onDelete() {
    if (_entered.isEmpty) return;
    setState(() => _entered = _entered.substring(0, _entered.length - 1));
  }

  Future<void> _handlePin() async {
    if (_isSettingPin) {
      if (_firstPin.isEmpty) {
        setState(() {
          _firstPin = _entered;
          _entered = '';
        });
      } else {
        if (_entered == _firstPin) {
          await AuthService.setPin(_entered);
          if (mounted) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const HomeScreen()),
            );
          }
        } else {
          setState(() {
            _firstPin = '';
            _entered = '';
            _error = true;
          });
        }
      }
    } else {
      final ok = await AuthService.checkPin(_entered);
      if (ok && mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const HomeScreen()),
        );
      } else {
        setState(() {
          _entered = '';
          _error = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        backgroundColor: AppTheme.greyLight,
        body: Center(child: CircularProgressIndicator(color: AppTheme.purple)),
      );
    }

    String title;
    String subtitle;
    if (_isSettingPin) {
      title = _firstPin.isEmpty ? 'PIN festlegen' : 'PIN wiederholen';
      subtitle = _firstPin.isEmpty
          ? 'Wähle einen 4-stelligen PIN'
          : 'Bitte PIN bestätigen';
    } else {
      title = 'Willkommen zurück';
      subtitle = _error ? 'Falscher PIN – bitte nochmal' : 'PIN eingeben';
    }

    return Scaffold(
      backgroundColor: AppTheme.greyLight,
      body: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(height: 40),
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: AppTheme.purpleLight,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.people, size: 36, color: AppTheme.purple),
            ),
            const SizedBox(height: 20),
            Text(
              title,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w500,
                color: Color(0xFF2C2C2A),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 14,
                color: _error ? AppTheme.redColor : AppTheme.grey,
              ),
            ),
            const SizedBox(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(4, (i) {
                final filled = i < _entered.length;
                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 10),
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: filled
                        ? (_error ? AppTheme.redColor : AppTheme.purple)
                        : AppTheme.greyLight,
                    border: Border.all(
                      color: _error ? AppTheme.redColor : AppTheme.purple,
                      width: 1.5,
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 40),
            _Numpad(onKey: _onKey, onDelete: _onDelete),
          ],
        ),
      ),
    );
  }
}

class _Numpad extends StatelessWidget {
  final Function(String) onKey;
  final VoidCallback onDelete;

  const _Numpad({required this.onKey, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final keys = [
      ['1', '2', '3'],
      ['4', '5', '6'],
      ['7', '8', '9'],
      ['', '0', 'DEL'],
    ];

    return Column(
      children: keys.map((row) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: row.map((key) {
            if (key.isEmpty) return const SizedBox(width: 80, height: 72);
            return GestureDetector(
              onTap: () => key == 'DEL' ? onDelete() : onKey(key),
              child: Container(
                width: 80,
                height: 72,
                margin: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: const Color(0x26000000),
                    width: 0.5,
                  ),
                ),
                child: Center(
                  child: key == 'DEL'
                      ? const Icon(
                          Icons.backspace_outlined,
                          color: AppTheme.grey,
                          size: 20,
                        )
                      : Text(
                          key,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w400,
                            color: Color(0xFF2C2C2A),
                          ),
                        ),
                ),
              ),
            );
          }).toList(),
        );
      }).toList(),
    );
  }
}
