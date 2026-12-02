import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:ovo_ui/core/presentations/widgets/app_snackbar.dart';
import 'package:ovo_ui/features/verification/presentations/verification_pin_screen.dart';
import 'package:ovo_ui/Screen/Home/Component/Qr_Scanner.dart';

class VerificationQrScreen extends StatefulWidget {
  const VerificationQrScreen({Key? key, this.needPin = true}) : super(key: key);

  final bool needPin;

  @override
  State<VerificationQrScreen> createState() => _VerificationQrScreenState();
}

class _VerificationQrScreenState extends State<VerificationQrScreen> {
  final MobileScannerController controller = MobileScannerController();
  bool _isProcessing = false;

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        alignment: Alignment.center,
        children: [
          MobileScanner(
            controller: controller,
            onDetect: _onDetect,
          ),
          Container(
            decoration: ShapeDecoration(
              shape: QrScannerOverlayShape(
                borderColor: Colors.white,
                borderRadius: 10,
                borderLength: 20,
                borderWidth: 10,
                cutOutSize: MediaQuery.of(context).size.width * 0.8,
              ),
            ),
          ),
          Container(
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              color: Colors.white24,
            ),
            child: Text(
              'Scan a code',
              maxLines: 3,
            ),
          ),
        ],
      ),
    );
  }

  void _onDetect(BarcodeCapture capture) async {
    if (_isProcessing) return;

    final List<Barcode> barcodes = capture.barcodes;
    if (barcodes.isEmpty) return;

    final barcode = barcodes.first;
    if (barcode.rawValue == null) return;

    _isProcessing = true;
    final int? userId = int.tryParse(barcode.rawValue!.trim());
    if (userId == null) {
      showAppSnackbar('QR code tidak valid, gunakan QR User ID Beres');
      // Debounce so the same bad code isn't reported on every frame.
      await Future.delayed(const Duration(seconds: 2));
      _isProcessing = false;
      return;
    }

    controller.stop();

    if (!widget.needPin) {
      Get.key.currentState?.pop(userId);
      return;
    }

    final isVerified = await Get.to(() => VerificationPinScreen(), arguments: {
      'userId': userId,
    });

    if (isVerified != null) {
      Get.key.currentState?.pop(isVerified);
    }
  }
}
