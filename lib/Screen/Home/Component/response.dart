import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';
import 'package:ovo_ui/Constant/Color.dart';
import 'package:ovo_ui/main_screen.dart';

class SuccessPage extends StatefulWidget {
  final String? id_user;
  final String? nominal;

  /// When set, the page shows a "Bukti Transaksi" button and opens this page
  /// automatically after a [_countdownSeconds] countdown.
  final Widget Function()? receiptPage;

  SuccessPage({this.id_user, this.nominal, this.receiptPage});

  @override
  _SuccessPage createState() => _SuccessPage();
}

class _SuccessPage extends State<SuccessPage> {
  static const _countdownSeconds = 8;

  Timer? _timer;
  int _remaining = _countdownSeconds;

  bool get _hasReceipt => widget.receiptPage != null;

  @override
  void initState() {
    super.initState();
    if (_hasReceipt) {
      _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (_remaining <= 1) {
          _openReceipt();
        } else {
          setState(() => _remaining--);
        }
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _stopCountdown() {
    _timer?.cancel();
    _timer = null;
  }

  /// Pushed (not replaced) so back from the receipt returns here.
  void _openReceipt() {
    _stopCountdown();
    if (!mounted) return;
    setState(() => _remaining = 0);
    Get.to(widget.receiptPage!);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          title: Text("Proses Transaksi"),
        ),
        backgroundColor: darkpurple,
        body: SingleChildScrollView(
            child: Center(
          child: Container(
            margin: EdgeInsets.all(20),
            child: Column(
              children: [
                Lottie.asset("assets/images/success_lottie.json",
                    height: 200, repeat: false),
                SizedBox(
                  height: 20,
                ),
                Text("Terima Kasih \nPembayaran Telah Berhasil Dilakukan",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontSize: 16,
                        color: Colors.white,
                        fontWeight: FontWeight.w600)),
                if (_hasReceipt && _timer != null) ...[
                  SizedBox(height: 12),
                  Text(
                    "Membuka bukti transaksi dalam $_remaining detik...",
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 14, color: Colors.white),
                  ),
                ],
                SizedBox(
                  height: 70,
                ),
                if (_hasReceipt) ...[
                  ElevatedButton.icon(
                    style: ButtonStyle(
                      backgroundColor:
                          MaterialStateProperty.all<Color>(Colors.white),
                    ),
                    onPressed: _openReceipt,
                    icon: Icon(Icons.receipt_long_rounded, color: darkpurple),
                    label: Text(
                      "Bukti Transaksi",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          fontSize: 16,
                          color: darkpurple,
                          fontWeight: FontWeight.w600),
                    ),
                  ),
                  SizedBox(height: 12),
                ],
                ElevatedButton(
                  style: ButtonStyle(
                    backgroundColor:
                        MaterialStateProperty.all<Color>(Colors.white),
                  ),
                  onPressed: () {
                    _stopCountdown();
                    Get.off(() => MainScreen());
                  },
                  child: Text(
                    "Kembali ke Beranda",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontSize: 16,
                        color: darkpurple,
                        fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
        )));
  }
}
