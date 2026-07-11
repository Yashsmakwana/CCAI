import 'package:isar/isar.dart';

part 'chat_history_isar.g.dart';

@collection
class ChatHistoryIsar {
  Id id = 1;

  // Store as a JSON string or list of custom embedded objects.
  // Using simple strings with prefix (e.g. "user:...", "ai:...") to save complexity for MVP.
  List<String>? messages;
}
