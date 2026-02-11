import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../../viewModels/authProvider/merchant_profile_provider.dart';
import '../../viewModels/languageProvider/language_provider.dart';
import '../../constants/colors.dart';
import '../authScreens/loginUserScreen.dart';

class MerchantProfileScreen extends ConsumerStatefulWidget {
  const MerchantProfileScreen({super.key});

  @override
  ConsumerState<MerchantProfileScreen> createState() =>
      _MerchantProfileScreenState();
}

class _MerchantProfileScreenState extends ConsumerState<MerchantProfileScreen> {
  final _nicknameController = TextEditingController();
  final _emailController = TextEditingController();
  bool _isEditing = false;

  @override
  void dispose() {
    _nicknameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      ref
          .read(merchantProfileProvider.notifier)
          .uploadAndUpdateAvatar(File(pickedFile.path));
    }
  }

  void _saveProfile() {
    ref
        .read(merchantProfileProvider.notifier)
        .updateProfile(
          nickname: _nicknameController.text,
          email: _emailController.text,
        );
    setState(() => _isEditing = false);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(merchantProfileProvider);
    final profile = state.profile;

    // Listen for logout or errors
    ref.listen(merchantProfileProvider, (previous, next) {
      if (previous?.profile != null &&
          next.profile == null &&
          !next.isLoading) {
        // Logged out
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const LoginUserScreen()),
          (route) => false,
        );
      }
      if (next.error != null) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(next.error!)));
        ref.read(merchantProfileProvider.notifier).clearMessages();
      }
      if (next.successMsg != null) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(next.successMsg!)));
        ref.read(merchantProfileProvider.notifier).clearMessages();
      }
    });

    if (profile != null && !_isEditing) {
      _nicknameController.text = profile.nickname;
      _emailController.text = profile.email;
    }

    return Scaffold(
      backgroundColor: AppColors.backgroundScaffoldLight,
      appBar: AppBar(
        title: Text(
          ref.tr('profile_title'),
          style: TextStyle(
            color: Colors.white,
            fontSize: 18.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        flexibleSpace: Container(
          decoration: const BoxDecoration(gradient: AppColors.mainBgGradient),
        ),
        actions: [
          if (profile != null)
            IconButton(
              icon: Icon(
                _isEditing ? Icons.check : Icons.edit,
                color: Colors.white,
              ),
              onPressed: () {
                if (_isEditing) {
                  _saveProfile();
                } else {
                  setState(() => _isEditing = true);
                }
              },
            ),
        ],
      ),
      body: state.isLoading && profile == null
          ? const Center(child: CircularProgressIndicator())
          : profile == null
          ? Center(child: Text(state.error ?? ref.tr('profile_load_failed')))
          : SingleChildScrollView(
              padding: EdgeInsets.all(20.w),
              child: Column(
                children: [
                  _buildAvatarSection(profile),
                  SizedBox(height: 32.h),
                  _buildInfoSection(profile),
                  SizedBox(height: 40.h),
                  _buildLogoutButton(),
                ],
              ),
            ),
    );
  }

  Widget _buildAvatarSection(profile) {
    return Column(
      children: [
        Stack(
          children: [
            Container(
              width: 100.w,
              height: 100.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 4.w),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: ClipOval(
                child: profile.avatar.isNotEmpty
                    ? (profile.avatar.startsWith('http')
                          ? Image.network(profile.avatar, fit: BoxFit.cover)
                          : Image.file(File(profile.avatar), fit: BoxFit.cover))
                    : Container(
                        color: Colors.grey[300],
                        child: Icon(
                          Icons.person,
                          size: 50.sp,
                          color: Colors.white,
                        ),
                      ),
              ),
            ),
            Positioned(
              bottom: 0,
              right: 0,
              child: GestureDetector(
                onTap: _pickImage,
                child: Container(
                  padding: EdgeInsets.all(8.w),
                  decoration: const BoxDecoration(
                    color: AppColors.merchantThemeColor,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.camera_alt,
                    color: Colors.white,
                    size: 16.sp,
                  ),
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 12.h),
        Text(
          profile.phone,
          style: TextStyle(fontSize: 14.sp, color: Colors.grey[600]),
        ),
      ],
    );
  }

  Widget _buildInfoSection(profile) {
    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10),
        ],
      ),
      child: Column(
        children: [
          _buildInfoItem(
            ref.tr('profile_nickname'),
            _nicknameController,
            editable: _isEditing,
          ),
          const Divider(),
          _buildInfoItem(
            ref.tr('profile_email'),
            _emailController,
            editable: _isEditing,
          ),
          const Divider(),
          _buildReadOnlyItem(
            ref.tr('profile_status'),
            profile.status == 1
                ? ref.tr('profile_status_normal')
                : ref.tr('profile_status_blocked'),
          ),
          const Divider(),
          _buildReadOnlyItem(
            ref.tr('profile_verification'),
            profile.verificationStatus == 1
                ? ref.tr('profile_verify_done')
                : ref.tr('profile_verify_pending'),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoItem(
    String label,
    TextEditingController controller, {
    bool editable = false,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: Row(
        children: [
          SizedBox(
            width: 100.w,
            child: Text(
              '$label: ',
              style: TextStyle(fontSize: 14.sp, color: Colors.grey[700]),
            ),
          ),
          Expanded(
            child: editable
                ? TextField(
                    controller: controller,
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      isDense: true,
                    ),
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  )
                : Text(
                    controller.text,
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildReadOnlyItem(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 12.h),
      child: Row(
        children: [
          SizedBox(
            width: 100.w,
            child: Text(
              '$label:  ',
              style: TextStyle(fontSize: 14.sp, color: Colors.grey[700]),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLogoutButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: () => _showLogoutDialog(),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.red[50],
          foregroundColor: Colors.red,
          elevation: 0,
          padding: EdgeInsets.symmetric(vertical: 16.h),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.r),
            side: const BorderSide(color: Colors.red),
          ),
        ),
        child: Text(
          ref.tr('profile_logout'),
          style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        title: Text(ref.tr('profile_logout_confirm')),
        content: Text(ref.tr('profile_logout_msg')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(ref.tr('common_cancel')),
          ),
          TextButton(
            onPressed: () {
              ref.read(merchantProfileProvider.notifier).logout();
              Navigator.pop(context);
              // Navigation to login should be handled by a listener or global state
            },
            child: Text(
              ref.tr('common_confirm'),
              style: const TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }
}
