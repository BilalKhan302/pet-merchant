import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:petmerchant/viewModels/authProvider/auth_merchant_Provider.dart';
import '../../constants/colors.dart';
import '../../widgets/authWidgets/auth_textField.dart';
import '../../widgets/authWidgets/auth_button.dart';
import '../../viewModels/languageProvider/language_provider.dart';
import './registerUserScreen.dart';
import '../homeScreens/mainScreen.dart';
import './forgotPasswordScreen.dart';

class LoginUserScreen extends ConsumerStatefulWidget {
  const LoginUserScreen({super.key});

  @override
  ConsumerState<LoginUserScreen> createState() => _LoginUserScreenState();
}

class _LoginUserScreenState extends ConsumerState<LoginUserScreen> {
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
    final loginState = ref.watch(merchantLoginProvider);
    final loginNotifier = ref.read(merchantLoginProvider.notifier);

    // Listen for error/success messages
    ref.listen(merchantLoginProvider, (previous, next) {
      if (next.error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(next.error!), backgroundColor: Colors.red),
        );
        loginNotifier.clearMessages();
      }
      if (next.successMsg != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.successMsg!),
            backgroundColor: Colors.green,
          ),
        );
        loginNotifier.clearMessages();
        // Navigate or handle success (e.g., if user logged in successfully)
        if (next.user != null) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const MainScreen()),
          );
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
                  SizedBox(height: 40.h),
                  // Header section
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.store, color: Colors.white, size: 40.sp),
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
                  SizedBox(height: 8.h),
                  Text(
                    ref.tr('auth_app_subtitle'),
                    style: TextStyle(color: Colors.white70, fontSize: 14.sp),
                  ),
                  SizedBox(height: 40.h),
                  // Login Card
                  Container(
                    padding: EdgeInsets.all(24.w),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20.r),
                    ),
                    child: Column(
                      children: [
                        Text(
                          ref.tr('auth_merchant_login'),
                          style: TextStyle(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        SizedBox(height: 24.h),

                        if (loginState.mode == LoginMode.password) ...[
                          _buildPasswordLogin(
                            context,
                            ref,
                            loginState,
                            loginNotifier,
                          ),
                        ] else ...[
                          _buildSmsLogin(
                            context,
                            ref,
                            loginState,
                            loginNotifier,
                          ),
                        ],

                        SizedBox(height: 20.h),
                        Row(
                          children: [
                            const Expanded(child: Divider()),
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 10.w),
                              child: Text(
                                ref.tr('auth_divider_or'),
                                style: TextStyle(
                                  color: Colors.grey,
                                  fontSize: 12.sp,
                                ),
                              ),
                            ),
                            const Expanded(child: Divider()),
                          ],
                        ),
                        SizedBox(height: 20.h),
                        AuthButton(
                          text: loginState.mode == LoginMode.password
                              ? ref.tr('auth_sms_login_btn')
                              : ref.tr('auth_password_login_btn'),
                          isOutline: true,
                          onPressed: () => loginNotifier.toggleMode(),
                        ),
                        SizedBox(height: 16.h),
                        TextButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    const RegisterUserScreen(),
                              ),
                            );
                          },
                          child: Text(
                            ref.tr('auth_no_account_register'),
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

  Widget _buildPasswordLogin(
    BuildContext context,
    WidgetRef ref,
    MerchantLoginState state,
    MerchantLoginNotifier notifier,
  ) {
    return Column(
      children: [
        AuthTextField(
          label: ref.tr('auth_phone_number'),
          hintText: ref.tr('auth_phone_hint'),
          keyboardType: TextInputType.phone,
          controller: _phoneController,
        ),
        SizedBox(height: 16.h),
        AuthTextField(
          label: ref.tr('auth_password'),
          hintText: ref.tr('auth_password_hint'),
          isPassword: true,
          isObscured: state.isObscured,
          controller: _passwordController,
          onToggleObscure: () => notifier.toggleObscure(),
        ),
        SizedBox(height: 12.h),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                SizedBox(
                  width: 24.w,
                  height: 24.h,
                  child: Checkbox(
                    value: false,
                    onChanged: (val) {},
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4.r),
                    ),
                  ),
                ),
                SizedBox(width: 4.w),
                Text(
                  ref.tr('auth_remember_me'),
                  style: TextStyle(fontSize: 12.sp, color: Colors.black87),
                ),
              ],
            ),
            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const ForgotPasswordScreen(),
                  ),
                );
              },
              child: Text(
                ref.tr('auth_forgot_password'),
                style: TextStyle(fontSize: 12.sp, color: Colors.blue),
              ),
            ),
          ],
        ),
        SizedBox(height: 24.h),
        AuthButton(
          text: ref.tr('auth_login_btn'),
          isLoading: state.isLoading,
          onPressed: () {
            notifier.login(_phoneController.text, _passwordController.text);
          },
        ),
      ],
    );
  }

  Widget _buildSmsLogin(
    BuildContext context,
    WidgetRef ref,
    MerchantLoginState state,
    MerchantLoginNotifier notifier,
  ) {
    return Column(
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
            onPressed: state.isTimerRunning || _phoneController.text.isEmpty
                ? null
                : () => notifier.sendCode(_phoneController.text),
            child: Text(
              state.isTimerRunning
                  ? '${state.countdown}s'
                  : ref.tr('auth_get_code'),
              style: TextStyle(
                color: state.isTimerRunning || _phoneController.text.isEmpty
                    ? Colors.grey
                    : AppColors.merchantThemeColor,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        SizedBox(height: 32.h),
        AuthButton(
          text: ref.tr('auth_login_btn'),
          isLoading: state.isLoading,
          onPressed: () {
            notifier.loginWithCode(_phoneController.text, _codeController.text);
          },
        ),
      ],
    );
  }
}
