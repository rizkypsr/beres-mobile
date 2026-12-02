import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:gal/gal.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:ovo_ui/Constant/Color.dart';
import 'package:ovo_ui/Screen/Home/Component/Purple_BG.dart';
import 'package:ovo_ui/features/logs/controllers/transfer_receipt_controller.dart';
import 'package:ovo_ui/features/logs/models/transfer.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

enum TransferDirection { kirim, terima }

class TransferReceiptScreen extends StatefulWidget {
  const TransferReceiptScreen({
    Key? key,
    required this.transfer,
    required this.direction,
  }) : super(key: key);

  final Transfer transfer;
  final TransferDirection direction;

  @override
  State<TransferReceiptScreen> createState() => _TransferReceiptScreenState();
}

class _TransferReceiptScreenState extends State<TransferReceiptScreen> {
  static const _bulan = [
    'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni', 'Juli',
    'Agustus', 'September', 'Oktober', 'November', 'Desember',
  ];

  /// Wraps the part of the screen that is exported as an image.
  final GlobalKey _receiptKey = GlobalKey();

  late final TransferReceiptController controller;

  bool _isExporting = false;

  Transfer get transfer => widget.transfer;

  @override
  void initState() {
    super.initState();
    controller = Get.put(
      TransferReceiptController()..fetchPenerima(transfer.penerima),
      tag: 'receipt-${transfer.idTf}',
    );
  }

  /// Backend has no separate reference number; `id_tf` is the only identifier.
  String get _idTransaksi => transfer.idTf.toString();

  String get _fileName => 'bukti_transaksi_$_idTransaksi';

  String get _nominal {
    final value = int.tryParse(transfer.nominal);
    if (value == null) return '${transfer.nominal} Poin';
    return '${NumberFormat.decimalPattern('id').format(value)} Poin';
  }

  String get _tanggal {
    final date = DateTime.tryParse(transfer.tanggal);
    if (date == null) return transfer.tanggal;
    return '${date.day} ${_bulan[date.month - 1]} ${date.year}';
  }

  String? get _waktu {
    final createdAt = transfer.createdAt == null
        ? null
        : DateTime.tryParse(transfer.createdAt!);
    if (createdAt == null) return null;
    return DateFormat('HH:mm').format(createdAt.toLocal());
  }

