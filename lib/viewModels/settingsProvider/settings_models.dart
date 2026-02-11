class NotificationSettings {
  final bool newOrder;
  final bool refundReminder;
  final bool evaluationReminder;
  final bool eventNotice;

  NotificationSettings({
    required this.newOrder,
    required this.refundReminder,
    required this.evaluationReminder,
    required this.eventNotice,
  });

  NotificationSettings copyWith({
    bool? newOrder,
    bool? refundReminder,
    bool? evaluationReminder,
    bool? eventNotice,
  }) {
    return NotificationSettings(
      newOrder: newOrder ?? this.newOrder,
      refundReminder: refundReminder ?? this.refundReminder,
      evaluationReminder: evaluationReminder ?? this.evaluationReminder,
      eventNotice: eventNotice ?? this.eventNotice,
    );
  }
}

class ServiceSettings {
  final String appointmentConfirmTime;
  final String orderCancelRule;

  ServiceSettings({
    required this.appointmentConfirmTime,
    required this.orderCancelRule,
  });

  ServiceSettings copyWith({
    String? appointmentConfirmTime,
    String? orderCancelRule,
  }) {
    return ServiceSettings(
      appointmentConfirmTime:
          appointmentConfirmTime ?? this.appointmentConfirmTime,
      orderCancelRule: orderCancelRule ?? this.orderCancelRule,
    );
  }
}

class SecurityStatus {
  final String? mobile;
  final String? email;

  SecurityStatus({this.mobile, this.email});
}

class FAQItem {
  final String questionKey;
  final String answerKey;

  FAQItem({required this.questionKey, required this.answerKey});
}
