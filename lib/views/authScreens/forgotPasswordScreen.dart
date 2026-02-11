import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:petmerchant/viewModels/authProvider/auth_merchant_Provider.dart';
import '../../constants/colors.dart';
import '../../widgets/authWidgets/auth_textField.dart';
import '../../widgets/authWidgets/auth_button.dart';
import '../../viewModels/languageProvider/language_provider.dart';

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _codeController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _phoneController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _passwordController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(merchantForgotProvider);
    final notifier = ref.read(merchantForgotProvider.notifier);

    // Listen for error/success messages
    ref.listen(merchantForgotProvider, (previous, next) {
      if (next.error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(next.error!), backgroundColor: Colors.red),
        );
        notifier.clearMessages();
      }
      if (next.successMsg != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.successMsg!),
            backgroundColor: Colors.green,
          ),
        );
        notifier.clearMessages();
        // Go back to login on success
        if (next.successMsg == "Password Reset Successful") {
          Navigator.pop(context);
        }
      }
    });

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(gradient: AppColors.mainBgGradient),
        child: SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 24.w),
              child: Column(
                children: [
                  SizedBox(height: 20.h),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: IconButton(
                      icon: const Icon(
                        Icons.arrow_back_ios,
                        color: Colors.white,
                      ),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                  SizedBox(height: 10.h),
                  // Header section
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.lock_reset, color: Colors.white, size: 40.sp),
                      SizedBox(width: 12.w),
                      Text(
                        ref.tr('auth_forgot_password_title'),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 24.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 40.h),
                  // Reset Card
                  Container(
                    padding: EdgeInsets.all(24.w),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20.r),
                    ),
                    child: Column(
                      children: [
                        AuthTextField(
                          label: ref.tr('auth_phone_number'),
                          hintText: ref.tr('auth_phone_hint'),
                          keyboardType: TextInputType.phone,
                          controller: _phoneController,
                        ),
                        SizedBox(height: 16.h),
                        AuthTextField(
                          keyboardType: TextInputType.phone,
                          label: ref.tr('auth_verification_code'),
                          hintText: ref.tr('auth_verification_hint'),
                          controller: _codeController,
                          suffixIcon: TextButton(
                            onPressed:
                                state.isTimerRunning ||
                                    _phoneController.text.isEmpty
                                ? null
                                : () =>
                                      notifier.sendCode(_phoneController.text),
                            child: Text(
                              state.isTimerRunning
                                  ? '${state.countdown}s'
                                  : ref.tr('auth_get_code'),
                              style: TextStyle(
                                color:
                                    state.isTimerRunning ||
                                        _phoneController.text.isEmpty
                                    ? Colors.grey
                                    : AppColors.merchantThemeColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: 16.h),
                        AuthTextField(
                          label: ref.tr('auth_new_password_label'),
                          hintText: ref.tr('auth_new_password_hint'),
                          isPassword: true,
                          isObscured: state.isObscured,
                          controller: _passwordController,
                          onToggleObscure: () => notifier.toggleObscure(),
                        ),
                        SizedBox(height: 32.h),
                        AuthButton(
                          text: ref.tr('auth_reset_password_btn'),
                          isLoading: state.isLoading,
                          onPressed: () {
                            notifier.forgotPassword(
                              _phoneController.text,
                              _passwordController.text,
                              _codeController.text,
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 40.h),
                  // Copyright section
                  Text(
                    ref.tr('auth_copyright'),
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white70, fontSize: 12.sp),
                  ),
                  SizedBox(height: 20.h),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
