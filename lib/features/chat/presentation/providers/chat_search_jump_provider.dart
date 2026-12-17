import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Id pesan dari sheet search; [ChatPage] listen lalu scroll + highlight.
class ChatSearchJumpRequest extends Notifier<String?> {
  @override
  String? build() => null;

  void request(String id) => state = id;

  void clear() => state = null;
}

final chatSearchJumpRequestProvider =
    NotifierProvider.autoDispose<ChatSearchJumpRequest, String?>(
      ChatSearchJumpRequest.new,
    );
