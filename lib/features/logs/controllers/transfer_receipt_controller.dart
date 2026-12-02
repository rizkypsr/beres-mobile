import 'dart:convert';

import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:ovo_ui/Constant/ApiUrl.dart';
import 'package:ovo_ui/features/logs/models/customer.dart';

/// Loads the recipient (`penerima`) of a transfer for the receipt screen.
/// The log endpoint only embeds the sender, so the recipient is fetched
/// separately from `/customerget/{id}`.
class TransferReceiptController extends GetxController {
  final isLoading = false.obs;
  final penerima = Rx<Customer?>(null);

  Future<void> fetchPenerima(String id) async {
    isLoading.value = true;

    try {
      final response =
          await http.get(Uri.parse('$baseUrlApi/customerget/$id'));

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        penerima.value = Customer.fromJson(data['data']);
      }
    } catch (error) {
      // Receipt still renders with the recipient ID only.
      error.printError();
    } finally {
      isLoading.value = false;
    }
  }
}