  String get _jenis => widget.direction == TransferDirection.kirim
      ? 'Transfer Keluar'
      : 'Transfer Masuk';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bukti Transaksi'),
      ),
      backgroundColor: greybgcolor,
      body: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: RepaintBoundary(
          key: _receiptKey,
          child: Container(
            color: greybgcolor,
            child: Stack(
              children: [
                const PurpleBG(),
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
                  child: Column(
                    children: [
                      _buildHeader(),
                      const SizedBox(height: 20),
                      Obx(() => _buildDetailCard()),
                      const SizedBox(height: 16),
                      Text(
                        'Simpan bukti ini sebagai tanda transaksi yang sah.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: greytext, fontSize: 13),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: BottomAppBar(
        elevation: 10,
        color: Colors.white,
        child: Obx(() {
          final enabled = !controller.isLoading.value && !_isExporting;

          return Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: enabled ? _download : null,
                  icon: const Icon(Icons.download_rounded, size: 20),
                  label: const Text(
                    'Download',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: darkpurple,
                    side: BorderSide(color: darkpurple),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    minimumSize: const Size(double.infinity, 50),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: enabled ? _share : null,
                  icon: const Icon(Icons.share, color: Colors.white, size: 20),
                  label: const Text(
                    'Bagikan',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: darkpurple,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    minimumSize: const Size(double.infinity, 50),
                  ),
                ),
              ),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        Container(
          width: 64,
          height: 64,
          decoration: const BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
          ),
          child: Icon(Icons.check_rounded, color: darkpurple, size: 40),
        ),
        const SizedBox(height: 12),
        const Text(
          'Transfer Berhasil',
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          _nominal,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 30,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildDetailCard() {
    final penerima = controller.penerima.value;
    final namaPenerima = controller.isLoading.value
        ? 'Memuat...'
        : (penerima?.nama ?? '-');

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            blurRadius: 3,
            offset: const Offset(0, 5),
            color: Colors.grey.withValues(alpha: 0.2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Detail Transaksi',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          _row('ID Transaksi', _idTransaksi),
          _row('Tanggal', _tanggal),
          if (_waktu != null) _row('Waktu', _waktu!),
          _row('Jenis', _jenis),
          _row('Status', 'Berhasil', valueColor: darkpurple),
          const Divider(height: 24),
          _party('Pengirim', transfer.customer.nama, transfer.pengirim),
          const SizedBox(height: 12),
          _party('Penerima', namaPenerima, transfer.penerima),
          const Divider(height: 24),
          _row('Nominal', _nominal, bold: true),
        ],
      ),
    );
  }

  Widget _row(String label, String value,
      {Color? valueColor, bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(color: greytext, fontSize: 14)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                color: valueColor ?? Colors.black,
                fontSize: bold ? 16 : 14,
                fontWeight: bold ? FontWeight.bold : FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _party(String label, String nama, String id) {
    return Row(
      children: [
        CircleAvatar(
          radius: 20,
          backgroundColor: darkpurple.withValues(alpha: 0.1),
          child: Icon(Icons.person, color: darkpurple),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: TextStyle(color: greytext, fontSize: 12)),
              const SizedBox(height: 2),
              Text(
                nama,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text('ID: $id', style: TextStyle(color: greytext, fontSize: 13)),
            ],
          ),
        ),
      ],
    );
  }

  /// Renders the receipt area to PNG bytes.
  Future<Uint8List> _captureReceipt() async {
    final boundary = _receiptKey.currentContext!.findRenderObject()
        as RenderRepaintBoundary;
    final pixelRatio = MediaQuery.of(context).devicePixelRatio;
    final ui.Image image = await boundary.toImage(pixelRatio: pixelRatio);
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    return byteData!.buffer.asUint8List();
  }

  Future<void> _runExport(Future<void> Function(Uint8List bytes) action) async {
    setState(() => _isExporting = true);
    try {
      final bytes = await _captureReceipt();
      await action(bytes);
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  Future<void> _share() async {
    final box = context.findRenderObject() as RenderBox?;

    await _runExport((bytes) async {
      try {
        final dir = await getTemporaryDirectory();
        final file = File('${dir.path}/$_fileName.png');
        await file.writeAsBytes(bytes, flush: true);

        await Share.shareXFiles(
          [XFile(file.path, mimeType: 'image/png')],
          subject: 'Bukti Transaksi #$_idTransaksi',
          sharePositionOrigin:
              box == null ? null : box.localToGlobal(Offset.zero) & box.size,
        );
      } catch (error) {
        _showMessage('Gagal', 'Bukti transaksi gagal dibagikan', isError: true);
      }
    });
  }

  Future<void> _download() async {
    await _runExport((bytes) async {
      try {
        if (!await Gal.hasAccess(toAlbum: true)) {
          final granted = await Gal.requestAccess(toAlbum: true);
          if (!granted) {
            _showMessage(
              'Izin ditolak',
              'Izinkan akses galeri untuk menyimpan bukti transaksi',
              isError: true,
            );
            return;
          }
        }

        await Gal.putImageBytes(bytes, name: _fileName, album: 'Beres');
        _showMessage('Berhasil', 'Bukti transaksi tersimpan di galeri');
      } on GalException catch (e) {
        _showMessage('Gagal', e.type.message, isError: true);
      } catch (_) {
        _showMessage('Gagal', 'Bukti transaksi gagal disimpan', isError: true);
      }
    });
  }

  /// Uses Flutter's ScaffoldMessenger instead of Get.snackbar: GetX 4.6.6
  /// snackbars break Get.back() and can fail with "No Overlay widget found".
  void _showMessage(String title, String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: isError ? Colors.red : darkpurple,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          content: Text(
            '$title: $message',
            style: const TextStyle(color: Colors.white),
          ),
        ),
      );
  }
}
