import 'package:cursimob/app/providers.dart';
import 'package:cursimob/features/chat/data/chat_repository.dart';
import 'package:cursimob/features/chat/presentation/chat_controller.dart';
import 'package:cursimob/features/chat/presentation/chat_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final chatControllerProvider =
    StateNotifierProvider.family<ChatController, ChatState, String>((
      ref,
      agentId,
    ) {
      return ChatController(
        agentId: agentId,
        chatRepo: ref.watch(chatRepositoryProvider),
        agentsRepo: ref.watch(agentsRepositoryProvider),
        authRepo: ref.watch(authRepositoryProvider),
        tokenStorage: ref.watch(tokenStorageProvider),
      );
    });
