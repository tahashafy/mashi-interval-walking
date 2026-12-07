import 'dart:async';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';

@pragma('vm:entry-point')
void startCallback() {
  FlutterForegroundTask.setTaskHandler(WorkoutForegroundTaskHandler());
}

class WorkoutForegroundTaskHandler extends TaskHandler {
  @override
  Future<void> onStart(DateTime timestamp, TaskStarter starter) async {
    // Initialized foreground service
  }

  @override
  void onRepeatEvent(DateTime timestamp) {
    // Emit 1-second heartbeat tick to main isolate
    FlutterForegroundTask.sendDataToMain({'tick': timestamp.millisecondsSinceEpoch});
  }

  @override
  Future<void> onDestroy(DateTime timestamp) async {
    // Cleanup when foreground service stops
  }

  @override
  void onNotificationButtonPressed(String id) {
    FlutterForegroundTask.sendDataToMain({'action': id});
  }
}

class ForegroundTimerService {
  static void initForegroundTask() {
    FlutterForegroundTask.init(
      androidNotificationOptions: AndroidNotificationOptions(
        channelId: 'mashi_workout_channel',
        channelName: 'مؤقت المشي المتقطع',
        channelDescription: 'يعرض حالة التمرين والوقت المتبقي أثناء التشغيل في الخلفية',
        channelImportance: NotificationChannelImportance.LOW,
        priority: NotificationPriority.LOW,
      ),
      iosNotificationOptions: const IOSNotificationOptions(
        showNotification: true,
        playSound: false,
      ),
      foregroundTaskOptions: ForegroundTaskOptions(
        eventAction: ForegroundTaskEventAction.repeat(1000),
        autoRunOnBoot: false,
        autoRunOnMyPackageReplaced: false,
        allowWakeLock: true,
        allowWifiLock: false,
      ),
    );
  }

  static Future<void> start({
    required String title,
    required String body,
  }) async {
    if (await FlutterForegroundTask.isRunningService) {
      await updateNotification(title: title, body: body);
      return;
    }

    await FlutterForegroundTask.requestNotificationPermission();

    await FlutterForegroundTask.startService(
      serviceId: 2026,
      notificationTitle: title,
      notificationText: body,
      callback: startCallback,
    );
  }

  static Future<void> updateNotification({
    required String title,
    required String body,
  }) async {
    if (await FlutterForegroundTask.isRunningService) {
      await FlutterForegroundTask.updateService(
        notificationTitle: title,
        notificationText: body,
      );
    }
  }

  static Future<void> stop() async {
    if (await FlutterForegroundTask.isRunningService) {
      await FlutterForegroundTask.stopService();
    }
  }
}
