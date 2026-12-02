import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:ovo_ui/Constant/Color.dart';
import 'package:ovo_ui/core/presentations/widgets/app_snackbar.dart';
import 'package:ovo_ui/features/transfer/controllers/nominal_chip_controller.dart';
import 'package:ovo_ui/features/transfer/controllers/transfer_controller.dart';
import 'package:ovo_ui/features/transfer/presentations/confirmation_transfer_screen.dart';
import 'package:ovo_ui/features/transfer/presentations/widgets/saldo_source_card.dart';
import 'package:ovo_ui/features/verification/presentations/verification_screen.dart';
import 'package:ovo_ui/features/verification/widgets/text_field_regular.dart';

class TransferSaldoScreen extends StatelessWidget {
  TransferSaldoScreen({Key? key, required this.userId}) : super(key: key);

  final String userId;
  final Map<String, double> options = {
    '20.000': 20000,
    '50.000': 50000,
    '100.000': 100000,
  };

  final TextEditingController nominalController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final NominalChipController chipController = NominalChipController();
    final TransferController transferController =
        Get.find<TransferController>();

    return Scaffold(
      appBar: AppBar(
        title: Text("Transfer/Pembayaran"),
      ),
      backgroundColor: greybgcolor,
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
            ),
            child: SaldoSourceCard(controller: transferController),
          ),
          const SizedBox(height: 16),
          Container(
            color: Colors.white,
            width: double.infinity,
            height: 250,
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 12),
                Text(
                  'Pilih Nominal',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Obx(
                  () => Wrap(
                    spacing: 16.0,
                    children: options.entries.map((entry) {
                      return ChoiceChip(
                        label: Text(entry.key),
                        selected:
                            chipController.selectedIndex.value == entry.value,
                        onSelected: (bool selected) {
                          if (selected) {
                            chipController
                                .changeSelectedIndex(entry.value.toInt());
                            return;
                          }

                          chipController.selectedIndex.value = 0;
                        },
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Atau masukan nominal di sini',
                ),
                const SizedBox(height: 12),
                TextFieldRegular(
                  controller: nominalController,
                  keyboardType: TextInputType.number,
                  hintText: 'Masukan nominal',
                ),
              ],
            ),
          )
        ],
      ),
      bottomNavigationBar: BottomAppBar(
        elevation: 10,
        color: Colors.white,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Obx(() {
              if (transferController.isLoadingPost.value) {
                return Center(
                  child: CircularProgressIndicator(),
                );
              }

              return ElevatedButton(
                onPressed: () => _onTransferPressed(
                    context, chipController, transferController),
                style: ElevatedButton.styleFrom(
                  backgroundColor: darkpurple,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  padding: EdgeInsets.symmetric(vertical: 16),
                  minimumSize: Size(double.infinity, 50),
                ),
                child: Text(
                  'Transfer',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  /// Accepts plain digits ("10000") or dot thousand separators ("10.000").
  int? _parseNominal(String raw) {
    var text = raw.replaceAll(' ', '');
    if (RegExp(r'^\d{1,3}(\.\d{3})+$').hasMatch(text)) {
      text = text.replaceAll('.', '');
    }
    if (!RegExp(r'^\d+$').hasMatch(text)) return null;
    return int.tryParse(text);
  }

  /// Runs every check before moving on; validation errors are shown as a
  /// snackbar and stop the flow. Only backend failures reach the failed page.
  Future<void> _onTransferPressed(
    BuildContext context,
    NominalChipController chipController,
    TransferController transferController,
  ) async {
    // Unfocus the field itself (not the scope) so the route does not
    // re-focus it and pop the keyboard back up when returning here.
    FocusManager.instance.primaryFocus?.unfocus();

    // 1. Nominal
    final int nominal;
    if (chipController.selectedIndex.value != 0) {
      nominal = chipController.selectedIndex.value;
    } else {
      final raw = nominalController.text.trim();
      if (raw.isEmpty) {
        showAppSnackbar('Pilih atau masukkan nominal transfer');
        return;
      }
      final parsed = _parseNominal(raw);
      if (parsed == null) {
        showAppSnackbar('Nominal hanya boleh berisi angka');
        return;
      }
      nominal = parsed;
    }

    if (nominal <= 0) {
      showAppSnackbar('Nominal harus lebih dari 0');
      return;
    }

    // 2. Saldo
    final sender = transferController.customer.value;
    if (sender == null) {
      showAppSnackbar('Data saldo belum dimuat, silakan coba lagi');
      return;
    }

    if (nominal > sender.saldoCustomer) {
      final saldo =
          NumberFormat.decimalPattern('id').format(sender.saldoCustomer);
      showAppSnackbar('Saldo tidak mencukupi. Saldo kamu $saldo Poin');
      return;
    }

    final resultDialog = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Konfirmasi'),
          content: Text('Anda yakin ingin melakukan transfer?'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(false);
              },
              child: Text(
                'Batal',
                style: TextStyle(color: Colors.red),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(true);
              },
              child: Text(
                'Transfer',
                style: TextStyle(color: darkpurple),
              ),
            ),
          ],
        );
      },
    );

    if (resultDialog != true) return;

    final result = await Get.to(() => VerificationScreen(
          needPin: false,
          title: 'Transfer menggunakan',
          barcodeLabel: 'Kirim dengan Barcode',
          userIdLabel: 'Kirim dengan User ID',
        ));

    if (result == null) return;

    // 3. Penerima
    final penerimaId = result.toString().trim();
    if (!RegExp(r'^\d+$').hasMatch(penerimaId)) {
      showAppSnackbar('User ID penerima tidak valid');
      return;
    }

    if (penerimaId == userId || penerimaId == sender.idCustomer.toString()) {
      showAppSnackbar('Tidak bisa transfer ke akun sendiri');
      return;
    }

    final penerima = await transferController.findCustomer(penerimaId);
    if (penerima == null) {
      showAppSnackbar('User ID penerima $penerimaId tidak ditemukan');
      return;
    }

    final resultConfirmation = await Get.to(() => ConfirmationTransferScreen(
          pengirimId: userId,
          penerimaId: penerimaId,
          nominal: nominal,
        ));

    if (resultConfirmation == null) return;

    transferController.postTransfer(userId, penerimaId, nominal);
  }
}
