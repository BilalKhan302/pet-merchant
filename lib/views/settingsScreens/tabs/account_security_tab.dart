import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:petmerchant/viewModels/languageProvider/language_provider.dart';
import '../../../viewModels/settingsProvider/settings_provider.dart';

class AccountSecurityTab extends ConsumerWidget {
  const AccountSecurityTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(settingsProvider);

    return SingleChildScrollView(
      padding: EdgeInsets.all(24.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildBindingRow(
            ref,
            ref.tr('set_security_mobile'),
            state.securityStatus.mobile ?? ref.tr('set_security_not_bound'),
            ref.tr('set_btn_revise'),
          ),
          _buildDivider(),
          _buildBindingRow(
            ref,
            ref.tr('set_security_email'),
            state.securityStatus.email ?? ref.tr('set_security_not_bound'),
            ref.tr('set_btn_binding'),
          ),
          SizedBox(height: 32.h),
          Text(
            ref.tr('set_security_change_pwd'),
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF2D3436),
            ),
          ),
          SizedBox(height: 16.h),
          _buildPwdField(ref, 'set_pwd_original', 'set_pwd_original_hint'),
          SizedBox(height: 16.h),
          _buildPwdField(ref, 'set_pwd_new', 'set_pwd_new_hint'),
          SizedBox(height: 16.h),
          _buildPwdField(ref, 'set_pwd_confirm', 'set_pwd_confirm_hint'),
          SizedBox(height: 24.h),
          Align(
            alignment: Alignment.centerRight,
            child: ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF3498DB),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8.r),
                ),
                minimumSize: Size(120.w, 36.h),
              ),
              child: Text(
                ref.tr('set_btn_confirm_changes'),
                style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          SizedBox(height: 48.h),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE17055),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8.r),
                ),
                padding: EdgeInsets.symmetric(vertical: 12.h),
              ),
              child: Text(
                ref.tr('set_btn_cancel_account'),
                style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          SizedBox(height: 8.h),
          Center(
            child: Text(
              ref.tr('set_cancel_account_desc'),
              style: TextStyle(fontSize: 12.sp, color: Colors.grey),
            ),
          ),
          SizedBox(height: 32.h),
        ],
      ),
    );
  }

  Widget _buildDivider() => Divider(height: 1, color: Colors.grey[100]);

  Widget _buildBindingRow(
    WidgetRef ref,
    String title,
    String value,
    String btnLabel,
  ) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 16.h),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF2D3436),
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  value,
                  style: TextStyle(fontSize: 12.sp, color: Colors.grey),
                ),
              ],
            ),
          ),
          OutlinedButton(
            onPressed: () {},
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: Color(0xFF3498DB)),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6.r),
              ),
              minimumSize: Size(80.w, 32.h),
            ),
            child: Text(
              btnLabel,
              style: TextStyle(fontSize: 12.sp, color: const Color(0xFF3498DB)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPwdField(WidgetRef ref, String labelKey, String hintKey) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          ref.tr(labelKey),
          style: TextStyle(fontSize: 14.sp, color: Colors.grey[700]),
        ),
        SizedBox(height: 8.h),
        TextField(
          obscureText: true,
          decoration: InputDecoration(
            hintText: ref.tr(hintKey),
            hintStyle: TextStyle(fontSize: 14.sp, color: Colors.grey[400]),
            isDense: true,
            contentPadding: EdgeInsets.all(12.w),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.r),
              borderSide: BorderSide(color: Colors.grey[200]!),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.r),
              borderSide: BorderSide(color: Colors.grey[200]!),
            ),
          ),
        ),
      ],
    );
  }
}
