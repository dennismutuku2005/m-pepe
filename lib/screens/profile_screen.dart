import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../services/pin_service.dart';
import '../screens/onboarding_screen.dart';
import '../screens/pin_screen.dart';
import '../theme/app_theme.dart';
import '../services/database_service.dart';
import 'tips_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Profile & Settings', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
      ),
      body: SingleChildScrollView(
         padding: const EdgeInsets.all(20),
         child: Column(
           children: [
             _buildProfileHeader(context),
             const SizedBox(height: 30),
             _buildSectionTitle(context, "Settings"),
             _buildSettingsTile(
               context,
               icon: Icons.lock_outline,
               title: 'Change PIN',
               onTap: () {
                 Navigator.push(context, MaterialPageRoute(builder: (_) => const PinScreen(isCreating: true)));
               }
             ),
             _buildSettingsTile(
               context,
               icon: Icons.palette_outlined,
               title: 'Theme',
               subtitle: Provider.of<ThemeProvider>(context).isDarkMode ? 'Dark Mode' : 'Light Mode',
               trailing: Switch(
                 value: Provider.of<ThemeProvider>(context).isDarkMode, 
                 onChanged: (v) => Provider.of<ThemeProvider>(context, listen: false).toggleTheme(v),
                 activeColor: AppTheme.primaryGreen
               ),
               onTap: () {
                 final provider = Provider.of<ThemeProvider>(context, listen: false);
                 provider.toggleTheme(!provider.isDarkMode);
               },
             ),
             _buildSettingsTile(
               context,
               icon: Icons.sync,
               title: 'Auto Sync',
               subtitle: 'Enabled',
               trailing: Switch(value: true, onChanged: (v){}, activeColor: AppTheme.primaryGreen),
               onTap: () {},
             ),
             
             const SizedBox(height: 20),
             _buildSectionTitle(context, "Data & Privacy"),
             _buildSettingsTile(
               context,
               icon: Icons.lightbulb_outline,
               title: 'Financial Tips',
               iconColor: Colors.orange,
               onTap: () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const TipsScreen()));
               },
             ),
             _buildSettingsTile(
               context,
               icon: Icons.delete_outline,
               title: 'Clear All Data',
               iconColor: Colors.red,
               onTap: () {
                 _showDeleteDialog(context);
               },
             ),
             _buildSettingsTile(
               context,
               icon: Icons.description_outlined,
               title: 'Privacy Policy',
               onTap: () {}, // Route to privacy policy
             ),
             _buildSettingsTile(
               context,
               icon: Icons.info_outline,
               title: 'About M-Pepe',
               subtitle: 'v1.0.0',
               onTap: () {},
             ),

             const SizedBox(height: 30),
             SizedBox(
               width: double.infinity,
               child: OutlinedButton(
                 onPressed: () {
                   Provider.of<PinService>(context, listen: false).logout();
                   Navigator.of(context).pushAndRemoveUntil(
                     MaterialPageRoute(builder: (_) => const OnboardingScreen()), 
                     (route) => false
                   );
                 },
                 style: OutlinedButton.styleFrom(
                   side: const BorderSide(color: Colors.red),
                   foregroundColor: Colors.red,
                 ),
                 child: const Text("Log Out"),
               ),
             ),
           ],
         ),
      ),
    );
  }

  Widget _buildProfileHeader(BuildContext context) {
    return Center(
      child: Column(
        children: [
           Container(
             width: 100, 
             height: 100,
             decoration: BoxDecoration(
               color: Colors.grey[200],
               shape: BoxShape.circle,
               image: const DecorationImage(
                 image: NetworkImage('https://cdn-icons-png.flaticon.com/512/4140/4140048.png'), // Illustration avatar
               ),
             ),
           ),
           const SizedBox(height: 16),
           const Text(
             "Dennis Mutuku", 
             style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
           ),
           const Text(
             "Manage your account", 
             style: TextStyle(color: Colors.grey),
           ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(bottom: 10, left: 4),
      child: Text(title, style: TextStyle(color: Colors.grey[600], fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildSettingsTile(
    BuildContext context, {
    required IconData icon, 
    required String title, 
    String? subtitle, 
    VoidCallback? onTap,
    Widget? trailing,
    Color? iconColor,
  }) {
    final color = iconColor ?? Theme.of(context).iconTheme.color ?? Colors.black54;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: ListTile(
        onTap: onTap,
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: color),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: subtitle != null ? Text(subtitle, style: const TextStyle(fontSize: 12)) : null,
        trailing: trailing ?? const Icon(Icons.chevron_right, color: Colors.grey),
      ),
    );
  }

  void _showDeleteDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Clear All Data?"),
        content: const Text("This cannot be undone. All your local transactions and settings will be deleted."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          TextButton(
            onPressed: () async {
              await DatabaseService.instance.deleteAll();
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Data Cleared")));
            },
            child: const Text("Delete", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
