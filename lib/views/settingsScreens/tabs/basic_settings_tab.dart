import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:petmerchant/viewModels/languageProvider/language_provider.dart';
import '../../../viewModels/settingsProvider/settings_provider.dart';
import '../../../widgets/settingsWidgets/setting_widgets.dart';

class BasicSettingsTab extends ConsumerWidget {
  const BasicSettingsTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: 24.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SettingSectionHeader(title: ref.tr('set_section_general')),
          SettingRow(
            title: ref.tr('set_language'),
            description: ref.watch(languageProvider) == Language.en
                ? ref.tr('set_lang_en')
                : ref.tr('set_lang_zh'),
            trailing: _buildLanguageDropdown(context, ref),
          ),
          SettingSectionHeader(title: ref.tr('set_section_notif')),
          SettingSwitchTile(
            title: ref.tr('set_notif_order'),
            description: ref.tr('set_notif_order_desc'),
            value: state.notificationSettings.newOrder,
            onChanged: (val) => notifier.toggleNotification('newOrder', val),
          ),
          _buildDivider(),
          SettingSwitchTile(
            title: ref.tr('set_notif_refund'),
            description: ref.tr('set_notif_refund_desc'),
            value: state.notificationSettings.refundReminder,
            onChanged: (val) =>
                notifier.toggleNotification('refundReminder', val),
          ),
          _buildDivider(),
          SettingSwitchTile(
            title: ref.tr('set_notif_eval'),
            description: ref.tr('set_notif_eval_desc'),
            value: state.notificationSettings.evaluationReminder,
            onChanged: (val) =>
                notifier.toggleNotification('evaluationReminder', val),
          ),
          _buildDivider(),
          SettingSwitchTile(
            title: ref.tr('set_notif_event'),
            description: ref.tr('set_notif_event_desc'),
            value: state.notificationSettings.eventNotice,
            onChanged: (val) => notifier.toggleNotification('eventNotice', val),
          ),
          SettingSectionHeader(title: ref.tr('set_section_service')),
          SettingRow(
            title: ref.tr('set_service_confirm_time'),
            description: ref.tr('set_service_confirm_time_desc'),
            trailing: _buildDropdown(
              ref.tr(state.serviceSettings.appointmentConfirmTime),
            ),
          ),
          _buildDivider(),
          SettingRow(
            title: ref.tr('set_service_cancel_rule'),
            description: ref.tr('set_service_cancel_rule_desc'),
            trailing: _buildDropdown(
              ref.tr(state.serviceSettings.orderCancelRule),
            ),
          ),
          SizedBox(height: 32.h),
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
                ref.tr('set_btn_save'),
                style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          SizedBox(height: 32.h),
        ],
      ),
    );
  }

  Widget _buildDivider() => Divider(height: 1, color: Colors.grey[100]);

  Widget _buildDropdown(String value) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[300]!),
        borderRadius: BorderRadius.circular(6.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Text(
              value,
              style: TextStyle(fontSize: 13.sp, color: const Color(0xFF2D3436)),
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
          ),
          SizedBox(width: 8.w),
          Icon(Icons.keyboard_arrow_down, size: 18.sp, color: Colors.grey),
        ],
      ),
    );
  }

  Widget _buildLanguageDropdown(BuildContext context, WidgetRef ref) {
    final currentLang = ref.watch(languageProvider);
    final notifier = ref.read(languageProvider.notifier);

    return PopupMenuButton<Language>(
      color: Colors.white,
      onSelected: (Language lang) {
        notifier.setLanguage(lang);
      },
      itemBuilder: (BuildContext context) => <PopupMenuEntry<Language>>[
        PopupMenuItem<Language>(
          value: Language.en,
          child: Text(ref.tr('set_lang_en')),
        ),
        PopupMenuItem<Language>(
          value: Language.zh,
          child: Text(ref.tr('set_lang_zh')),
        ),
      ],
      child: _buildDropdown(
        currentLang == Language.en
            ? ref.tr('set_lang_en')
            : ref.tr('set_lang_zh'),
      ),
    );
  }
}
