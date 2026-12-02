import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:ovo_ui/Screen/Home/Component/userpayment.dart';
import 'package:ovo_ui/Screen/Home/Component/Qr_Scanner.dart';

class ScannerMain extends StatefulWidget {
  const ScannerMain({Key? key}) : super(key: key);

  @override
  _ScannerMainState createState() => _ScannerMainState();
}

class _ScannerMainState extends State<ScannerMain> {
  final MobileScannerController controller = MobileScannerController();
  String? barcodeValue;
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
        children: <Widget>[
          MobileScanner(
            controller: controller,
            onDetect: _onDetect,
          ),
          _buildScannerOverlay(context),
          Positioned(bottom: 10, child: _buildResult()),
        ],
      ),
    );
  }

  Widget _buildScannerOverlay(BuildContext context) {
    final size = MediaQuery.of(context).size.width * 0.8;
    return Container(
      decoration: ShapeDecoration(
        shape: QrScannerOverlayShape(
          borderColor: Colors.white,
          borderRadius: 10,
          borderLength: 20,
          borderWidth: 10,
          cutOutSize: size,
        ),
      ),
    );
  }

  Widget _buildResult() => Container(
        padding: EdgeInsets.all(12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          color: Colors.white24,
        ),
        child: Text(
          barcodeValue != null ? 'Result : $barcodeValue' : 'Scan a code',
          maxLines: 3,
        ),
      );

  void _onDetect(BarcodeCapture capture) {
    if (_isProcessing) return;

    final List<Barcode> barcodes = capture.barcodes;
    if (barcodes.isEmpty) return;

    final barcode = barcodes.first;
    if (barcode.rawValue == null) return;

    _isProcessing = true;
    setState(() => barcodeValue = barcode.rawValue);

    controller.stop();
    Navigator.of(context).push(MaterialPageRoute(builder: (context) {
      return UserPayment();
    }));
  }
}
