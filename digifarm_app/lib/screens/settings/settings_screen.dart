import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../config/routes.dart';
import '../../providers/auth_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          // Profile
          ListTile(
            leading: const Icon(Icons.person),
            title: const Text('Edit Profile'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.pushNamed(context, AppRoutes.profile),
          ),
          const Divider(),
          // Language
          ListTile(
            leading: const Icon(Icons.language),
            title: const Text('Language / Lugha'),
            subtitle: const Text('English'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              // TODO: Show language selector
            },
          ),
          const Divider(),
          // Notifications
          SwitchListTile(
            secondary: const Icon(Icons.notifications),
            title: const Text('Push Notifications'),
            value: true, // TODO: Read from preferences
            onChanged: (val) {
              // TODO: Toggle notifications
            },
          ),
          SwitchListTile(
            secondary: const Icon(Icons.sms),
            title: const Text('SMS Alerts'),
            subtitle: const Text('Price changes & weather warnings'),
            value: true,
            onChanged: (val) {
              // TODO: Toggle SMS alerts
            },
          ),
          const Divider(),
          // Data
          ListTile(
            leading: const Icon(Icons.refresh),
            title: const Text('Refresh Data'),
            subtitle: const Text('Update prices & weather'),
            onTap: () {
              // TODO: Trigger data refresh
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Data refreshed')),
              );
            },
          ),
          const Divider(),
          // About
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('About DigiFarm Advisor'),
            subtitle: const Text('Version 1.0.0'),
            onTap: () {
              showAboutDialog(
                context: context,
                applicationName: 'DigiFarm Advisor',
                applicationVersion: '1.0.0',
                applicationLegalese: 'Empowering Kenyan Farmers',
              );
            },
          ),
          const Divider(),
          // Logout
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text(
              'Logout',
              style: TextStyle(color: Colors.red),
            ),
            onTap: () async {
              final confirmed = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Logout?'),
                  content: const Text('Are you sure you want to logout?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx, false),
                      child: const Text('Cancel'),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(ctx, true),
                      style: TextButton.styleFrom(foregroundColor: Colors.red),
                      child: const Text('Logout'),
                    ),
                  ],
                ),
              );
              if (confirmed == true && context.mounted) {
                await context.read<AuthProvider>().signOut();
                if (context.mounted) {
                  Navigator.pushNamedAndRemoveUntil(
                    context,
                    AppRoutes.login,
                    (_) => false,
                  );
                }
              }
            },
          ),
        ],
      ),
    );
  }
}
