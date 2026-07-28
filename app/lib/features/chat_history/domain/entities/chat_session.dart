/// @repograph
/// version: 1
/// node: ChatSession
/// type: entity
/// depends_on: []
/// owns: []
/// @end
class ChatSession {
  final String id;
  final String feature; // 'career_path' | 'job_hunter' | 'deep_research'
  final String title;
  final String iconName;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<Map<String, String>> messages;
  final String? parentSessionId;
  final int currentVersion;
  final bool isArchived;

  const ChatSession({
    required this.id,
    required this.feature,
    required this.title,
    this.iconName = 'chat',
    required this.createdAt,
    required this.updatedAt,
    this.messages = const [],
    this.parentSessionId,
    this.currentVersion = 1,
    this.isArchived = false,
  });

  ChatSession copyWith({
    String? id,
    String? feature,
    String? title,
    String? iconName,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<Map<String, String>>? messages,
    String? parentSessionId,
    int? currentVersion,
    bool? isArchived,
  }) {
    return ChatSession(
      id: id ?? this.id,
      feature: feature ?? this.feature,
      title: title ?? this.title,
      iconName: iconName ?? this.iconName,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      messages: messages ?? this.messages,
      parentSessionId: parentSessionId ?? this.parentSessionId,
      currentVersion: currentVersion ?? this.currentVersion,
      isArchived: isArchived ?? this.isArchived,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'feature': feature,
      'title': title,
      'iconName': iconName,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'messages': messages,
      'parentSessionId': parentSessionId,
      'currentVersion': currentVersion,
      'isArchived': isArchived,
    };
  }

  factory ChatSession.fromMap(Map<String, dynamic> map) {
    return ChatSession(
      id: map['id'] as String,
      feature: map['feature'] as String,
      title: map['title'] as String,
      iconName: map['iconName'] as String? ?? 'chat',
      createdAt: DateTime.parse(map['createdAt'] as String),
      updatedAt: DateTime.parse(map['updatedAt'] as String),
      messages: (map['messages'] as List<dynamic>?)
              ?.map((e) => Map<String, String>.from(e as Map))
              .toList() ??
          const [],
      parentSessionId: map['parentSessionId'] as String?,
      currentVersion: map['currentVersion'] as int? ?? 1,
      isArchived: map['isArchived'] as bool? ?? false,
    );
  }
}
