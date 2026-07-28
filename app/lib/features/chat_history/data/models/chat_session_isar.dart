import 'package:isar/isar.dart';
import '../../domain/entities/chat_session.dart';
import '../../../career_path/data/local/isar_storage_repository.dart';

part 'chat_session_isar.g.dart';

/// @repograph
/// version: 1
/// node: ChatSessionIsar
/// type: model
/// depends_on:
///   - ChatSession
/// owns: []
/// @end
@collection
class ChatSessionIsar {
  Id id = Isar.autoIncrement;

  @Index(unique: true, replace: true)
  String? sessionId;

  String? feature;
  String? title;
  String? iconName;
  DateTime? createdAt;
  DateTime? updatedAt;
  List<String>? messages;
  String? parentSessionId;
  int currentVersion = 1;
  bool isArchived = false;

  static ChatSessionIsar fromEntity(ChatSession session, int isarId) {
    return ChatSessionIsar()
      ..id = isarId
      ..sessionId = session.id
      ..feature = session.feature
      ..title = session.title
      ..iconName = session.iconName
      ..createdAt = session.createdAt
      ..updatedAt = session.updatedAt
      ..messages = ChatSerialization.serialize(session.messages)
      ..parentSessionId = session.parentSessionId
      ..currentVersion = session.currentVersion
      ..isArchived = session.isArchived;
  }

  ChatSession toEntity() {
    return ChatSession(
      id: sessionId ?? '',
      feature: feature ?? 'career_path',
      title: title ?? 'Untitled Session',
      iconName: iconName ?? 'chat',
      createdAt: createdAt ?? DateTime.now(),
      updatedAt: updatedAt ?? DateTime.now(),
      messages: messages != null ? ChatSerialization.deserialize(messages!) : const [],
      parentSessionId: parentSessionId,
      currentVersion: currentVersion,
      isArchived: isArchived,
    );
  }
}
