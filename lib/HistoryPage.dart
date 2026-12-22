
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'QRHistoryStorage.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage>
    with SingleTickerProviderStateMixin {

  List<Map<String, dynamic>> history = [];
  bool loading = true;

  late TabController tabController;

  final Color purple = const Color(0xff694CF6);

  final TextEditingController searchController =
  TextEditingController();

  String searchQuery = '';

  @override
  void initState() {
    super.initState();

    tabController = TabController(length: 2, vsync: this);
    loadHistory();
  }

  @override
  void dispose() {
    tabController.dispose();
    searchController.dispose();
    super.dispose();
  }

  // LOAD HISTORY
  Future<void> loadHistory() async {
    final data = await QRHistoryStorage.getHistory();

    if (!mounted) return;

    setState(() {
      history = data;
      loading = false;
    });
  }

  // FILTER CREATED AND SCANNED
  List<Map<String, dynamic>> getFilteredHistory(String action) {
    return history.where((item) {
      final itemAction = item['action'] ?? 'Scanned';
      return itemAction == action;
    }).toList();
  }

  // SEARCH HISTORY
  List<Map<String, dynamic>> searchHistory(String action) {
    final items = getFilteredHistory(action);

    if (searchQuery.isEmpty) {
      return items;
    }

    return items.where((item) {
      final type =
      (item['type'] ?? '').toString().toLowerCase();

      final data =
      (item['data'] ?? '').toString().toLowerCase();

      return type.contains(searchQuery) ||
          data.contains(searchQuery);
    }).toList();
  }

  // GET ICON
  IconData getIcon(String type) {
    switch (type) {
      case 'Website':
      case 'URL':
        return Icons.language;
      case 'Wi-Fi':
        return Icons.wifi;
      case 'Phone':
        return Icons.phone;
      case 'Email':
        return Icons.email;
      default:
        return Icons.text_snippet;
    }
  }

  // DELETE ONE ITEM
  Future<void> deleteItem(Map<String, dynamic> item) async {
    final colors = Theme.of(context).colorScheme;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: colors.surface,
        title: const Text('Delete QR'),
        content: const Text(
          'Do you want to delete this QR?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final index = history.indexOf(item);

      if (index != -1) {
        await QRHistoryStorage.deleteItem(index);
        await loadHistory();
      }
    }
  }

  // CLEAR CURRENT TAB HISTORY
  Future<void> clearHistory() async {
    final currentTab =
    tabController.index == 0 ? 'Created' : 'Scanned';

    final colors = Theme.of(context).colorScheme;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: colors.surface,
        title: const Text('Clear History'),
        content: Text(
          'Delete all $currentTab QR history?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Clear'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final indexes = <int>[];

      for (int i = 0; i < history.length; i++) {
        final itemAction = history[i]['action'] ?? 'Scanned';

        if (itemAction == currentTab) {
          indexes.add(i);
        }
      }

      for (final index in indexes.reversed) {
        await QRHistoryStorage.deleteItem(index);
      }

      await loadHistory();
    }
  }

  // OPEN WEBSITE
  Future<void> openWebsite(String data) async {
    String link = data;

    if (link.startsWith('www.')) {
      link = 'https://$link';
    }

    final uri = Uri.tryParse(link);

    if (uri != null) {
      await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
    }
  }

  // CALL
  Future<void> makeCall(String data) async {
    final number = data.replaceFirst('tel:', '');
    await launchUrl(Uri.parse('tel:$number'));
  }

  // EMAIL
  Future<void> sendEmail(String data) async {
    final email = data.replaceFirst('mailto:', '');
    await launchUrl(Uri.parse('mailto:$email'));
  }

  // COPY DATA
  void copyData(String data) {
    Clipboard.setData(ClipboardData(text: data));

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Copied to clipboard'),
      ),
    );
  }

  // SHOW QR DETAILS
  void showDetails(Map<String, dynamic> item) {
    final type = (item['type'] ?? 'Text').toString();
    final data = (item['data'] ?? '').toString();

    final colors = Theme.of(context).colorScheme;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: colors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(25),
        ),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: SafeArea(
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [

                  // QR CODE PREVIEW
                  Container(
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: Colors.grey.shade300,
                      ),
                    ),
                    child: QrImageView(
                      data: data,
                      version: QrVersions.auto,
                      size: 200,
                      backgroundColor: Colors.white,
                    ),
                  ),

                  const SizedBox(height: 15),

                  Text(
                    'QR Code Preview',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: colors.onSurface,
                    ),
                  ),

                  const SizedBox(height: 20),

                  // TYPE ICON
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: purple,
                    child: Icon(
                      getIcon(type),
                      size: 30,
                      color: Colors.white,
                    ),
                  ),

                  const SizedBox(height: 15),

                  // QR TYPE
                  Text(
                    type,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: colors.onSurface,
                    ),
                  ),

                  const SizedBox(height: 15),

                  // QR DATA
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: Theme.of(context).brightness ==
                          Brightness.dark
                          ? colors.surfaceContainerHighest
                          : const Color(0xffF7F7FC),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: SelectableText(
                      data,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: colors.onSurface,
                      ),
                    ),
                  ),

                  const SizedBox(height: 22),

                  // WEBSITE BUTTON
                  if (type == 'Website' || type == 'URL')
                    detailButton(
                      'Open Website',
                      Icons.open_in_browser,
                          () => openWebsite(data),
                    ),

                  // PHONE BUTTON
                  if (type == 'Phone')
                    detailButton(
                      'Call',
                      Icons.phone,
                          () => makeCall(data),
                    ),

                  // EMAIL BUTTON
                  if (type == 'Email')
                    detailButton(
                      'Send Email',
                      Icons.email,
                          () => sendEmail(data),
                    ),

                  // COPY BUTTON
                  detailButton(
                    type == 'Wi-Fi' || type == 'Text'
                        ? 'Copy Details'
                        : 'Copy Result',
                    Icons.copy_all,
                        () => copyData(data),
                  ),

                  const SizedBox(height: 5),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // MODERN DETAIL BUTTON
  Widget detailButton(
      String text,
      IconData icon,
      VoidCallback action,
      ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: SizedBox(
        width: double.infinity,
        height: 55,
        child: ElevatedButton.icon(
          onPressed: action,
          icon: Icon(
            icon,
            size: 21,
          ),
          label: Text(
            text,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: purple,
            foregroundColor: Colors.white,
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        ),
      ),
    );
  }

  // HISTORY LIST
  Widget historyList(String action) {
    final filteredHistory = searchHistory(action);
    final colors = Theme.of(context).colorScheme;

    if (filteredHistory.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              searchQuery.isNotEmpty
                  ? Icons.search_off
                  : action == 'Created'
                  ? Icons.qr_code_2
                  : Icons.qr_code_scanner,
              size: 75,
              color: colors.onSurface.withOpacity(0.4),
            ),

            const SizedBox(height: 15),

            Text(
              searchQuery.isNotEmpty
                  ? 'No Search Results'
                  : 'No $action QR History',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: colors.onSurface,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              searchQuery.isNotEmpty
                  ? 'Try another search'
                  : 'Your QR codes will appear here',
              style: TextStyle(
                color: colors.onSurface.withOpacity(0.6),
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(15),
      itemCount: filteredHistory.length,
      itemBuilder: (context, index) {
        final item = filteredHistory[index];

        return Card(
          color: colors.surface,
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            contentPadding: const EdgeInsets.all(15),

            onTap: () => showDetails(item),

            leading: CircleAvatar(
              backgroundColor: purple,
              child: Icon(
                getIcon(
                  (item['type'] ?? 'Text').toString(),
                ),
                color: Colors.white,
              ),
            ),

            title: Text(
              (item['type'] ?? 'Text').toString(),
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: colors.onSurface,
              ),
            ),

            subtitle: Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    (item['data'] ?? '').toString(),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: colors.onSurface.withOpacity(0.75),
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    (item['date'] ?? '').toString(),
                    style: TextStyle(
                      fontSize: 12,
                      color: colors.onSurface.withOpacity(0.5),
                    ),
                  ),
                ],
              ),
            ),

            trailing: IconButton(
              icon: const Icon(
                Icons.delete_outline,
                color: Colors.red,
              ),
              onPressed: () => deleteItem(item),
            ),
          ),
        );
      },
    );
  }

  // MAIN UI
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    final currentTab =
    tabController.index == 0 ? 'Created' : 'Scanned';

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,

      appBar: AppBar(
        title: const Text(
          'QR History',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),

        backgroundColor: purple,
        foregroundColor: Colors.white,

        actions: [
          if (!loading &&
              getFilteredHistory(currentTab).isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: clearHistory,
            ),
        ],

        bottom: TabBar(
          controller: tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,

          onTap: (index) {
            setState(() {});
          },

          tabs: const [
            Tab(
              icon: Icon(Icons.qr_code_2),
              text: 'Created QR',
            ),
            Tab(
              icon: Icon(Icons.qr_code_scanner),
              text: 'Scanned QR',
            ),
          ],
        ),
      ),

      body: loading
          ? const Center(
        child: CircularProgressIndicator(),
      )
          : Column(
        children: [

          // SEARCH BAR
          Padding(
            padding: const EdgeInsets.all(15),
            child: TextField(
              controller: searchController,

              onChanged: (value) {
                setState(() {
                  searchQuery =
                      value.toLowerCase().trim();
                });
              },

              style: TextStyle(
                color: colors.onSurface,
              ),

              decoration: InputDecoration(
                hintText: 'Search QR History...',

                hintStyle: TextStyle(
                  color: colors.onSurface.withOpacity(0.5),
                ),

                prefixIcon: const Icon(
                  Icons.search,
                ),

                suffixIcon: searchQuery.isNotEmpty
                    ? IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () {
                    searchController.clear();

                    setState(() {
                      searchQuery = '';
                    });
                  },
                )
                    : null,

                filled: true,
                fillColor: colors.surface,

                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide.none,
                ),

                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide(
                    color: colors.outline.withOpacity(0.2),
                  ),
                ),

                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide(
                    color: purple,
                    width: 1.5,
                  ),
                ),
              ),
            ),
          ),

          // CREATED AND SCANNED TABS
          Expanded(
            child: TabBarView(
              controller: tabController,
              children: [
                historyList('Created'),
                historyList('Scanned'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
