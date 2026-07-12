import 'package:isar/isar.dart';

part 'chat_history_isar.g.dart';

@collection
class ChatHistoryIsar {
  Id id = 1;

  List<String>? messages;
  String status = 'interviewing';
}
