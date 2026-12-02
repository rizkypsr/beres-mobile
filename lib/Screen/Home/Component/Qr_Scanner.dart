import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:ovo_ui/Screen/Home/Component/pinpass.dart';
import 'package:fluttertoast/fluttertoast.dart';

class QrScanner extends StatefulWidget {
  final int? id_detail;
  final String? id_pelanggan;
  final String? Tipe;

  const QrScanner({Key? key, this.id_detail, this.id_pelanggan, this.Tipe})
      : super(key: key);

  @override
  _QrScannerState createState() => _QrScannerState();
}

class _QrScannerState extends State<QrScanner> {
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
    if (barcode.rawValue == null) {
      Fluttertoast.showToast(
          msg: "QR CODE Bermasalah, Scan Kembali",
          toastLength: Toast.LENGTH_LONG,
          gravity: ToastGravity.CENTER);
      return;
    }

    _isProcessing = true;
    setState(() => barcodeValue = barcode.rawValue);

    controller.stop();
    Navigator.of(context).push(MaterialPageRoute(builder: (context) {
      return PinPass(
        id_detail: widget.id_detail,
        id_pelanggan: widget.id_pelanggan,
        id_user: barcode.rawValue,
        Tipe: widget.Tipe,
      );
    }));
  }
}

class QrScannerOverlayShape extends ShapeBorder {
  final Color borderColor;
  final double borderWidth;
  final Color overlayColor;
  final double borderRadius;
  final double borderLength;
  final double cutOutSize;

  const QrScannerOverlayShape({
    this.borderColor = Colors.white,
    this.borderWidth = 3.0,
    this.overlayColor = const Color.fromRGBO(0, 0, 0, 0.5),
    this.borderRadius = 0,
    this.borderLength = 40,
    this.cutOutSize = 250,
  });

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.zero;

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) => Path();

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    return Path()
      ..addRect(rect)
      ..addRRect(RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: rect.center,
          width: cutOutSize,
          height: cutOutSize,
        ),
        Radius.circular(borderRadius),
      ))
      ..fillType = PathFillType.evenOdd;
  }

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    final paint = Paint()
      ..color = overlayColor
      ..style = PaintingStyle.fill;

    final cutOut = Rect.fromCenter(
      center: rect.center,
      width: cutOutSize,
      height: cutOutSize,
    );

    canvas.drawPath(getOuterPath(rect), paint);

    final borderPaint = Paint()
      ..color = borderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = borderWidth;

    final borderRect = RRect.fromRectAndRadius(cutOut, Radius.circular(borderRadius));
    
    // Draw corners
    final path = Path();
    // Top left
    path.moveTo(cutOut.left, cutOut.top + borderLength);
    path.lineTo(cutOut.left, cutOut.top + borderRadius);
    path.quadraticBezierTo(cutOut.left, cutOut.top, cutOut.left + borderRadius, cutOut.top);
    path.lineTo(cutOut.left + borderLength, cutOut.top);
    // Top right
    path.moveTo(cutOut.right - borderLength, cutOut.top);
    path.lineTo(cutOut.right - borderRadius, cutOut.top);
    path.quadraticBezierTo(cutOut.right, cutOut.top, cutOut.right, cutOut.top + borderRadius);
    path.lineTo(cutOut.right, cutOut.top + borderLength);
    // Bottom right
    path.moveTo(cutOut.right, cutOut.bottom - borderLength);
    path.lineTo(cutOut.right, cutOut.bottom - borderRadius);
    path.quadraticBezierTo(cutOut.right, cutOut.bottom, cutOut.right - borderRadius, cutOut.bottom);
    path.lineTo(cutOut.right - borderLength, cutOut.bottom);
    // Bottom left
    path.moveTo(cutOut.left + borderLength, cutOut.bottom);
    path.lineTo(cutOut.left + borderRadius, cutOut.bottom);
    path.quadraticBezierTo(cutOut.left, cutOut.bottom, cutOut.left, cutOut.bottom - borderRadius);
    path.lineTo(cutOut.left, cutOut.bottom - borderLength);

    canvas.drawPath(path, borderPaint);
  }

  @override
  ShapeBorder scale(double t) => this;
}
