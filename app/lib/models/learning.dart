import 'dart:convert';

class SceneNode {
  const SceneNode({
    required this.id,
    required this.label,
    required this.x,
    required this.y,
    this.detail = '',
    this.highlighted = false,
  });

  final String id;
  final String label;
  final double x;
  final double y;
  final String detail;
  final bool highlighted;

  SceneNode copyWith({bool? highlighted, String? detail}) => SceneNode(
        id: id,
        label: label,
        x: x,
        y: y,
        detail: detail ?? this.detail,
        highlighted: highlighted ?? this.highlighted,
      );

  Map<String, Object?> toJson() => {
        'id': id,
        'label': label,
        'x': x,
        'y': y,
        'detail': detail,
        'highlighted': highlighted,
      };

  factory SceneNode.fromJson(Map<String, dynamic> json) => SceneNode(
        id: json['id'] as String,
        label: json['label'] as String,
        x: (json['x'] as num).toDouble(),
        y: (json['y'] as num).toDouble(),
        detail: json['detail'] as String? ?? '',
        highlighted: json['highlighted'] as bool? ?? false,
      );
}

class LearningScene {
  const LearningScene({
    required this.title,
    required this.summary,
    required this.nodes,
    this.connectors = const [],
  });

  final String title;
  final String summary;
  final List<SceneNode> nodes;
  final List<List<String>> connectors;

  LearningScene copyWith({String? title, String? summary, List<SceneNode>? nodes}) =>
      LearningScene(
        title: title ?? this.title,
        summary: summary ?? this.summary,
        nodes: nodes ?? this.nodes,
        connectors: connectors,
      );

  Map<String, Object?> toJson() => {
        'title': title,
        'summary': summary,
        'nodes': nodes.map((node) => node.toJson()).toList(),
        'connectors': connectors,
      };

  factory LearningScene.fromJson(Map<String, dynamic> json) => LearningScene(
        title: json['title'] as String,
        summary: json['summary'] as String,
        nodes: (json['nodes'] as List<dynamic>)
            .map((node) => SceneNode.fromJson(node as Map<String, dynamic>))
            .toList(),
        connectors: (json['connectors'] as List<dynamic>? ?? [])
            .map((pair) => (pair as List<dynamic>).cast<String>())
            .toList(),
      );
}

class ChatMessage {
  const ChatMessage({required this.text, required this.isUser, required this.createdAt});

  final String text;
  final bool isUser;
  final DateTime createdAt;

  Map<String, Object?> toJson() => {
        'text': text,
        'isUser': isUser,
        'createdAt': createdAt.toIso8601String(),
      };

  factory ChatMessage.fromJson(Map<String, dynamic> json) => ChatMessage(
        text: json['text'] as String,
        isUser: json['isUser'] as bool,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}

class LearningSession {
  const LearningSession({
    required this.id,
    required this.title,
    required this.updatedAt,
    required this.scene,
    required this.messages,
  });

  final String id;
  final String title;
  final DateTime updatedAt;
  final LearningScene scene;
  final List<ChatMessage> messages;

  LearningSession copyWith({
    String? title,
    DateTime? updatedAt,
    LearningScene? scene,
    List<ChatMessage>? messages,
  }) =>
      LearningSession(
        id: id,
        title: title ?? this.title,
        updatedAt: updatedAt ?? this.updatedAt,
        scene: scene ?? this.scene,
        messages: messages ?? this.messages,
      );

  Map<String, Object?> toJson() => {
        'id': id,
        'title': title,
        'updatedAt': updatedAt.toIso8601String(),
        'scene': scene.toJson(),
        'messages': messages.map((message) => message.toJson()).toList(),
      };

  factory LearningSession.fromJson(Map<String, dynamic> json) => LearningSession(
        id: json['id'] as String,
        title: json['title'] as String,
        updatedAt: DateTime.parse(json['updatedAt'] as String),
        scene: LearningScene.fromJson(json['scene'] as Map<String, dynamic>),
        messages: (json['messages'] as List<dynamic>)
            .map((message) => ChatMessage.fromJson(message as Map<String, dynamic>))
            .toList(),
      );
}

String encodeSessions(List<LearningSession> sessions) =>
    jsonEncode(sessions.map((session) => session.toJson()).toList());
