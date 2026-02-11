import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:petmerchant/viewModels/languageProvider/language_provider.dart';
import '../../../viewModels/userProvider/user_management_provider.dart';
import '../../../widgets/userWidgets/user_card.dart';

class UserListTab extends ConsumerWidget {
  const UserListTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(userManagementProvider);
    final notifier = ref.read(userManagementProvider.notifier);

    return Column(
      children: [
        _buildSearchHeader(context, ref, notifier),
        Expanded(
          child: ListView.builder(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
            itemCount: state.filteredUsers.length,
            itemBuilder: (context, index) {
              final user = state.filteredUsers[index];
              return UserCard(
                user: user,
                onDetails: () {},
                onCommunicate: () {
                  // In a real app, this would switch to the comms tab and select the user
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildSearchHeader(
    BuildContext context,
    WidgetRef ref,
    UserManagementNotifier notifier,
  ) {
    return Container(
      color: Colors.white,
      padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 16.h),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              onChanged: (val) => notifier.updateSearch(val),
              decoration: InputDecoration(
                hintText: ref.tr('user_search_hint'),
                hintStyle: TextStyle(fontSize: 14.sp, color: Colors.grey),
                prefixIcon: Icon(Icons.search, color: Colors.grey, size: 20.sp),
                isDense: true,
                contentPadding: EdgeInsets.symmetric(vertical: 8.h),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.r),
                  borderSide: BorderSide(color: Colors.grey[200]!),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.r),
                  borderSide: BorderSide(color: Colors.grey[200]!),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.r),
                  borderSide: const BorderSide(color: Color(0xFF3498DB)),
                ),
              ),
            ),
          ),
          SizedBox(width: 12.w),
          ElevatedButton(
            onPressed: () {},
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF3498DB),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8.r),
              ),
              minimumSize: Size(80.w, 40.h),
            ),
            child: Text(
              ref.tr(
                'user_btn_send',
              ), // Using 'send' as 'search' is usually send in these mockups or just specialized
              style: TextStyle(fontSize: 14.sp),
            ),
          ),
        ],
      ),
    );
  }
}
