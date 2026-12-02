import 'package:ovo_ui/features/logs/models/customer.dart';

class Transfer {
  final int idTf;
  final String pengirim;
  final String penerima;
  final String tanggal;
  final String nominal;
  final String? createdAt;

  /// Customer data of the sender (`pengirim`), as returned by `/log/{id}/{type}`.
  final Customer customer;

  Transfer({
    required this.idTf,
    required this.pengirim,
    required this.penerima,
    required this.tanggal,
    required this.nominal,
    required this.customer,
    this.createdAt,
  });

  factory Transfer.fromJson(Map<String, dynamic> json) {
    return Transfer(
      idTf: json['id_tf'] is int
          ? json['id_tf']
          : int.parse(json['id_tf'].toString()),
      pengirim: json['pengirim'].toString(),
      penerima: json['penerima'].toString(),
      tanggal: json['tanggal'].toString(),
      nominal: json['nominal'].toString(),
      createdAt: json['created_at']?.toString(),
      customer: Customer.fromJson(json['customer']),
    );
  }
}
