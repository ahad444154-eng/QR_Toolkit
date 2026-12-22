import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'app_theme.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  static const Color primaryColor = Color(0xFF2864E8);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Settings',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        centerTitle: true,
      ),

      body: ValueListenableBuilder<ThemeMode>(
        valueListenable: appThemeMode,
        builder: (context, currentMode, child) {
          final isDark = currentMode == ThemeMode.dark;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text(
                'APPEARANCE',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.grey,
                  letterSpacing: 1,
                ),
              ),

              const SizedBox(height: 12),

              Card(
                child: SwitchListTile(
                  secondary: Icon(
                    isDark
                        ? Icons.dark_mode
                        : Icons.light_mode,
                    color: primaryColor,
                  ),
                  title: const Text('Dark Mode'),
                  subtitle: Text(
                    isDark ? 'Dark theme enabled' : 'Light theme enabled',
                  ),
                  value: isDark,
                  activeColor: primaryColor,
                  onChanged: (value) {
                    appThemeMode.value = value
                        ? ThemeMode.dark
                        : ThemeMode.light;
                  },
                ),
              ),

              const SizedBox(height: 25),

              const Text(
                'GENERAL',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.grey,
                  letterSpacing: 1,
                ),
              ),

              const SizedBox(height: 12),

              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(
                        Icons.info_outline,
                        color: primaryColor,
                      ),
                      title: const Text('About App'),
                      subtitle: const Text('Learn about QR Toolkit'),
                      trailing: const Icon(
                        Icons.arrow_forward_ios,
                        size: 16,
                      ),
                      onTap: () {
                        showAboutDialog(
                          context: context,
                          applicationName: 'QR Toolkit',
                          applicationVersion: '1.0.0',
                          applicationIcon: const Icon(
                            Icons.qr_code_scanner,
                            color: primaryColor,
                            size: 40,
                          ),
                          children: const [
                            Text(
                              'QR Toolkit allows you to create, scan, '
                                  'save, share and manage QR codes easily.',
                            ),
                          ],
                        );
                      },
                    ),

                    const Divider(height: 1),

                    const ListTile(
                      leading: Icon(
                        Icons.verified_outlined,
                        color: primaryColor,
                      ),
                      title: Text('App Version'),
                      subtitle: Text('Version 1.0.0'),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 25),

              const Text(
                'SUPPORT',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.grey,
                  letterSpacing: 1,
                ),
              ),

              const SizedBox(height: 12),

              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(
                        Icons.share_outlined,
                        color: primaryColor,
                      ),
                      title: const Text('Share App'),
                      subtitle: const Text(
                        'Share QR Toolkit with others',
                      ),
                      trailing: const Icon(
                        Icons.arrow_forward_ios,
                        size: 16,
                      ),
                      onTap: () {
                        Share.share(
                          'Try QR Toolkit! Create and scan QR codes easily.',
                        );
                      },
                    ),

                    const Divider(height: 1),

                    ListTile(
                      leading: const Icon(
                        Icons.privacy_tip_outlined,
                        color: primaryColor,
                      ),
                      title: const Text('Privacy Policy'),
                      subtitle: const Text('Your privacy matters'),
                      trailing: const Icon(
                        Icons.arrow_forward_ios,
                        size: 16,
                      ),
                      onTap: () {
                        showDialog(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: const Text('Privacy Policy'),
                            content: const Text(
                              'QR Toolkit stores your QR history locally '
                                  'on your device. Your saved history is not '
                                  'automatically uploaded to a server.',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () {
                                  Navigator.pop(context);
                                },
                                child: const Text('OK'),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 30),

              Center(
                child: Column(
                  children: [
                    const Icon(
                      Icons.qr_code_2,
                      size: 45,
                      color: primaryColor,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'QR Toolkit',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Made with Flutter',
                      style: TextStyle(
                        color: Theme.of(context).hintColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
