import 'package:ovo_ui/core/presentations/widgets/app_snackbar.dart';
import 'package:dropdown_search/dropdown_search.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ovo_ui/Constant/Color.dart';
import 'package:ovo_ui/features/verification/controllers/pin_verification_controller.dart';
import 'package:ovo_ui/features/verification/widgets/text_field_with_icon.dart';
import 'package:ovo_ui/features/verification/widgets/verification_button.dart';

class VerificationUserIdScreen extends StatelessWidget {
  VerificationUserIdScreen({Key? key, this.needPin = false}) : super(key: key);

  final PinCheckController pinCheckController = Get.put(PinCheckController());
  final TextEditingController userIdController = TextEditingController();
  final TextEditingController pinController = TextEditingController();

  final bool needPin;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF0e8e83),
              Color(0xFF0e8e83),
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Obx(() {
              final isLoading = pinCheckController.isLoading.value;

              return Column(
                children: [
                  const SizedBox(
                    height: 42.0,
                  ),
                  Text(
                    'User ID',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 30,
                        fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(
                    height: 20.0,
                  ),
                  TextFieldWithIcon(
                    controller: userIdController,
                    icon: Icons.person,
                    hintText: 'User ID',
                  ),
                  const SizedBox(
                    height: 20.0,
                  ),
                  needPin
                      ? TextFieldWithIcon(
                          controller: pinController,
                          icon: Icons.lock,
                          hintText: 'PIN',
                          obscureText: true,
                        )
                      : SizedBox.shrink(),
                  const SizedBox(
                    height: 20.0,
                  ),
                  isLoading
                      ? CircularProgressIndicator()
                      : VerificationButton(
                          label: "Verifikasi",
                          onPressed: () {
                            if (userIdController.text.isEmpty) {
                              showAppSnackbar('User ID tidak boleh kosong');
                              return;
                            }

                            if (!needPin) {
                              Get.key.currentState?.pop(userIdController.text);
                              return;
                            }

                            if (pinController.text.isEmpty) {
                              showAppSnackbar('Pin tidak boleh kosong');
                              return;
                            }

                            pinCheckController.checkPin(
                              userId: userIdController.text,
                              pin: pinController.text,
                            );
                          },
                        )
                ],
              );
            }),
          ),
        ),
      ),
    );
  }
}
