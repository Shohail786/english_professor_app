import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

class SavedChatMessage {
  final String role;
  final String content;
  final String displayText;

  const SavedChatMessage({
    required this.role,
    required this.content,
    required this.displayText,
  });

  Map<String, Object?> toJson() => {
        'role': role,
        'content': content,
        'displayText': displayText,
      };

  factory SavedChatMessage.fromJson(Object? value) {
    if (value is! Map<String, dynamic>) {
      throw const FormatException('Invalid saved chat message.');
    }

    return SavedChatMessage(
      role: _requiredString(value, 'role'),
      content: _requiredString(value, 'content'),
      displayText: _requiredString(value, 'displayText'),
    );
  }
}

class SavedChat {
  final String id;
  final String title;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<SavedChatMessage> messages;

  const SavedChat({
    required this.id,
    required this.title,
    required this.createdAt,
    required this.updatedAt,
    required this.messages,
  });

  Map<String, Object?> toJson() => {
        'id': id,
        'title': title,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
        'messages': messages.map((message) => message.toJson()).toList(),
      };

  factory SavedChat.fromJson(Object? value) {
    if (value is! Map<String, dynamic>) {
      throw const FormatException('Invalid saved chat.');
    }

    final messages = value['messages'];
    if (messages is! List) {
      throw const FormatException('Saved chat messages are missing.');
    }

    return SavedChat(
      id: _requiredString(value, 'id'),
      title: _requiredString(value, 'title'),
      createdAt: _requiredDateTime(value, 'createdAt'),
      updatedAt: _requiredDateTime(value, 'updatedAt'),
      messages: messages.map(SavedChatMessage.fromJson).toList(),
    );
  }
}

class ChatHistoryStore {
  static const String _fileName = 'english_professor_chat_history.json';

  final Future<Directory> Function() _directoryProvider;

  ChatHistoryStore({
    Future<Directory> Function()? directoryProvider,
  }) : _directoryProvider = directoryProvider ?? getApplicationSupportDirectory;

  Future<List<SavedChat>> load() async {
    final file = await _historyFile();
    if (!await file.exists()) return [];

    final decoded = jsonDecode(await file.readAsString());
    if (decoded is! List) {
      throw const FormatException('Saved chat history is not a list.');
    }

    final chats = decoded.map(SavedChat.fromJson).toList();
    chats.sort((left, right) => right.updatedAt.compareTo(left.updatedAt));
    return chats;
  }

  Future<void> saveAll(List<SavedChat> chats) async {
    final file = await _historyFile();
    await file.parent.create(recursive: true);

    final temporaryFile = File('${file.path}.tmp');
    await temporaryFile.writeAsString(
      jsonEncode(chats.map((chat) => chat.toJson()).toList()),
      flush: true,
    );

    try {
      await temporaryFile.rename(file.path);
    } catch (_) {
      if (await temporaryFile.exists()) {
        await temporaryFile.delete();
      }
      rethrow;
    }
  }

  Future<File> _historyFile() async {
    final directory = await _directoryProvider();
    return File('${directory.path}${Platform.pathSeparator}$_fileName');
  }
}

String _requiredString(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is! String) {
    throw FormatException('Invalid or missing "$key" in saved chat history.');
  }
  return value;
}

DateTime _requiredDateTime(Map<String, dynamic> json, String key) {
  final value = _requiredString(json, key);
  final parsed = DateTime.tryParse(value);
  if (parsed == null) {
    throw FormatException('Invalid "$key" in saved chat history.');
  }
  return parsed;
}
