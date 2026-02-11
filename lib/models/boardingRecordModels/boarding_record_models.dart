// 10.1 Check-in Request Model
class BoardingCheckInRequest {
  final double checkInWeight;
  final String checkInHealth;
  final String checkInPhoto;
  final String dietaryPreferences;
  final String specialRequirements;

  BoardingCheckInRequest({
    required this.checkInWeight,
    required this.checkInHealth,
    required this.checkInPhoto,
    required this.dietaryPreferences,
    required this.specialRequirements,
  });

  Map<String, dynamic> toJson() => {
    'check_in_weight': checkInWeight,
    'check_in_health': checkInHealth,
    'check_in_photo': checkInPhoto,
    'dietary_preferences': dietaryPreferences,
    'special_requirements': specialRequirements,
  };
}

// 10.2 Check-out Request Model
class BoardingCheckOutRequest {
  final double additionalCost;
  final double finalAmount;
  final String notes;

  BoardingCheckOutRequest({
    required this.additionalCost,
    required this.finalAmount,
    required this.notes,
  });

  Map<String, dynamic> toJson() => {
    'additional_cost': additionalCost,
    'final_amount': finalAmount,
    'notes': notes,
  };
}

// 10.3 Daily Record Request Model
class BoardingDailyRecordRequest {
  final String date;
  final double weight;
  final String mealTime;
  final int walkDuration;
  final String cleaningInfo;
  final String behaviorNotes;
  final String photo;
  final String video;

  BoardingDailyRecordRequest({
    required this.date,
    required this.weight,
    required this.mealTime,
    required this.walkDuration,
    required this.cleaningInfo,
    required this.behaviorNotes,
    required this.photo,
    required this.video,
  });

  Map<String, dynamic> toJson() => {
    'date': date,
    'weight': weight,
    'meal_time': mealTime,
    'walk_duration': walkDuration,
    'cleaning_info': cleaningInfo,
    'behavior_notes': behaviorNotes,
    'photo': photo,
    'video': video,
  };
}

// 10.4 Exception Report Request Model
class BoardingExceptionReportRequest {
  final String type; // sick, picky, mood
  final String details;
  final String action;
  final String photo;
  final bool urgent;

  BoardingExceptionReportRequest({
    required this.type,
    required this.details,
    required this.action,
    required this.photo,
    required this.urgent,
  });

  Map<String, dynamic> toJson() => {
    'type': type,
    'details': details,
    'action': action,
    'photo': photo,
    'urgent': urgent,
  };
}
