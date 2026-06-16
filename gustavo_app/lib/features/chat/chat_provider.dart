import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../data/models/message_model.dart';
import '../../data/services/api_service.dart';
import '../../data/services/memory_service.dart';

final memoryServiceProvider = Provider((_) => MemoryService());
final apiServiceProvider = Provider((_) => ApiService());

final chatProvider = StateNotifierProvider<ChatNotifier, ChatState>((ref) {
  return ChatNotifier(
    ref.read(apiServiceProvider),
    ref.read(memoryServiceProvider),
  );
});

class ChatState {
  final List<MessageModel> messages;
  final bool isLoading;
  final String activeMode;

  const ChatState({
    this.messages = const [],
    this.isLoading = false,
    this.activeMode = 'chat',
  });

  ChatState copyWith({
    List<MessageModel>? messages,
    bool? isLoading,
    String? activeMode,
  }) => ChatState(
    messages: messages ?? this.messages,
    isLoading: isLoading ?? this.isLoading,
    activeMode: activeMode ?? this.activeMode,
  );
}

class ChatNotifier extends StateNotifier<ChatState> {
  final ApiService _api;
  final MemoryService _memory;
  final _uuid = const Uuid();
  final String _userId = 'user_001'; // à remplacer par un vrai ID

  ChatNotifier(this._api, this._memory) : super(const ChatState()) {
    _loadHistory();
  }

  void _loadHistory() {
    final history = _memory.getHistory();
    state = state.copyWith(messages: history);
  }

  Future<void> sendMessage(String content) async {
    final userMsg = MessageModel(
      id: _uuid.v4(),
      content: content,
      isUser: true,
      mode: state.activeMode,
      timestamp: DateTime.now(),
    );

    _memory.saveMessage(userMsg);
    state = state.copyWith(
      messages: [...state.messages, userMsg],
      isLoading: true,
    );

    try {
      final result = await _api.sendMessage(
        userId: _userId,
        message: content,
        mode: state.activeMode,
      );

      final botMsg = MessageModel(
        id: _uuid.v4(),
        content: result['reply'] as String,
        isUser: false,
        mode: result['mode'] as String,
        timestamp: DateTime.now(),
      );

      _memory.saveMessage(botMsg);
      state = state.copyWith(
        messages: [...state.messages, botMsg],
        isLoading: false,
        activeMode: result['detected_mode'] as String? ?? state.activeMode,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false);
    }
  }

  void setMode(String mode) => state = state.copyWith(activeMode: mode);
}
