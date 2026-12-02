import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:ovo_ui/Constant/Color.dart';
import 'package:ovo_ui/features/transfer/controllers/transfer_controller.dart';

/// "Transfer dari" card on the Transfer/Pembayaran screen: shows the sender's
/// Beres Saldo account and current balance. Same look as [TopUpKe].
class SaldoSourceCard extends StatelessWidget {
  const SaldoSourceCard({Key? key, required this.controller}) : super(key: key);

  final TransferController controller;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Transfer dari',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 13),
        Container(
          width: double.infinity,
          margin: const EdgeInsets.symmetric(horizontal: 5),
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
          child: Obx(() {
            final customer = controller.customer.value;
            final saldo = customer == null
                ? '-'
                : '${NumberFormat.decimalPattern('id').format(customer.saldoCustomer)} Poin';

            return Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: darkpurple,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Icon(
                    Icons.account_balance_wallet_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Beres Saldo',
                        style: TextStyle(
                            fontSize: 15, fontWeight: FontWeight.w600),
                      ),
                      if (customer != null)
                        Text(
                          '${customer.nama} • ID ${customer.idCustomer}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: greytext, fontSize: 13),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('Saldo',
                        style: TextStyle(color: greytext, fontSize: 12)),
                    Text(
                      saldo,
                      style: TextStyle(
                        color: darkpurple,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            );
          }),
        ),
      ],
    );
  }
}
