import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:ovo_ui/Constant/ApiUrl.dart';
import 'package:ovo_ui/Screen/Home/Component/FailedPage.dart';
import 'package:ovo_ui/Screen/Home/Component/response.dart';
import 'package:ovo_ui/features/logs/models/customer.dart';
import 'package:ovo_ui/features/logs/models/transfer.dart';
import 'package:ovo_ui/features/logs/presentations/transfer_receipt_screen.dart';

class TransferController extends GetxController {
  var isLoading = false.obs;
  var isLoadingPost = false.obs;
  var customer = Rx<Customer?>(null);
  var users = RxList<Customer>([]);

  Future<void> fetchMultipleUsers(List<String> usersId) async {
    isLoading.value = true;

    users.clear();

    try {
      List<Future<http.Response>> fetchFutures = usersId.map((id) {
        return http.get(Uri.parse('${baseUrlApi}/customerget/$id'));
      }).toList();

      List<http.Response> responses = await Future.wait(fetchFutures);

      for (var response in responses) {
        if (response.statusCode == 200) {
          final Map<String, dynamic> data = json.decode(response.body);
          Map<String, dynamic> customerData = data['data'];

          users.add(Customer.fromJson(customerData));
        } else {
          throw Exception('Failed to fetch user data');
        }
      }

      print(users);
    } catch (error) {
      error.printError();
      Fluttertoast.showToast(
        msg: 'Error: $error',
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
        backgroundColor: Colors.red,
        textColor: Colors.white,
      );
      throw error;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchUser(String id) async {
    isLoading.value = true;

    final response =
        await http.get(Uri.parse('${baseUrlApi}/customerget/${id}'));

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = json.decode(response.body);
      Map<String, dynamic> customerData = data['data'];

      print(customerData);

      customer.value = Customer.fromJson(customerData);

      isLoading.value = false;
    } else {
      throw Exception('Gagal mendapatkan data user');
    }

    try {
      final response =
          await http.get(Uri.parse('${baseUrlApi}/customerget/${id}'));

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        Map<String, dynamic> customerData = data['data'];

        print(customerData);

        customer.value = Customer.fromJson(customerData);

        isLoading.value = false;
      } else {
        throw Exception('Gagal mendapatkan data user');
      }
    } catch (error) {
      error.printError();
      Fluttertoast.showToast(
        msg: 'Error: $error',
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
        backgroundColor: Colors.red,
        textColor: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  /// Looks up a customer without side effects. Returns null when the ID does
  /// not exist (backend answers non-200 for unknown IDs) or on network error.
  Future<Customer?> findCustomer(String id) async {
    isLoadingPost.value = true;
    try {
      final response = await http.get(Uri.parse('$baseUrlApi/customerget/$id'));
      if (response.statusCode != 200) return null;

      final Map<String, dynamic> data = json.decode(response.body);
      if (data['data'] == null) return null;
      return Customer.fromJson(data['data']);
    } catch (error) {
      error.printError();
      return null;
    } finally {
      isLoadingPost.value = false;
    }
  }

  Future<void> postTransfer(
      String pengirimId, String penerimaId, int nominal) async {
    isLoadingPost.value = true;

    try {
      final response = await http.post(
        Uri.parse("${baseUrlApi}/transferadd/${pengirimId}"),
        body: {'penerima': penerimaId, 'nominal': nominal.toString()},
      );

      if (response.statusCode == 200) {
        final Transfer? transfer = _parseTransfer(response.body);

        // Clear all previous screens; success page opens the receipt itself.
        Get.offAll(() => SuccessPage(
              receiptPage: transfer == null
                  ? null
                  : () => TransferReceiptScreen(
                        transfer: transfer,
                        direction: TransferDirection.kirim,
                      ),
            ));
      } else {
        // Pushed on top of the form so "Coba Lagi" just goes back to it.
        Get.to(() => FailedPage(message: _errorMessage(response.body)));
      }
    } catch (error) {
      error.printError();
      Get.to(() => FailedPage(
            message: 'Tidak dapat terhubung ke server. '
                'Periksa koneksi internet kamu lalu coba lagi.',
          ));
    } finally {
      isLoadingPost(false);
    }
  }

  /// Backend sends `{"message": "..."}` on handled errors, HTML on crashes.
  String _errorMessage(String body) {
    try {
      final Map<String, dynamic> data = json.decode(body);
      final message = data['message']?.toString();
      if (message != null && message.isNotEmpty) return message;
    } catch (_) {}
    return 'Terjadi kesalahan pada server. Silakan coba lagi nanti.';
  }

  /// `/transferadd` returns the saved row as `data transfer` and the sender as
  /// `data pengirim`. Returns null if the shape is unexpected, so the success
  /// page still shows (just without the receipt).
  Transfer? _parseTransfer(String body) {
    try {
      final Map<String, dynamic> data = json.decode(body);
      final Map<String, dynamic> transferJson =
          Map<String, dynamic>.from(data['data transfer']);
      transferJson['customer'] = data['data pengirim'];
      return Transfer.fromJson(transferJson);
    } catch (error) {
      error.printError();
      return null;
    }
  }
}
