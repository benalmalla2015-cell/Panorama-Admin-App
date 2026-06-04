import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../main.dart';
import 'tours_list_screen.dart';

/// Hard-coded admin PIN. Change this before distributing the app.
const String _kAdminPin = '32151573';

class PinGateScreen extends StatefulWidget {
  const PinGateScreen({super.key});
  @override
  State<PinGateScreen> createState() => _PinGateScreenState();
}

class _PinGateScreenState extends State<PinGateScreen> {
  final _ctrl = TextEditingController();
  String? _error;

  Future<void> _verify() async {
    if (_ctrl.text == _kAdminPin) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('authed', true);
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const ToursListScreen()),
      );
    } else {
      setState(() => _error = 'كلمة السر غير صحيحة');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.threesixty, size: 90, color: kPrimary),
              const SizedBox(height: 16),
              const Text(
                'Yanabie Panorama Admin',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              const Text(
                'لوحة إدارة جولات البانوراما 360°',
                style: TextStyle(color: Colors.black54),
              ),
              const SizedBox(height: 40),
              TextField(
                controller: _ctrl,
                obscureText: true,
                keyboardType: TextInputType.number,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 24, letterSpacing: 8),
                decoration: InputDecoration(
                  labelText: 'كلمة السر',
                  border: const OutlineInputBorder(),
                  errorText: _error,
                ),
                onSubmitted: (_) => _verify(),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _verify,
                  child: const Text('دخول'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
