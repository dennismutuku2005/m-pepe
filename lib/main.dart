import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'theme/app_theme.dart';
import 'screens/onboarding_screen.dart';
import 'services/pin_service.dart';
import 'providers/theme_provider.dart';
import 'providers/transaction_provider.dart';
import 'screens/pin_screen.dart';
import 'screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
  ));
  
  final pinService = PinService();
  final themeProvider = ThemeProvider();
  
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => pinService),
        ChangeNotifierProvider(create: (_) => themeProvider),
        ChangeNotifierProvider(create: (_) => TransactionProvider()),
      ],
      child: const MpesaApp(),
    ),
  );
}

class MpesaApp extends StatelessWidget {
  const MpesaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer2<PinService, ThemeProvider>(
      builder: (context, pinService, themeProvider, child) {
        return MaterialApp(
          title: 'M-Pepe',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: themeProvider.themeMode,
          home: _getHome(pinService),
        );
      },
    );
  }

  Widget _getHome(PinService service) {
    if (!service.hasPin) {
       // If no PIN, user might be new -> Onboarding -> Create PIN
       // For simplicity, let's assume Onboarding leads to Create PIN
       return const OnboardingScreen(); 
    } else if (!service.isAuthenticated) {
      return const PinScreen(isCreating: false);
    } else {
      return const HomeScreen();
    }
  }
}
