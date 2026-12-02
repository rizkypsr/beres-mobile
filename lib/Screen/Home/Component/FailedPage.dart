import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';
import 'package:ovo_ui/Constant/Color.dart';
import 'package:ovo_ui/main_screen.dart';

class FailedPage extends StatefulWidget {
  final String? id_user;
  final String? nominal;

  /// Reason shown under the title, e.g. the backend's error message.
  final String? message;

  FailedPage({this.id_user, this.nominal, this.message});

  @override
  _FailedPage createState() => _FailedPage();
}

class _FailedPage extends State<FailedPage> {
  @override
  Widget build(BuildContext context) {
    final buttonStyle = ElevatedButton.styleFrom(
      backgroundColor: Colors.white,
      minimumSize: const Size(220, 44),
    );
    final buttonTextStyle =
        TextStyle(fontSize: 16, color: darkpurple, fontWeight: FontWeight.w600);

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
                Lottie.asset("assets/images/payment_failed_lottie.json",
                    height: 200, repeat: false),
                SizedBox(
                  height: 20,
                ),
                Text("Maaf, transaksi tidak dapat dilakukan",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontSize: 16,
                        color: Colors.white,
                        fontWeight: FontWeight.w600)),
                if (widget.message != null) ...[
                  SizedBox(height: 16),
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      widget.message!,
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 14, color: Colors.white),
                    ),
                  ),
                ],
                SizedBox(
                  height: 50,
                ),
                ElevatedButton.icon(
                  style: buttonStyle,
                  onPressed: () => Navigator.of(context).maybePop(),
                  icon: Icon(Icons.refresh_rounded, color: darkpurple),
                  label: Text("Coba Lagi", style: buttonTextStyle),
                ),
                SizedBox(height: 12),
                ElevatedButton(
                  style: buttonStyle,
                  onPressed: () => Get.offAll(() => MainScreen()),
                  child: Text(
                    "Kembali ke Beranda",
                    textAlign: TextAlign.center,
                    style: buttonTextStyle,
                  ),
                ),
              ],
            ),
          ),
        )));
  }
}
