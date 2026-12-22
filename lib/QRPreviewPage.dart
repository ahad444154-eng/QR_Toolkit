
import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:screenshot/screenshot.dart';
import 'package:image_gallery_saver_plus/image_gallery_saver_plus.dart';
import 'package:share_plus/share_plus.dart';
import 'package:cross_file/cross_file.dart';
import 'QRHistoryStorage.dart';

class QRPreviewPage extends StatefulWidget {
  final String type;
  final String data;

  const QRPreviewPage({
    super.key,
    required this.type,
    required this.data,
  });

  @override
  State<QRPreviewPage> createState() => _QRPreviewPageState();
}

class _QRPreviewPageState extends State<QRPreviewPage> {
  final ScreenshotController screenshotController =
  ScreenshotController();

  bool isSaving = false;
  bool isSharing = false;

  final Color blue = const Color(0xFF2864E8);

  // SAVE CREATED QR IN HISTORY
  @override
  void initState() {
    super.initState();

    QRHistoryStorage.saveCreated(widget.type, widget.data);
  }

  // SAVE QR CODE
  Future<void> saveQR() async {
    setState(() {
      isSaving = true;
    });

    try {
      final image = await screenshotController.capture();

      if (image != null) {
        final result = await ImageGallerySaverPlus.saveImage(
          image,
          name: 'QR_Code',
        );

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                result['isSuccess'] == true
                    ? 'QR Code saved successfully!'
                    : 'Could not save QR Code',
              ),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }

    if (mounted) {
      setState(() {
        isSaving = false;
      });
    }
  }

  // SHARE QR CODE
  Future<void> shareQR() async {
    setState(() {
      isSharing = true;
    });

    try {
      final image = await screenshotController.capture();

      if (image != null) {
        final file = XFile.fromData(
          image,
          mimeType: 'image/png',
          name: 'QR_Code.png',
        );

        await SharePlus.instance.share(
          ShareParams(
            files: [file],
            text: 'My QR Code',
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }

    if (mounted) {
      setState(() {
        isSharing = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,

      appBar: AppBar(
        backgroundColor: colors.surface,
        foregroundColor: colors.onSurface,
        elevation: 0,

        title: const Text('Your QR Code'),
      ),

      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20),

          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 20),

              // QR IMAGE
              Screenshot(
                controller: screenshotController,

                child: Container(
                  padding: const EdgeInsets.all(20),

                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),

                  child: QrImageView(
                    data: widget.data,
                    size: 220,
                    backgroundColor: Colors.white,
                  ),
                ),
              ),

              const SizedBox(height: 20),

              Text(
                'Scan this QR code to access your information.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: colors.onSurface,
                ),
              ),

              const SizedBox(height: 20),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(15),

                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(
                    color: colors.outline.withValues(alpha: 0.3),
                  ),
                ),

                child: Text(
                  widget.data,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: colors.onSurface,
                  ),
                ),
              ),

              const SizedBox(height: 30),

              // SAVE BUTTON
              SizedBox(
                width: double.infinity,
                height: 55,

                child: ElevatedButton.icon(
                  onPressed: isSaving ? null : saveQR,

                  icon: isSaving
                      ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                    ),
                  )
                      : const Icon(Icons.download),

                  label: Text(
                    isSaving ? 'Saving...' : 'Save QR Code',
                  ),

                  style: ElevatedButton.styleFrom(
                    backgroundColor: blue,
                    foregroundColor: Colors.white,
                  ),
                ),
              ),

              const SizedBox(height: 15),

              // SHARE BUTTON
              SizedBox(
                width: double.infinity,
                height: 55,

                child: ElevatedButton.icon(
                  onPressed: isSharing ? null : shareQR,

                  icon: isSharing
                      ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                    ),
                  )
                      : const Icon(Icons.share),

                  label: Text(
                    isSharing ? 'Sharing...' : 'Share QR Code',
                  ),

                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                  ),
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
