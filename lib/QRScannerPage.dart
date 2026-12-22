
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:url_launcher/url_launcher.dart';
import 'QRHistoryStorage.dart';

class QRScannerPage extends StatefulWidget {
  const QRScannerPage({super.key});

  @override
  State<QRScannerPage> createState() => _QRScannerPageState();
}

class _QRScannerPageState extends State<QRScannerPage> {
  String scannedCode = '';
  bool isSaving = false;

  String getQRType(String code) {
    if (code.startsWith('WIFI:')) {
      return 'Wi-Fi';
    } else if (code.startsWith('mailto:') || code.contains('@')) {
      return 'Email';
    } else if (code.startsWith('tel:')) {
      return 'Phone';
    } else if (code.startsWith('http://') ||
        code.startsWith('https://') ||
        code.startsWith('www.')) {
      return 'Website';
    } else {
      return 'Text';
    }
  }

  String get qrType => getQRType(scannedCode);

  String get wifiName {
    final match = RegExp(r'S:([^;]*)').firstMatch(scannedCode);
    return match?.group(1) ?? '';
  }

  String get wifiPassword {
    final match = RegExp(r'P:([^;]*)').firstMatch(scannedCode);
    return match?.group(1) ?? '';
  }

  Future<void> handleDetection(BarcodeCapture capture) async {
    if (scannedCode.isNotEmpty || isSaving) return;
    if (capture.barcodes.isEmpty) return;

    final code = capture.barcodes.first.rawValue;
    if (code == null || code.isEmpty) return;

    final type = getQRType(code);

    setState(() {
      scannedCode = code;
      isSaving = true;
    });

    try {
      await QRHistoryStorage.saveScan(type, code);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('QR saved in History successfully'),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Unable to save QR: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  Future<void> openWebsite() async {
    String link = scannedCode;

    if (link.startsWith('www.')) {
      link = 'https://$link';
    }

    final uri = Uri.tryParse(link);

    if (uri != null) {
      final success = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );

      if (!success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Unable to open website'),
          ),
        );
      }
    }
  }

  Future<void> makeCall() async {
    String number = scannedCode.replaceFirst('tel:', '');
    await launchUrl(Uri.parse('tel:$number'));
  }

  Future<void> sendEmail() async {
    String email = scannedCode.replaceFirst('mailto:', '');
    await launchUrl(Uri.parse('mailto:$email'));
  }

  void copyText(String text) {
    Clipboard.setData(ClipboardData(text: text));

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Copied to clipboard'),
      ),
    );
  }

  Widget actionButton(String text, VoidCallback action) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: action,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xff694CF6),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.all(15),
        ),
        child: Text(text),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,

      appBar: AppBar(
        title: const Text('Scan QR Code'),
        backgroundColor: const Color(0xff694CF6),
        foregroundColor: Colors.white,
      ),

      body: Column(
        children: [
          // QR CAMERA
          Expanded(
            child: MobileScanner(
              onDetect: (capture) {
                handleDetection(capture);
              },
            ),
          ),

          // SCANNED RESULT
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            color: colors.surface,
            child: Column(
              children: [
                Text(
                  'Scanned Result',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: colors.onSurface,
                  ),
                ),

                const SizedBox(height: 10),

                Text(
                  scannedCode.isEmpty
                      ? 'Point camera at a QR code'
                      : 'Type: $qrType',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: colors.onSurface,
                  ),
                ),

                const SizedBox(height: 10),

                SelectableText(
                  scannedCode.isEmpty ? '' : scannedCode,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: colors.onSurface),
                ),

                if (isSaving) ...[
                  const SizedBox(height: 10),
                  const CircularProgressIndicator(),
                  const SizedBox(height: 5),
                  Text(
                    'Saving QR...',
                    style: TextStyle(color: colors.onSurface),
                  ),
                ],

                const SizedBox(height: 15),

                if (scannedCode.isNotEmpty) ...[
                  if (qrType == 'Website')
                    actionButton('Open Website', openWebsite),

                  if (qrType == 'Phone')
                    actionButton('Call', makeCall),

                  if (qrType == 'Email')
                    actionButton('Send Email', sendEmail),

                  if (qrType == 'Wi-Fi') ...[
                    Text(
                      'Network: $wifiName',
                      style: TextStyle(color: colors.onSurface),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      'Password: $wifiPassword',
                      style: TextStyle(color: colors.onSurface),
                    ),
                    const SizedBox(height: 10),

                    actionButton(
                      'Copy Wi-Fi Details',
                          () => copyText(
                        'Network: $wifiName\nPassword: $wifiPassword',
                      ),
                    ),
                  ],

                  if (qrType == 'Text')
                    actionButton(
                      'Copy Text',
                          () => copyText(scannedCode),
                    ),

                  const SizedBox(height: 10),
                ],

                actionButton(
                  'Scan Again',
                      () {
                    if (isSaving) return;

                    setState(() {
                      scannedCode = '';
                    });
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
