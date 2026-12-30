import '../models/chat.dart';
import '../models/member.dart';
import '../models/paged_result.dart';
import '../models/user.dart';
import 'base_provider.dart';

class UserProvider extends BaseProvider<User> {
  UserProvider(super.api) : super(endpoint: 'users');

  @override
  User fromJson(Map<String, dynamic> json) => User.fromJson(json);

  Future<User> setActive(int id, bool isActive) async {
    final User user = fromJson(await api.put('$endpoint/$id/status', {'isActive': isActive}));
    refresh();

    return user;
  }
}

class NewsProvider extends BaseProvider<News> {
  NewsProvider(super.api) : super(endpoint: 'news');

  @override
  News fromJson(Map<String, dynamic> json) => News.fromJson(json);
}

class ReviewProvider extends BaseProvider<Review> {
  ReviewProvider(super.api) : super(endpoint: 'reviews');

  @override
  Review fromJson(Map<String, dynamic> json) => Review.fromJson(json);
}

class WishlistProvider extends BaseProvider<WishlistItem> {
  WishlistProvider(super.api) : super(endpoint: 'wishlist');

  @override
  WishlistItem fromJson(Map<String, dynamic> json) => WishlistItem.fromJson(json);

  Future<WishlistItem> add(int bookId) async {
    final WishlistItem item = fromJson(await api.post('$endpoint/$bookId'));
    refresh();

    return item;
  }
}

class NotificationProvider extends BaseProvider<MemberNotification> {
  int unreadCount = 0;

  NotificationProvider(super.api) : super(endpoint: 'notifications');

  @override
  MemberNotification fromJson(Map<String, dynamic> json) => MemberNotification.fromJson(json);

  Future<void> loadUnreadCount() async {
    final PagedResult<MemberNotification> unread = await get(pageSize: 1, filter: {'isRead': false});
    final int count = unread.totalCount ?? 0;
    if (count != unreadCount) {
      unreadCount = count;
      refresh();
    }
  }

  Future<void> markAsRead(int id) async {
    await api.put('$endpoint/$id/read');
    await loadUnreadCount();
  }

  Future<void> markAllAsRead() async {
    await api.put('$endpoint/read-all');
    await loadUnreadCount();
  }
}

class ChatProvider extends BaseProvider<ChatSession> {
  static const int maxSessions = 5;
  static const int maxMessages = 20;

  ChatProvider(super.api) : super(endpoint: 'chatsessions');

  @override
  ChatSession fromJson(Map<String, dynamic> json) => ChatSession.fromJson(json);

  Future<ChatSession> create() async {
    final ChatSession session = fromJson(await api.post(endpoint));
    refresh();

    return session;
  }

  Future<List<ChatMessage>> getMessages(int sessionId) async {
    final List<dynamic> json = await api.get('$endpoint/$sessionId/messages');

    return json.map((dynamic item) => ChatMessage.fromJson(item as Map<String, dynamic>)).toList();
  }

  Future<ChatMessage> send(int sessionId, String content) async {
    final ChatMessage reply = ChatMessage.fromJson(
      await api.post('$endpoint/$sessionId/messages', {'content': content}),
    );
    refresh();

    return reply;
  }
}
