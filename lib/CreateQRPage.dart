
import 'package:flutter/material.dart';
import 'QRInputPage.dart';

class CreateQRPage extends StatefulWidget {
  const CreateQRPage({super.key});

  @override
  State<CreateQRPage> createState() => _CreateQRPageState();
}

class _CreateQRPageState extends State<CreateQRPage> {
  final Color blue = const Color(0xFF2864E8);

  String selectedType = 'URL';

  Widget typeCard(String title, IconData icon) {
    final colors = Theme.of(context).colorScheme;
    bool isSelected = selectedType == title;

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedType = title;
        });

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => QRInputPage(type: title),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? blue
                : colors.outline.withOpacity(0.3),
            width: isSelected ? 2 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(
                Theme.of(context).brightness == Brightness.dark
                    ? 0.12
                    : 0.03,
              ),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 36,
              color: isSelected
                  ? blue
                  : colors.onSurface.withOpacity(0.7),
            ),

            const SizedBox(height: 10),

            Text(
              title,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: isSelected ? blue : colors.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isDark =
        Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,

      appBar: AppBar(
        title: const Text(
          'Generate QR',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: colors.surface,
        foregroundColor: colors.onSurface,
        elevation: 0,
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            Text(
              'Choose QR Type',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: colors.onSurface,
              ),
            ),

            const SizedBox(height: 6),

            Text(
              'Pick a type to create your code',
              style: TextStyle(
                fontSize: 15,
                color: colors.onSurface.withOpacity(0.6),
              ),
            ),

            const SizedBox(height: 20),

            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,

                children: [
                  typeCard('Text', Icons.notes_rounded),
                  typeCard('URL', Icons.language_rounded),
                  typeCard('Wi-Fi', Icons.wifi_rounded),
                  typeCard('Contact', Icons.person_outline_rounded),
                  typeCard('Email', Icons.mail_outline_rounded),
                  typeCard('Phone', Icons.phone_outlined),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
