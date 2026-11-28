import 'dart:io';

import 'package:english_professor/services/chat_history_store.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory temporaryDirectory;
  late ChatHistoryStore store;

  setUp(() async {
    temporaryDirectory = await Directory.systemTemp.createTemp(
      'english_professor_history_',
    );
    store = ChatHistoryStore(
      directoryProvider: () async => temporaryDirectory,
    );
  });

  tearDown(() async {
    await temporaryDirectory.delete(recursive: true);
  });

  test('saves and restores conversations in most-recent-first order', () async {
    final earlier = DateTime(2026, 11, 27);
    final later = DateTime(2026, 11, 28);
    final firstChat = SavedChat(
      id: 'first',
      title: 'Explain present perfect',
      createdAt: earlier,
      updatedAt: earlier,
      messages: const [
        SavedChatMessage(
          role: 'user',
          content: 'Explain present perfect',
          displayText: 'Explain present perfect',
        ),
        SavedChatMessage(
          role: 'assistant',
          content: 'It describes experience.',
          displayText: 'It describes experience.',
        ),
      ],
    );
    final secondChat = SavedChat(
      id: 'second',
      title: 'Vocabulary',
      createdAt: later,
      updatedAt: later,
      messages: const [
        SavedChatMessage(
          role: 'user',
          content: 'Define concise',
          displayText: 'Define concise',
        ),
      ],
    );

    await store.saveAll([firstChat]);
    await store.saveAll([firstChat, secondChat]);
    final chats = await store.load();

    expect(chats.map((chat) => chat.id), ['second', 'first']);
    expect(chats.last.messages, hasLength(2));
    expect(chats.last.messages.last.displayText, 'It describes experience.');
  });

  test('removing a chat from the saved list deletes it from disk', () async {
    final chat = SavedChat(
      id: 'to-delete',
      title: 'Temporary conversation',
      createdAt: DateTime(2026, 11, 28),
      updatedAt: DateTime(2026, 11, 28),
      messages: const [],
    );

    await store.saveAll([chat]);
    await store.saveAll([]);

    expect(await store.load(), isEmpty);
  });
}
