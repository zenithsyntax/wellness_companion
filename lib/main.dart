import 'package:flutter/material.dart';
import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Awesome Notifications
  await AwesomeNotifications().initialize(
    null,
    [
      NotificationChannel(
        channelKey: 'reminder_channel',
        channelName: 'Reminder Notifications',
        channelDescription: 'Channel for 1-minute reminders',
        importance: NotificationImportance.High,
        defaultColor: Colors.teal,
        channelShowBadge: true,
      ),
    ],
  );

  // Set static listener for notification actions
  await AwesomeNotifications().setListeners(
    onActionReceivedMethod: notificationActionHandler,
  );

  runApp(const MyApp());
}

// Top-level method to handle notification actions
Future<void> notificationActionHandler(ReceivedAction receivedAction) async {
  final prefs = await SharedPreferences.getInstance();

  if (receivedAction.buttonKeyPressed == 'OK') {
    await prefs.setString('notification_result', 'OK pressed');
  } else if (receivedAction.buttonKeyPressed == 'CANCEL') {
    await prefs.setString('notification_result', 'Cancel pressed');
  }

  print('Notification Action: ${prefs.getString('notification_result')}');

  // Update UI if app is in foreground
  if (HomePage.homeKey.currentState != null) {
    HomePage.homeKey.currentState!.loadNotificationResult();
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      home: HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  static final GlobalKey<_HomePageState> homeKey = GlobalKey<_HomePageState>();

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  bool isRunning = false;
  String notificationResult = "No action yet";
  final int notificationId = 1001;

  @override
  void initState() {
    super.initState();
    loadNotificationStatus();
    loadNotificationResult();
  }

  Future<void> loadNotificationStatus() async {
    final prefs = await SharedPreferences.getInstance();
    bool running = prefs.getBool('notification_running') ?? false;
    setState(() {
      isRunning = running;
    });
  }

  Future<void> saveNotificationStatus(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notification_running', value);
  }

  Future<void> loadNotificationResult() async {
    final prefs = await SharedPreferences.getInstance();
    String? result = prefs.getString('notification_result');
    setState(() {
      notificationResult = result ?? "No action yet";
    });
  }

  void startRepeatingNotification() async {
  // Check notification permission
  bool isAllowed = await AwesomeNotifications().isNotificationAllowed();
  
  if (!isAllowed) {
    // Ask for permission
    bool granted = await AwesomeNotifications()
        .requestPermissionToSendNotifications();
    if (!granted) {
      // User denied permission
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Notification permission denied!')),
      );
      return;
    }
  }

  // Now create the notification
  AwesomeNotifications().createNotification(
    content: NotificationContent(
      id: notificationId,
      channelKey: 'reminder_channel',
      title: 'Reminder',
      body: '1 minute completed!',
    ),
    actionButtons: [
      NotificationActionButton(
        key: 'OK',
        label: 'OK',
      ),
      NotificationActionButton(
        key: 'CANCEL',
        label: 'Cancel',
        isDangerousOption: true,
      ),
    ],
    schedule: NotificationInterval(
      interval: const Duration(minutes: 1),
      repeats: true,
    ),
  );

  setState(() => isRunning = true);
  saveNotificationStatus(true);
}


  void stopRepeatingNotification() {
    AwesomeNotifications().cancel(notificationId);
    setState(() => isRunning = false);
    saveNotificationStatus(false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: HomePage.homeKey,
      appBar: AppBar(title: const Text('1 Min Reminder')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              isRunning ? "Reminder is RUNNING" : "Reminder is STOPPED",
              style: const TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 10),
            Text(
              "Last Notification Action: $notificationResult",
              style: const TextStyle(fontSize: 16, color: Colors.blue),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: isRunning ? null : startRepeatingNotification,
              child: const Text("Start 1-Minute Notification"),
            ),
            const SizedBox(height: 15),
            ElevatedButton(
              onPressed: isRunning ? stopRepeatingNotification : null,
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: const Text("Stop Notification"),
            ),
          ],
        ),
      ),
    );
  }
}
