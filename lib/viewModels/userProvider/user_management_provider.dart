import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'user_models.dart';

class UserManagementState {
  final List<UserManagementUser> allUsers;
  final List<UserManagementUser> filteredUsers;
  final String searchQuery;
  final List<ChatMessage> chatMessages;

  UserManagementState({
    required this.allUsers,
    required this.filteredUsers,
    required this.searchQuery,
    required this.chatMessages,
  });

  UserManagementState copyWith({
    List<UserManagementUser>? allUsers,
    List<UserManagementUser>? filteredUsers,
    String? searchQuery,
    List<ChatMessage>? chatMessages,
  }) {
    return UserManagementState(
      allUsers: allUsers ?? this.allUsers,
      filteredUsers: filteredUsers ?? this.filteredUsers,
      searchQuery: searchQuery ?? this.searchQuery,
      chatMessages: chatMessages ?? this.chatMessages,
    );
  }
}

class UserManagementNotifier extends Notifier<UserManagementState> {
  @override
  UserManagementState build() {
    return UserManagementState(
      allUsers: _mockUsers,
      filteredUsers: _mockUsers,
      searchQuery: '',
      chatMessages: _mockChat,
    );
  }

  static final List<UserManagementUser> _mockUsers = [
    UserManagementUser(
      id: '1',
      name: 'Mr. Li',
      phoneNumber: '138****1234',
      tags: ['user_tag_vip', 'user_tag_existing'],
      petInfo: 'Wangcai - Golden Retriever - 3 years old',
      lastVisit: '2026-01-28',
      isOnline: true,
      avatarText: 'plum',
    ),
    UserManagementUser(
      id: '2',
      name: 'Ms. Wang',
      phoneNumber: '139****5678',
      tags: ['user_tag_new'],
      petInfo: 'Mimi - Ragdoll cat - 2 years old',
      lastVisit: '2026-01-29',
      isOnline: true,
      avatarText: 'king',
    ),
    UserManagementUser(
      id: '3',
      name: 'Mr. Zhang',
      phoneNumber: '137****9012',
      tags: ['user_tag_existing'],
      petInfo: 'Little Black - Labrador - 4 years old',
      lastVisit: '2026-01-25',
      isOnline: false,
      avatarText: 'open',
    ),
  ];

  static final List<ChatMessage> _mockChat = [
    ChatMessage(
      id: '1',
      senderId: '1',
      text:
          'Hello, I would like to inquire about the price of foster care services.',
      timestamp: '10:00',
      isMe: false,
    ),
    ChatMessage(
      id: '2',
      senderId: 'me',
      text:
          'Hello! Our boarding service prices are: small dogs 60 yuan/day, medium dogs 80 yuan/day, and large dogs 100 yuan/day. What breed is your pet?',
      timestamp: '10:05',
      isMe: true,
    ),
    ChatMessage(
      id: '3',
      senderId: '1',
      text: "It's a Golden Retriever, which is a large breed.",
      timestamp: '10:10',
      isMe: false,
    ),
    ChatMessage(
      id: '4',
      senderId: 'me',
      text:
          'Okay, Golden Retrievers are large dogs, and boarding costs 100 yuan per day. We provide 24-hour supervision, two walks per day, and professional dietary management. Would you like us to reserve a spot for you?',
      timestamp: '10:15',
      isMe: true,
    ),
  ];

  void updateSearch(String query) {
    final filtered = state.allUsers.where((user) {
      return user.name.toLowerCase().contains(query.toLowerCase()) ||
          user.phoneNumber.contains(query);
    }).toList();
    state = state.copyWith(searchQuery: query, filteredUsers: filtered);
  }

  void sendMessage(String text) {
    if (text.trim().isEmpty) return;
    final newMessage = ChatMessage(
      id: DateTime.now().toString(),
      senderId: 'me',
      text: text,
      timestamp:
          '${DateTime.now().hour}:${DateTime.now().minute.toString().padLeft(2, '0')}',
      isMe: true,
    );
    state = state.copyWith(chatMessages: [...state.chatMessages, newMessage]);
  }
}

final userManagementProvider =
    NotifierProvider<UserManagementNotifier, UserManagementState>(() {
      return UserManagementNotifier();
    });
