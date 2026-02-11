class UserManagementUser {
  final String id;
  final String name;
  final String phoneNumber;
  final List<String> tags;
  final String petInfo;
  final String lastVisit;
  final bool isOnline;
  final String avatarText;

  UserManagementUser({
    required this.id,
    required this.name,
    required this.phoneNumber,
    required this.tags,
    required this.petInfo,
    required this.lastVisit,
    required this.isOnline,
    required this.avatarText,
  });

  UserManagementUser copyWith({
    String? id,
    String? name,
    String? phoneNumber,
    List<String>? tags,
    String? petInfo,
    String? lastVisit,
    bool? isOnline,
    String? avatarText,
  }) {
    return UserManagementUser(
      id: id ?? this.id,
      name: name ?? this.name,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      tags: tags ?? this.tags,
      petInfo: petInfo ?? this.petInfo,
      lastVisit: lastVisit ?? this.lastVisit,
      isOnline: isOnline ?? this.isOnline,
      avatarText: avatarText ?? this.avatarText,
    );
  }
}

class ChatMessage {
  final String id;
  final String senderId;
  final String text;
  final String timestamp;
  final bool isMe;

  ChatMessage({
    required this.id,
    required this.senderId,
    required this.text,
    required this.timestamp,
    required this.isMe,
  });
}
