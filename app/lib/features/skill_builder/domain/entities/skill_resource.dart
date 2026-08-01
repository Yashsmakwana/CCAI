import 'dart:convert';
import 'package:flutter/foundation.dart';

/// Immutable domain entity representing a learning resource attached to a skill node.
/// Can be sourced from model knowledge or fetched in real-time via Tavily Web Search.
@immutable
class SkillResource {
  /// Unique identifier for the resource.
  final String id;

  /// Title or heading of the learning resource.
  final String title;

  /// Direct web URL to access the resource.
  final String url;

  /// Short snippet or summary description of the resource content.
  final String snippet;

  /// Type category of the resource (e.g., 'documentation', 'tutorial', 'video', 'github', 'article').
  final String type;

  /// Indicates whether this resource was fetched via real-time Tavily Web Search.
  final bool isRealtimeWebResult;

  /// Creates a new immutable [SkillResource] instance.
  const SkillResource({
    required this.id,
    required this.title,
    required this.url,
    required this.snippet,
    required this.type,
    this.isRealtimeWebResult = false,
  });

  /// Convenience getter providing backward compatibility for callers expecting `description`.
  String get description => snippet;

  /// Convenience getter providing backward compatibility for callers expecting `isGrounded`.
  bool get isGrounded => isRealtimeWebResult;

  /// Creates a copy of this [SkillResource] with the given fields updated.
  SkillResource copyWith({
    String? id,
    String? title,
    String? url,
    String? snippet,
    String? description,
    String? type,
    bool? isRealtimeWebResult,
    bool? isGrounded,
  }) {
    return SkillResource(
      id: id ?? this.id,
      title: title ?? this.title,
      url: url ?? this.url,
      snippet: snippet ?? description ?? this.snippet,
      type: type ?? this.type,
      isRealtimeWebResult:
          isRealtimeWebResult ?? isGrounded ?? this.isRealtimeWebResult,
    );
  }

  /// Converts this [SkillResource] into a serializable Map.
  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'url': url,
      'snippet': snippet,
      'type': type,
      'isRealtimeWebResult': isRealtimeWebResult,
    };
  }

  /// Factory constructor to construct a [SkillResource] from a Map.
  factory SkillResource.fromMap(Map<String, dynamic> map) {
    return SkillResource(
      id: (map['id'] as String?) ?? '',
      title: (map['title'] as String?) ?? '',
      url: (map['url'] as String?) ?? '',
      snippet:
          (map['snippet'] as String?) ?? (map['description'] as String?) ?? '',
      type: (map['type'] as String?) ?? 'documentation',
      isRealtimeWebResult: (map['isRealtimeWebResult'] as bool?) ??
          (map['isGrounded'] as bool?) ??
          false,
    );
  }

  /// Converts this [SkillResource] into a serializable Map for JSON encoding.
  Map<String, dynamic> toJson() => toMap();

  /// Encodes this [SkillResource] into a JSON string representation.
  String toJsonString() => json.encode(toMap());

  /// Factory constructor to construct a [SkillResource] from JSON (Map or String).
  factory SkillResource.fromJson(dynamic source) {
    if (source is String) {
      return SkillResource.fromMap(json.decode(source) as Map<String, dynamic>);
    } else if (source is Map<String, dynamic>) {
      return SkillResource.fromMap(source);
    } else {
      throw FormatException('Invalid JSON source for SkillResource');
    }
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SkillResource &&
        other.runtimeType == runtimeType &&
        other.id == id &&
        other.title == title &&
        other.url == url &&
        other.snippet == snippet &&
        other.type == type &&
        other.isRealtimeWebResult == isRealtimeWebResult;
  }

  @override
  int get hashCode {
    return Object.hash(
      id,
      title,
      url,
      snippet,
      type,
      isRealtimeWebResult,
    );
  }

  @override
  String toString() {
    return 'SkillResource(id: $id, title: $title, url: $url, snippet: $snippet, type: $type, isRealtimeWebResult: $isRealtimeWebResult)';
  }
}
