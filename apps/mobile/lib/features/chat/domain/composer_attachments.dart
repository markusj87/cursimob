import 'dart:convert';
import 'dart:typed_data';

enum ComposerInteractionMode {
  agent,
  plan,
  ask,
  debug;

  String get apiValue => name;

  static ComposerInteractionMode fromApi(String? value) {
    return ComposerInteractionMode.values.firstWhere(
      (mode) => mode.name == value,
      orElse: () => ComposerInteractionMode.agent,
    );
  }
}

class ComposerImageAttachment {
  const ComposerImageAttachment({
    required this.bytes,
    required this.mimeType,
    required this.fileName,
  });

  final Uint8List bytes;
  final String mimeType;
  final String fileName;

  Map<String, dynamic> toRunInputJson() {
    return {
      'data': base64Encode(bytes),
      'mimeType': mimeType,
    };
  }
}

class ComposerSkill {
  const ComposerSkill({
    required this.id,
    required this.title,
    required this.description,
    required this.prompt,
  });

  final String id;
  final String title;
  final String description;
  final String prompt;

  Map<String, dynamic> toRunInputJsonEntry() {
    return {
      'description': description,
      'prompt': prompt,
    };
  }
}

class ChatSendPayload {
  const ChatSendPayload({
    required this.prompt,
    required this.mode,
    this.images = const [],
    this.skills = const [],
  });

  final String prompt;
  final ComposerInteractionMode mode;
  final List<ComposerImageAttachment> images;
  final List<ComposerSkill> skills;

  Map<String, dynamic>? runInputJson() {
    if (images.isEmpty && skills.isEmpty) {
      return null;
    }
    return {
      if (images.isNotEmpty)
        'images': images.map((image) => image.toRunInputJson()).toList(),
      if (skills.isNotEmpty)
        'skills': {
          for (final skill in skills) skill.id: skill.toRunInputJsonEntry(),
        },
    };
  }
}
