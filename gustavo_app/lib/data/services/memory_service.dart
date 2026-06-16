import 'package:hive_flutter/hive_flutter.dart';
import '../models/message_model.dart';

class MemoryService {
  static const String _boxName = 'messages';

  Future<void> init() async {
    await Hive.initFlutter();
    Hive.registerAdapter(MessageModelAdapter());
    await Hive.openBox<MessageModel>(_boxName);
  }

  Box<MessageModel> get _box => Hive.box<MessageModel>(_boxName);

  void saveMessage(MessageModel msg) => _box.add(msg);

  List<MessageModel> getHistory() =>
      _box.values.toList()..sort((a, b) => a.timestamp.compareTo(b.timestamp));

  void clearHistory() => _box.clear();
}
