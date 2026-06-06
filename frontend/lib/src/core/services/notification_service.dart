abstract class NotificationService {
  const NotificationService();

  Future<void> initialize();
  Future<void> showMessageNotification({required String title, required String body, String? payload});
}

class MockNotificationService implements NotificationService {
  const MockNotificationService();

  @override
  Future<void> initialize() async {}

  @override
  Future<void> showMessageNotification({required String title, required String body, String? payload}) async {}
}