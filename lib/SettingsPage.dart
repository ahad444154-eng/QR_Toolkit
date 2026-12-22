
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'app_theme.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  static const Color primaryColor = Color(0xFF2864E8);

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Settings',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 21,
          ),
        ),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        centerTitle: true,
        elevation: 0,
      ),

      body: ValueListenableBuilder<ThemeMode>(
        valueListenable: appThemeMode,
        builder: (context, currentMode, child) {
          final isDark = currentMode == ThemeMode.dark;

          return ListView(
            padding: const EdgeInsets.all(18),
            children: [

              // HEADER
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFF2864E8),
                      Color(0xFF5790F5),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: primaryColor.withOpacity(0.22),
                      blurRadius: 12,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(13),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.20),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: const Icon(
                        Icons.qr_code_2,
                        color: Colors.white,
                        size: 38,
                      ),
                    ),
                    const SizedBox(width: 15),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'QR Toolkit',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 21,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 5),
                          Text(
                            'Manage your app preferences',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              // APPEARANCE
              _sectionTitle('APPEARANCE'),

              const SizedBox(height: 12),

              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: SwitchListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  secondary: Container(
                    padding: const EdgeInsets.all(11),
                    decoration: BoxDecoration(
                      color: primaryColor.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      isDark ? Icons.dark_mode : Icons.light_mode,
                      color: primaryColor,
                      size: 25,
                    ),
                  ),
                  title: const Text(
                    'Dark Mode',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Text(
                    isDark
                        ? 'Dark theme is enabled'
                        : 'Light theme is enabled',
                  ),
                  value: isDark,
                  activeColor: primaryColor,
                  onChanged: (value) {
                    setAppTheme(value);
                  },
                ),
              ),

              const SizedBox(height: 25),

              // GENERAL
              _sectionTitle('GENERAL'),

              const SizedBox(height: 12),

              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    _settingTile(
                      icon: Icons.info_outline,
                      title: 'About App',
                      subtitle: 'Learn about QR Toolkit',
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

                    Divider(
                      height: 1,
                      indent: 65,
                      color: colors.outlineVariant,
                    ),

                    _settingTile(
                      icon: Icons.verified_outlined,
                      title: 'App Version',
                      subtitle: 'Version 1.0.0',
                      showArrow: false,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 25),

              // SUPPORT
              _sectionTitle('SUPPORT'),

              const SizedBox(height: 12),

              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    _settingTile(
                      icon: Icons.share_outlined,
                      title: 'Share App',
                      subtitle: 'Share QR Toolkit with others',
                      onTap: () {
                        Share.share(
                          'Try QR Toolkit! Create and scan QR codes easily.',
                        );
                      },
                    ),

                    Divider(
                      height: 1,
                      indent: 65,
                      color: colors.outlineVariant,
                    ),

                    _settingTile(
                      icon: Icons.privacy_tip_outlined,
                      title: 'Privacy Policy',
                      subtitle: 'Your privacy matters',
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

              // FOOTER
              Center(
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: primaryColor.withOpacity(0.10),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.qr_code_2,
                        color: primaryColor,
                        size: 35,
                      ),
                    ),
                    const SizedBox(height: 10),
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
                        color: colors.onSurfaceVariant,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      'Version 1.0.0',
                      style: TextStyle(
                        color: colors.onSurfaceVariant,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),
            ],
          );
        },
      ),
    );
  }

  // SECTION HEADING
  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.bold,
        color: primaryColor,
        letterSpacing: 1.3,
      ),
    );
  }

  // REUSABLE SETTINGS TILE
  Widget _settingTile({
    required IconData icon,
    required String title,
    required String subtitle,
    VoidCallback? onTap,
    bool showArrow = true,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 5,
      ),
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: primaryColor.withOpacity(0.10),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(
          icon,
          color: primaryColor,
          size: 23,
        ),
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 14,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(fontSize: 12),
      ),
      trailing: showArrow
          ? const Icon(
        Icons.arrow_forward_ios,
        size: 15,
        color: Colors.grey,
      )
          : null,
      onTap: onTap,
    );
  }
}
