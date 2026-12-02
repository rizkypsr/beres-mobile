import 'package:ovo_ui/core/presentations/widgets/app_snackbar.dart';
import 'dart:convert';

import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:ovo_ui/Constant/ApiUrl.dart';

class PinCheckController extends GetxController {
  final isLoading = false.obs;

  Future<void> checkPin({
    required String userId,
    required String pin,
  }) async {
    try {
      isLoading.value = true;

      final response = await http.post(
        Uri.parse('$baseUrlApi/elearnings/check-pin'),
        body: {
          'user_id': userId,
          'pin': pin,
        },
      );

      final Map<String, dynamic> responseData = json.decode(response.body);

      print(responseData);

      if (responseData.containsKey('valid')) {
        bool isValid = responseData['valid'];
        String message = responseData['message'] ?? '';

        if (isValid) {
          String userType = responseData['user_type'] ?? '';

          Get.key.currentState?.pop({
            'userId': userId,
            'userType': userType,
          });
        } else {
          showAppSnackbar(message);
        }
      } else {
        showAppSnackbar('Terjadi kesalahan');
      }

      isLoading.value = false;
    } catch (error) {
      print('Error: $error');

      isLoading.value = false;
    }
  }
}
