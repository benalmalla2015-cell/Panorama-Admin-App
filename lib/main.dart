import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'screens/pin_gate_screen.dart';
import 'screens/tours_list_screen.dart';
import 'services/firebase_service.dart';
import 'services/laravel_api.dart';

const Color kPrimary = Color(0xFFD4AF37); // Yanabie gold
const Color kBg = Color(0xFFF9F6F0);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: PanoramaFirebaseOptions.currentPlatform,
  );
  final prefs = await SharedPreferences.getInstance();
  runApp(YanabiePanoramaAdmin(authed: prefs.getBool('authed') ?? false));
}

class YanabiePanoramaAdmin extends StatelessWidget {
  final bool authed;
  const YanabiePanoramaAdmin({super.key, required this.authed});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<PanoramaFirebaseService>(create: (_) => PanoramaFirebaseService()),
        Provider<LaravelApi>(create: (_) => LaravelApi()),
      ],
      child: MaterialApp(
        title: 'Yanabie Panorama Admin',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primaryColor: kPrimary,
          scaffoldBackgroundColor: kBg,
          colorScheme: ColorScheme.fromSeed(
            seedColor: kPrimary,
            primary: kPrimary,
            brightness: Brightness.light,
          ),
          appBarTheme: const AppBarTheme(
            backgroundColor: kPrimary,
            foregroundColor: Colors.white,
            elevation: 0,
          ),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: kPrimary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 18),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
        ),
        home: authed ? const ToursListScreen() : const PinGateScreen(),
      ),
    );
  }
}
