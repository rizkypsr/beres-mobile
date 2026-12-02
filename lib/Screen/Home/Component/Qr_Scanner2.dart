import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:ovo_ui/Constant/ProductJsModel.dart';
import 'package:ovo_ui/Screen/Home/Component/confirm.dart';
import 'package:ovo_ui/Screen/Home/Component/confirmjs.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:ovo_ui/Screen/Home/Component/Qr_Scanner.dart';

class QrScanner2 extends StatefulWidget {
  final String? namapengirim;
  final String? id_pengirim;
  final String? Tipe;
  final String? nominal;
  final String? id_user;
  final String? nama;
  final String? nomor;
  final String? Alamat;
  final String? Jenis_Sampah;
  final int? kecamatan;
  final List<JenisSampahBody>? listSampah;

  const QrScanner2({
    Key? key,
    this.namapengirim,
    this.id_pengirim,
    this.Tipe,
    this.nominal,
    this.id_user,
    this.nama,
    this.nomor,
    this.Alamat,
    this.Jenis_Sampah,
    this.kecamatan,
    this.listSampah,
  }) : super(key: key);

  @override
  _QrScannerState2 createState() => _QrScannerState2();
}

class _QrScannerState2 extends State<QrScanner2> {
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

    if (widget.Tipe == 'Transfer2') {
      Navigator.of(context).push(MaterialPageRoute(builder: (context) {
        return confirm(
          id_pengirim: widget.id_user!,
          namapengirim: widget.namapengirim!,
          id_user: barcode.rawValue!,
          nominal: widget.nominal!,
        );
      }));
    } else if (widget.Tipe == 'Jual Sampah') {
      Navigator.of(context).push(MaterialPageRoute(builder: (context) {
        return confirmjs(
          id_user: barcode.rawValue!,
          listSampah: widget.listSampah!,
        );
      }));
    } else {
      Fluttertoast.showToast(
          msg: "QR CODE Bermasalah, Scan Kembali",
          toastLength: Toast.LENGTH_LONG,
          gravity: ToastGravity.CENTER);
    }
  }
}
