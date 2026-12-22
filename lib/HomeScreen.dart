
import 'package:flutter/material.dart';
import 'CreateQRPage.dart';
import 'HistoryPage.dart';
import 'QRScannerPage.dart';
import 'QRHistoryStorage.dart';
import 'SettingsPage.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  static const Color blue = Color(0xFF2864E8);
  static const Color bg = Color(0xFFF7F8FC);
  static const Color dark = Color(0xFF111827);
  static const Color muted = Color(0xFF8993A4);

  int selectedIndex = 0;

  List<Map<String, dynamic>> recentScans = [];
  bool recentLoading = true;

  @override
  void initState() {
    super.initState();
    loadRecentScans();
  }

  // LOAD RECENT SCANNED QR
  Future<void> loadRecentScans() async {
    final allHistory = await QRHistoryStorage.getHistory();

    final scans = allHistory.where((item) {
      final action = item['action'] ?? 'Scanned';
      return action == 'Scanned';
    }).take(5).toList();

    if (!mounted) return;

    setState(() {
      recentScans = scans;
      recentLoading = false;
    });
  }

  // OPEN CREATE PAGE
  void openCreatePage() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CreateQRPage(),
      ),
    );
  }

  // OPEN HISTORY PAGE
  Future<void> openHistoryPage() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const HistoryPage(),
      ),
    );

    loadRecentScans();
  }

  // OPEN SCANNER PAGE
  Future<void> openScannerPage() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const QRScannerPage(),
      ),
    );

    loadRecentScans();
  }

  // OPEN SETTINGS PAGE
  void openSettingsPage() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const SettingsPage(),
      ),
    );
  }

  // FORMAT DATE
  String formatDate(String date) {
    try {
      final parsedDate = DateTime.parse(date);
      final now = DateTime.now();

      if (parsedDate.year == now.year &&
          parsedDate.month == now.month &&
          parsedDate.day == now.day) {
        return 'Today';
      }

      return '${parsedDate.day}/${parsedDate.month}/${parsedDate.year}';
    } catch (e) {
      return '';
    }
  }

  // GET QR ICON
  IconData getQRIcon(String type) {
    switch (type) {
      case 'Website':
        return Icons.language;
      case 'Wi-Fi':
        return Icons.wifi;
      case 'Phone':
        return Icons.phone;
      case 'Email':
        return Icons.email;
      default:
        return Icons.qr_code_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,

      body: SafeArea(
        child: buildHome(),
      ),

      // BOTTOM NAVIGATION
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(
            top: BorderSide(
              color: Color(0xFFECEEF3),
            ),
          ),
        ),

        child: BottomNavigationBar(
          currentIndex: selectedIndex,

          onTap: (index) {
            if (index == 0) {
              setState(() {
                selectedIndex = 0;
              });
            } else if (index == 1) {
              openCreatePage();
            } else if (index == 2) {
              openHistoryPage();
            } else if (index == 3) {
              openSettingsPage();
            }
          },

          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          selectedItemColor: blue,
          unselectedItemColor: const Color(0xFF9AA3B2),

          selectedLabelStyle: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),

          unselectedLabelStyle: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),

          elevation: 0,

          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home_rounded),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.add_box_outlined),
              label: 'Create',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.history_rounded),
              label: 'History',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.settings_outlined),
              label: 'Settings',
            ),
          ],
        ),
      ),
    );
  }

  // HOME UI
  Widget buildHome() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(22, 28, 22, 24),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          const Text(
            'What will you scan?',
            style: TextStyle(
              color: dark,
              fontSize: 27,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.6,
            ),
          ),

          const SizedBox(height: 30),

          // SCAN QR BANNER
          GestureDetector(
            onTap: openScannerPage,

            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),

              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFF2864E8),
                    Color(0xFF3476F3),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),

                borderRadius: BorderRadius.circular(27),

                boxShadow: [
                  BoxShadow(
                    color: blue.withOpacity(0.18),
                    blurRadius: 22,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),

              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,

                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 11,
                            vertical: 8,
                          ),

                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(30),
                          ),

                          child: const Row(
                            mainAxisSize: MainAxisSize.min,

                            children: [
                              Icon(
                                Icons.circle,
                                color: Color(0xFF7EF0B0),
                                size: 8,
                              ),

                              SizedBox(width: 7),

                              Text(
                                'CAMERA READY',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 16),

                        const Text(
                          'Scan a QR code',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 23,
                            fontWeight: FontWeight.w800,
                          ),
                        ),

                        const SizedBox(height: 9),

                        const Text(
                          'Fast, secure and works instantly.',
                          style: TextStyle(
                            color: Color(0xFFDCE8FF),
                            fontSize: 13,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(width: 12),

                  Container(
                    width: 88,
                    height: 96,

                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(25),
                    ),

                    child: const Icon(
                      Icons.qr_code_scanner_rounded,
                      color: blue,
                      size: 50,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 30),

          const Text(
            'Quick actions',
            style: TextStyle(
              color: dark,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),

          const SizedBox(height: 15),

          Row(
            children: [
              Expanded(
                child: quickAction(
                  icon: Icons.qr_code_2_rounded,
                  title: 'Create QR',
                  subtitle: 'Links, Wi-Fi & more',
                  iconColor: blue,
                  iconBg: const Color(0xFFEDF3FF),
                  onTap: openCreatePage,
                ),
              ),

              const SizedBox(width: 14),

              Expanded(
                child: quickAction(
                  icon: Icons.access_time_rounded,
                  title: 'History',
                  subtitle: 'Browse recent items',
                  iconColor: const Color(0xFF20A8C9),
                  iconBg: const Color(0xFFE8FAFD),
                  onTap: openHistoryPage,
                ),
              ),
            ],
          ),

          const SizedBox(height: 27),

          // RECENT SCANS CARD
          Container(
            width: double.infinity,

            constraints: const BoxConstraints(
              minHeight: 300,
            ),

            padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),

            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(25),

              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF26334D).withOpacity(0.035),
                  blurRadius: 20,
                  offset: const Offset(0, 6),
                ),
              ],
            ),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Recent scans',
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                          color: dark,
                        ),
                      ),
                    ),

                    GestureDetector(
                      onTap: openHistoryPage,

                      child: const Text(
                        'See all',
                        style: TextStyle(
                          color: blue,
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 18),

                // LOADING
                if (recentLoading)
                  const SizedBox(
                    height: 205,
                    child: Center(
                      child: CircularProgressIndicator(
                        color: blue,
                      ),
                    ),
                  )

                // EMPTY STATE
                else if (recentScans.isEmpty)
                  const SizedBox(
                    height: 205,

                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,

                        children: [
                          Icon(
                            Icons.qr_code_2_rounded,
                            size: 42,
                            color: Color(0xFFD5DCE8),
                          ),

                          SizedBox(height: 10),

                          Text(
                            'No recent scans yet',
                            style: TextStyle(
                              color: muted,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )

                // SHOW RECENT SCANS
                else
                  ...recentScans.map((scan) {
                    final type =
                    (scan['type'] ?? 'Text').toString();

                    final data =
                    (scan['data'] ?? '').toString();

                    final date =
                    (scan['date'] ?? '').toString();

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 16),

                      child: recentItem(
                        icon: getQRIcon(type),
                        iconColor: blue,
                        iconBg: const Color(0xFFEDF3FF),
                        title: type,
                        subtitle: data,
                        time: formatDate(date),
                        onTap: openHistoryPage,
                      ),
                    );
                  }),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // QUICK ACTION WIDGET
  Widget quickAction({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color iconColor,
    required Color iconBg,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(22),

      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),

        child: Container(
          height: 125,
          padding: const EdgeInsets.all(17),

          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),

            boxShadow: [
              BoxShadow(
                color: const Color(0xFF26334D).withOpacity(0.025),
                blurRadius: 14,
                offset: const Offset(0, 5),
              ),
            ],
          ),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,

                    decoration: BoxDecoration(
                      color: iconBg,
                      borderRadius: BorderRadius.circular(13),
                    ),

                    child: Icon(
                      icon,
                      color: iconColor,
                      size: 25,
                    ),
                  ),

                  const Spacer(),

                  const Icon(
                    Icons.north_east_rounded,
                    color: muted,
                    size: 19,
                  ),
                ],
              ),

              const Spacer(),

              Text(
                title,
                style: const TextStyle(
                  color: dark,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),

              const SizedBox(height: 4),

              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,

                style: const TextStyle(
                  color: muted,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // RECENT SCAN ITEM
  Widget recentItem({
    required IconData icon,
    required Color iconColor,
    required Color iconBg,
    required String title,
    required String subtitle,
    required String time,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(15),

      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),

        child: Row(
          children: [
            Container(
              width: 51,
              height: 51,

              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(16),
              ),

              child: Icon(
                icon,
                color: iconColor,
                size: 25,
              ),
            ),

            const SizedBox(width: 13),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,

                    style: const TextStyle(
                      color: dark,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),

                  const SizedBox(height: 5),

                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,

                    style: const TextStyle(
                      color: muted,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(width: 8),

            Text(
              time,
              style: const TextStyle(
                color: muted,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
