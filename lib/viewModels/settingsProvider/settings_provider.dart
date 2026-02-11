import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'settings_models.dart';

class SettingsState {
  final NotificationSettings notificationSettings;
  final ServiceSettings serviceSettings;
  final SecurityStatus securityStatus;
  final List<FAQItem> faqs;

  SettingsState({
    required this.notificationSettings,
    required this.serviceSettings,
    required this.securityStatus,
    required this.faqs,
  });

  SettingsState copyWith({
    NotificationSettings? notificationSettings,
    ServiceSettings? serviceSettings,
    SecurityStatus? securityStatus,
    List<FAQItem>? faqs,
  }) {
    return SettingsState(
      notificationSettings: notificationSettings ?? this.notificationSettings,
      serviceSettings: serviceSettings ?? this.serviceSettings,
      securityStatus: securityStatus ?? this.securityStatus,
      faqs: faqs ?? this.faqs,
    );
  }
}

class SettingsNotifier extends Notifier<SettingsState> {
  @override
  SettingsState build() {
    return SettingsState(
      notificationSettings: NotificationSettings(
        newOrder: true,
        refundReminder: true,
        evaluationReminder: true,
        eventNotice: false,
      ),
      serviceSettings: ServiceSettings(
        appointmentConfirmTime: 'set_val_1h',
        orderCancelRule: 'set_val_cancel_24h',
      ),
      securityStatus: SecurityStatus(mobile: '138****1234', email: null),
      faqs: [
        FAQItem(questionKey: 'set_faq_q1', answerKey: 'set_faq_a1'),
        FAQItem(questionKey: 'set_faq_q2', answerKey: 'set_faq_a2'),
        FAQItem(questionKey: 'set_faq_q3', answerKey: 'set_faq_a3'),
        FAQItem(questionKey: 'set_faq_q4', answerKey: 'set_faq_a4'),
        FAQItem(questionKey: 'set_faq_q5', answerKey: 'set_faq_a5'),
      ],
    );
  }

  void toggleNotification(String key, bool value) {
    NotificationSettings current = state.notificationSettings;
    switch (key) {
      case 'newOrder':
        state = state.copyWith(
          notificationSettings: current.copyWith(newOrder: value),
        );
        break;
      case 'refundReminder':
        state = state.copyWith(
          notificationSettings: current.copyWith(refundReminder: value),
        );
        break;
      case 'evaluationReminder':
        state = state.copyWith(
          notificationSettings: current.copyWith(evaluationReminder: value),
        );
        break;
      case 'eventNotice':
        state = state.copyWith(
          notificationSettings: current.copyWith(eventNotice: value),
        );
        break;
    }
  }

  void updateServiceSetting(String key, String value) {
    if (key == 'confirmTime') {
      state = state.copyWith(
        serviceSettings: state.serviceSettings.copyWith(
          appointmentConfirmTime: value,
        ),
      );
    } else if (key == 'cancelRule') {
      state = state.copyWith(
        serviceSettings: state.serviceSettings.copyWith(orderCancelRule: value),
      );
    }
  }
}

final settingsProvider = NotifierProvider<SettingsNotifier, SettingsState>(() {
  return SettingsNotifier();
});
