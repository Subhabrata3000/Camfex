class AppNotification {
  final String id, title, body, type;
  final DateTime time;
  final bool isRead;
  const AppNotification({
    required this.id, required this.title, required this.body,
    required this.type, required this.time, required this.isRead,
  });
}
