import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:petmerchant/viewModels/authProvider/auth_merchant_Provider.dart';
import '../../constants/colors.dart';
import '../../widgets/authWidgets/auth_textField.dart';
import '../../widgets/authWidgets/auth_button.dart';
import '../../viewModels/languageProvider/language_provider.dart';

class RegisterUserScreen extends ConsumerStatefulWidget {
  const RegisterUserScreen({super.key});

  @override
  ConsumerState<RegisterUserScreen> createState() => _RegisterUserScreenState();
}

class _RegisterUserScreenState extends ConsumerState<RegisterUserScreen> {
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

  void _onRegister() {
    ref
        .read(merchantRegisterProvider.notifier)
        .register(
          _phoneController.text,
          _passwordController.text,
          _codeController.text,
        );
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(merchantRegisterProvider);
    final authNotifier = ref.read(merchantRegisterProvider.notifier);

    // Listen for error/success messages
    ref.listen(merchantRegisterProvider, (previous, next) {
      if (next.error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(next.error!), backgroundColor: Colors.red),
        );
        authNotifier.clearMessages();
      }
      if (next.successMsg != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.successMsg!),
            backgroundColor: Colors.green,
          ),
        );
        authNotifier.clearMessages();
        if (next.successMsg == "Registration Successful") {
          Navigator.pop(
            context,
          ); // Go back to login after successful registration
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
                  SizedBox(height: 60.h),
                  // Header section
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.person_add, color: Colors.white, size: 40.sp),
                      SizedBox(width: 12.w),
                      Text(
                        ref.tr('auth_app_name'),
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
                  // Register Card
                  Container(
                    padding: EdgeInsets.all(24.w),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20.r),
                    ),
                    child: Column(
                      children: [
                        Text(
                          ref.tr('auth_merchant_register'),
                          style: TextStyle(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        SizedBox(height: 24.h),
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
                                authState.isTimerRunning ||
                                    _phoneController.text.isEmpty
                                ? null
                                : () => authNotifier.sendCode(
                                    _phoneController.text,
                                  ),
                            child: Text(
                              authState.isTimerRunning
                                  ? '${authState.countdown}s'
                                  : ref.tr('auth_get_code'),
                              style: TextStyle(
                                color:
                                    authState.isTimerRunning ||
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
                          label: ref.tr('auth_password'),
                          hintText: ref.tr('auth_password_hint'),
                          isPassword: true,
                          isObscured: authState.isObscured,
                          controller: _passwordController,
                          onToggleObscure: () => authNotifier.toggleObscure(),
                        ),
                        SizedBox(height: 32.h),
                        AuthButton(
                          text: ref.tr('auth_register_btn'),
                          isLoading: authState.isLoading,
                          onPressed: _onRegister,
                        ),
                        SizedBox(height: 16.h),
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: Text(
                            ref.tr('auth_already_have_account'),
                            style: TextStyle(
                              fontSize: 13.sp,
                              color: AppColors.merchantThemeColor,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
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
