import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:gap/gap.dart';
import 'package:pinput/pinput.dart';
import 'package:cj_jewellers/app/commons/all.dart';
import 'package:cj_jewellers/app/commons/cj_logo_mark.dart';
import 'package:cj_jewellers/app/commons/get_storage_data.dart';
import 'package:cj_jewellers/app/data/common_widget/common_button.dart';
import 'package:cj_jewellers/app/data/common_widget/common_textfeild.dart';
import 'package:cj_jewellers/app/routes/app_pages.dart';

import '../controllers/login_controller.dart';

/// CJ Jewellers login — dusty-rose / burgundy palette, light card UI.
/// Design naya hai, lekin saare kaam (Employee login, Customer OTP, Try Demo,
/// SignUp) pehle jese hi controller se chalte hain.
class LoginView extends GetView<LoginController> {
  LoginView({super.key});

  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return GetBuilder<LoginController>(
      builder: (controller) {
        final media = MediaQuery.of(context);
        final keyboardOpen = media.viewInsets.bottom > 0;

        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle.dark,
          child: Scaffold(
            backgroundColor: AppColor.background,
            body: Stack(
              fit: StackFit.expand,
              children: [
                // Soft dusty-rose atmosphere
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        AppColor.background,
                        AppColor.surface,
                        AppColor.dustyRose.withOpacity(0.55),
                        AppColor.background,
                      ],
                      stops: const [0, 0.35, 0.72, 1],
                    ),
                  ),
                ),
                Positioned(
                  top: -80,
                  right: -60,
                  child: _GlowBlob(
                    size: 220,
                    color: AppColor.secondary.withOpacity(0.18),
                  ),
                ),
                Positioned(
                  bottom: -40,
                  left: -50,
                  child: _GlowBlob(
                    size: 180,
                    color: AppColor.primary.withOpacity(0.12),
                  ),
                ),
                SafeArea(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(
                      24,
                      keyboardOpen ? 10 : 26,
                      24,
                      24 + media.viewInsets.bottom,
                    ),
                    child: Column(
                      children: [
                        // ---------- Brand ----------
                        CjLogoMark(size: keyboardOpen ? 72 : 112),
                        const Gap(10),
                        Text(
                          'JEWELLERS',
                          style: TextStyle(
                            fontFamily: FontFamily.medium,
                            fontSize: 13,
                            letterSpacing: 5.5,
                            color: AppColor.secondary,
                          ),
                        ),
                        const Gap(10),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _accentLine(),
                            const Gap(10),
                            Text(
                              'JEWELLERY BUSINESS MANAGEMENT',
                              style: TextStyle(
                                fontFamily: FontFamily.medium,
                                fontSize: 9,
                                letterSpacing: 1.8,
                                color: AppColor.heading.withOpacity(0.55),
                              ),
                            ),
                            const Gap(10),
                            _accentLine(),
                          ],
                        ),
                        Gap(keyboardOpen ? 18 : 28),

                        // ---------- Login card ----------
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.fromLTRB(22, 26, 22, 24),
                          decoration: BoxDecoration(
                            color: AppColor.surface,
                            borderRadius: BorderRadius.circular(26),
                            border: Border.all(color: AppColor.border),
                            boxShadow: [
                              BoxShadow(
                                color: AppColor.primary.withOpacity(0.10),
                                blurRadius: 28,
                                offset: const Offset(0, 14),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                AppString.welcomeBack,
                                style: TextStyle(
                                  fontFamily: FontFamily.bold,
                                  fontSize: 24,
                                  color: AppColor.heading,
                                ),
                              ),
                              const Gap(4),
                              Text(
                                AppString.pleaseLoginToContinue,
                                style: TextStyle(
                                  fontFamily: FontFamily.regular,
                                  fontSize: 13.5,
                                  color: AppColor.heading.withOpacity(0.55),
                                ),
                              ),
                              const Gap(20),

                              _RoleToggle(controller: controller),
                              const Gap(22),

                              if (controller.isEmployee == true) ...[
                                _LightField(
                                  label: AppString.userName,
                                  hint: AppString.enterUserName,
                                  icon: Icons.person_outline_rounded,
                                  controller: controller.userNameController,
                                  textInputAction: TextInputAction.next,
                                ),
                                const Gap(16),
                                _LightField(
                                  label: AppString.password,
                                  hint: AppString.enterPassword,
                                  icon: Icons.lock_outline_rounded,
                                  controller: controller.passwordController,
                                  obscureText: true,
                                  textInputAction: TextInputAction.done,
                                ),
                              ],

                              if (controller.isEmployee == false) ...[
                                _LightField(
                                  label: AppString.mobileNumber,
                                  hint: AppString.entermobileNumber,
                                  icon: Icons.phone_android_rounded,
                                  controller:
                                      controller.mobileNumberController,
                                  keyboardType: TextInputType.phone,
                                  textInputAction: TextInputAction.done,
                                ),
                              ],

                              const Gap(24),
                              _PrimaryButton(
                                label: AppString.login,
                                onTap: () {
                                  Utils().hideKeyboard();
                                  controller.validation(context);
                                },
                              ),

                              // OTP section
                              if (controller.isLogin.value) ...[
                                const Gap(22),
                                Container(
                                  height: 1,
                                  color: AppColor.border,
                                ),
                                const Gap(18),
                                Text(
                                  controller.otpMsg,
                                  style: TextStyle(
                                    fontFamily: FontFamily.medium,
                                    fontSize: 14,
                                    color: AppColor.heading.withOpacity(0.75),
                                  ),
                                ),
                                const Gap(14),
                                _LightField(
                                  label: 'OTP',
                                  hint: 'Enter OTP',
                                  icon: Icons.mark_email_read_outlined,
                                  controller: controller.otpController,
                                  keyboardType: TextInputType.number,
                                  textInputAction: TextInputAction.done,
                                  onChanged: (value) {
                                    controller.otp = value;
                                  },
                                ),
                                const Gap(10),
                                Row(
                                  children: [
                                    Icon(
                                      controller.isListeningForOtp.value
                                          ? Icons.check_circle
                                          : Icons.error,
                                      color: controller.isListeningForOtp.value
                                          ? Colors.green
                                          : AppColor.iconDisabled,
                                      size: 16,
                                    ),
                                    const Gap(5),
                                    Text(
                                      controller.isListeningForOtp.value
                                          ? 'Listening for OTP messages...'
                                          : 'OTP auto-fill not available',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color:
                                            controller.isListeningForOtp.value
                                                ? Colors.green
                                                : AppColor.heading
                                                    .withOpacity(0.45),
                                      ),
                                    ),
                                  ],
                                ),
                                const Gap(6),
                                Text(
                                  'OTP will be auto-filled when received via SMS',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: AppColor.heading.withOpacity(0.40),
                                    fontStyle: FontStyle.italic,
                                  ),
                                ),
                                const Gap(20),
                                _PrimaryButton(
                                  label: 'Verify OTP',
                                  onTap: () {
                                    if (controller.otpController.text
                                        .trim()
                                        .isNotEmpty) {
                                      controller.verifyOtp(controller
                                          .otpController.text
                                          .trim());
                                    } else {
                                      Utils().showToast(
                                        message: 'Please enter OTP',
                                        context: context,
                                      );
                                    }
                                  },
                                ),
                              ],

                              if (controller.isEmployee == false) ...[
                                const Gap(10),
                                Center(
                                  child: TextButton(
                                    onPressed: () {
                                      Get.toNamed(
                                        Routes.SIGNUP,
                                        arguments: controller.token,
                                      );
                                    },
                                    child: RichText(
                                      text: TextSpan(
                                        text: "Don't have an account? ",
                                        style: TextStyle(
                                          fontFamily: FontFamily.regular,
                                          fontSize: 13.5,
                                          color: AppColor.heading
                                              .withOpacity(0.55),
                                        ),
                                        children: [
                                          TextSpan(
                                            text: 'Create one now.',
                                            style: TextStyle(
                                              fontFamily: FontFamily.semiBold,
                                              color: AppColor.primary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),

                        // Try Demo
                        if (Platform.isIOS || !kReleaseMode) ...[
                          const Gap(18),
                          GestureDetector(
                            onTap: () {
                              showModalBottomSheet(
                                context: context,
                                constraints: BoxConstraints(
                                  maxHeight: MediaQuery.of(context).size.height,
                                  minHeight: 380,
                                ),
                                useSafeArea: false,
                                isScrollControlled: true,
                                backgroundColor: AppColor.surface,
                                shape: const RoundedRectangleBorder(
                                  borderRadius: BorderRadius.vertical(
                                    top: Radius.circular(20),
                                  ),
                                ),
                                builder: (_) => tryDemoView(context),
                              );
                            },
                            child: Text(
                              'Try Demo',
                              style: TextStyle(
                                decoration: TextDecoration.underline,
                                decorationColor: AppColor.secondary,
                                color: AppColor.secondary,
                                fontFamily: FontFamily.semiBold,
                                fontSize: 14.5,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _accentLine() {
    return Container(
      width: 22,
      height: 1,
      color: AppColor.secondary.withOpacity(0.55),
    );
  }

  Widget tryDemoView(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
      decoration: BoxDecoration(
        color: AppColor.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(
              child: Container(
                width: 55,
                height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: AppColor.secondary,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(height: 35),
            Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Phone Number*',
                    style: TextStyle(
                      fontSize: 14,
                      fontFamily: FontFamily.bold,
                      color: AppColor.heading,
                    ),
                  ),
                  const Gap(8),
                  CommonTextField(
                    prefixIconConstraints: const BoxConstraints(
                      minWidth: 0,
                      minHeight: 0,
                    ),
                    isTitle: false,
                    controller: controller.phoneNumberController,
                    borderRadius: 8,
                    textInputType: TextInputType.number,
                    maxLength: 10,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Mobile number is required';
                      } else if (value.length != 10) {
                        return 'Mobile number must be 10 digits';
                      } else if (!RegExp(r'^[0-9]+$').hasMatch(value)) {
                        return 'Mobile number can contain only digits';
                      }
                      return null;
                    },
                    prefix: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Text(
                        '+91',
                        style: TextStyle(
                          color: AppColor.secondary,
                          fontFamily: FontFamily.bold,
                        ),
                      ),
                    ),
                    hintText: 'Enter mobile number',
                  ),
                ],
              ),
            ),
            SizedBox(height: Get.height * 0.14),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: Obx(
                () => Stack(
                  children: [
                    CommonButton(
                      textColor: AppColor.iconOnPrimary,
                      btnColor: AppColor.primary,
                      btnName: 'Submit',
                      onTap: controller.isLogin.value
                          ? null
                          : () async {
                              Utils().hideKeyboard();

                              if (!_formKey.currentState!.validate()) return;

                              final mobile =
                                  controller.phoneNumberController.text.trim();

                              if (mobile.length != 10) {
                                Utils().showToast(
                                  message:
                                      'Please enter valid mobile number',
                                  context: context,
                                );
                                return;
                              }

                              controller.isLogin.value = true;

                              final isSuccess =
                                  await controller.tryDemoCustomerAPI(
                                context: Get.context!,
                                mobileNumber: mobile,
                              );

                              controller.isLogin.value = false;

                              if (isSuccess == true) {
                                showOtpBottomSheet(Get.context!);
                              }
                            },
                    ),
                    if (controller.isLogin.value)
                      Positioned.fill(
                        child: Container(
                          decoration: BoxDecoration(
                            color: AppColor.surface.withOpacity(0.6),
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void showOtpBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      useRootNavigator: true,
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height,
        minHeight: 350,
      ),
      isScrollControlled: true,
      useSafeArea: false,
      backgroundColor: AppColor.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => otpBottomSheetView(context),
    );
  }

  Widget otpBottomSheetView(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
      decoration: BoxDecoration(
        color: AppColor.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(
              child: Container(
                width: 55,
                height: 4,
                margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(
                  color: AppColor.secondary,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            Text(
              'Enter OTP',
              style: TextStyle(
                fontSize: 16,
                fontFamily: FontFamily.bold,
                color: AppColor.heading,
              ),
            ),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: Center(
                child: _buildOtpBox(
                  context: context,
                  controller: controller.OtpController,
                ),
              ),
            ),
            SizedBox(height: Get.height * 0.12),
            CommonButton(
              textColor: AppColor.iconOnPrimary,
              btnColor: AppColor.primary,
              btnName: 'Verify OTP',
              onTap: () async {
                final enteredOtp = controller.OtpController.text.trim();

                if (enteredOtp.isEmpty) {
                  Utils().showToast(
                    message: 'OTP required',
                    context: Get.context!,
                  );
                  return;
                }

                if (enteredOtp.length != 5) {
                  Utils().showToast(
                    message: 'Enter 5 digit OTP',
                    context: Get.context!,
                  );
                  return;
                }

                if (!RegExp(r'^[0-9]{5}$').hasMatch(enteredOtp)) {
                  Utils().showToast(
                    message: 'OTP must contain only digits',
                    context: Get.context!,
                  );
                  return;
                }

                if (enteredOtp != controller.serverOtp.value) {
                  Utils().showToast(
                    message: 'Invalid OTP. Please try again.',
                    context: Get.context!,
                  );
                  return;
                }

                Utils().showToast(
                  message: 'OTP verified successfully',
                  context: Get.context!,
                );

                Navigator.pop(context);
                controller.setRole('Customer');
                await GetStorageData.saveString(
                    GetStorageData.isOtpVerified, 'true');

                Get.offAllNamed(Routes.CUSTOMER_Main_VIEW);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOtpBox({
    required BuildContext context,
    required TextEditingController controller,
  }) {
    final defaultPinTheme = PinTheme(
      width: 50,
      height: 55,
      textStyle: TextStyle(
        fontSize: 20,
        fontFamily: FontFamily.bold,
        color: AppColor.heading,
      ),
      decoration: BoxDecoration(
        color: AppColor.card,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColor.border),
      ),
    );

    return Pinput(
      controller: controller,
      length: 5,
      keyboardType: TextInputType.number,
      defaultPinTheme: defaultPinTheme,
      focusedPinTheme: defaultPinTheme.copyWith(
        decoration: defaultPinTheme.decoration!.copyWith(
          border: Border.all(color: AppColor.primary, width: 2),
        ),
      ),
      errorPinTheme: defaultPinTheme.copyWith(
        decoration: defaultPinTheme.decoration!
            .copyWith(border: Border.all(color: Colors.red)),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'OTP required';
        } else if (value.length != 5) {
          return 'Enter 5 digits';
        }
        return null;
      },
    );
  }
}

class _GlowBlob extends StatelessWidget {
  const _GlowBlob({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [color, color.withOpacity(0)],
        ),
      ),
    );
  }
}

/// Employee / Customer segmented toggle — light surface pe primary selected.
class _RoleToggle extends StatelessWidget {
  const _RoleToggle({required this.controller});

  final LoginController controller;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColor.card,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColor.border),
      ),
      child: Row(
        children: [
          _tab(
            label: 'Admin',
            selected: controller.isEmployee == true,
            onTap: () {
              if (controller.isEmployee) return;
              GetStorageData.saveBoolean(GetStorageData.isEmployee, true);
              controller.setEmployee();
            },
          ),
          _tab(
            label: 'JobWorker',
            selected: controller.isEmployee == false,
            onTap: () {
              if (!controller.isEmployee) return;
              GetStorageData.saveBoolean(GetStorageData.isCustomer, true);
              controller.setCustomer();
            },
          ),
        ],
      ),
    );
  }

  Widget _tab({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            color: selected ? AppColor.primary : Colors.transparent,
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontFamily: FontFamily.semiBold,
              fontSize: 14,
              color: selected
                  ? AppColor.iconOnPrimary
                  : AppColor.heading.withOpacity(0.55),
            ),
          ),
        ),
      ),
    );
  }
}

/// Light card ke andar wala input — primary focus border, dark text.

class _LightField extends StatefulWidget {
  const _LightField({
    required this.label,
    required this.hint,
    required this.icon,
    required this.controller,
    this.obscureText = false,
    this.keyboardType,
    this.textInputAction,
    this.onChanged,
  });

  final String label;
  final String hint;
  final IconData icon;
  final TextEditingController controller;
  final bool obscureText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final void Function(String)? onChanged;

  @override
  State<_LightField> createState() => _LightFieldState();
}

class _LightFieldState extends State<_LightField> {
  late bool _isObscured;

  @override
  void initState() {
    super.initState();
    _isObscured = widget.obscureText;
  }

  @override
  Widget build(BuildContext context) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: AppColor.border),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: TextStyle(
            fontFamily: FontFamily.semiBold,
            fontSize: 13,
            color: AppColor.heading.withOpacity(0.78),
          ),
        ),
        const Gap(7),
        TextFormField(
          controller: widget.controller,
          obscureText: _isObscured,
          keyboardType: widget.keyboardType,
          textInputAction: widget.textInputAction,
          onChanged: widget.onChanged,
          cursorColor: AppColor.primary,
          style: TextStyle(
            fontFamily: FontFamily.medium,
            fontSize: 15,
            color: AppColor.heading,
          ),
          decoration: InputDecoration(
            filled: true,
            fillColor: AppColor.card,
            hintText: widget.hint,
            hintStyle: TextStyle(
              fontFamily: FontFamily.regular,
              fontSize: 14,
              color: AppColor.heading.withOpacity(0.35),
            ),
            prefixIcon: Icon(
              widget.icon,
              color: AppColor.secondary,
              size: 20,
            ),
            suffixIcon: widget.obscureText
                ? IconButton(
              onPressed: () {
                setState(() {
                  _isObscured = !_isObscured;
                });
              },
              icon: Icon(
                _isObscured
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                color: AppColor.secondary,
                size: 21,
              ),
            )
                : null,
            border: border,
            enabledBorder: border,
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(
                color: AppColor.primary,
                width: 1.4,
              ),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 15,
            ),
          ),
        ),
      ],
    );
  }
}


/// Primary burgundy button — light text for clear contrast.
class _PrimaryButton extends StatelessWidget {
  const _PrimaryButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 52,
        width: double.infinity,
        decoration: BoxDecoration(
          color: AppColor.primary,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: AppColor.primary.withOpacity(0.28),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            fontFamily: FontFamily.bold,
            fontSize: 16,
            letterSpacing: 0.6,
            color: AppColor.iconOnPrimary,
          ),
        ),
      ),
    );
  }
}
