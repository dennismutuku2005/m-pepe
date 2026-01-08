import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'privacy_screen.dart';
import 'pin_screen.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            const Spacer(),
            // Main Hero Image Placeholder
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 24),
              height: 400,
              decoration: BoxDecoration(
                color: Color(0xFF436B4E), // Muted green from screenshot
                borderRadius: BorderRadius.circular(32),
                image: const DecorationImage(
                  image: NetworkImage('https://cdn.dribbble.com/userupload/13010376/file/original-53e30e793910c66286714271842886a1.png?resize=1504x1128'), // Use a placeholder that looks similar or just a color
                  fit: BoxFit.cover,
                ),
              ),
              child: Stack(
                children: [
                   Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(32),
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withOpacity(0.2),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),
            Text(
              'M-Pepe',
              style: Theme.of(context).textTheme.displayLarge?.copyWith(
                fontWeight: FontWeight.w900,
                color: const Color(0xFF0B1C1F),
                letterSpacing: -1,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Track Smart, Spend Smarter.',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: Colors.grey[600],
                fontSize: 18,
              ),
            ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton.icon(
                      onPressed: () {
                         // Go to PIN creation
                         Navigator.push(context, MaterialPageRoute(builder: (_) => const PinScreen(isCreating: true)));
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF00C805), // Vibrant Green
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      icon: const Icon(Icons.arrow_forward),
                      label: const Text(
                        'Get Started',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                  Text(
                    'By continuing, you acknowledge that you have read and understood, and agree to our Terms of Service and Privacy Policy.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[400],
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
