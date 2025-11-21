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
        channelDescription: 'Channel for scheduled reminders',
        importance: NotificationImportance.High,
        defaultColor: Colors.teal,
        channelShowBadge: true,
      ),
      NotificationChannel(
        channelKey: 'alarm_channel',
        channelName: 'Alarm Notifications',
        channelDescription: 'Channel for alarms with full screen',
        importance: NotificationImportance.Max,
        defaultColor: Colors.red,
        channelShowBadge: true,
        playSound: true,
        criticalAlerts: true,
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
    await prefs.setString('notification_result_${receivedAction.id}', 'OK pressed');
  } else if (receivedAction.buttonKeyPressed == 'CANCEL') {
    await prefs.setString('notification_result_${receivedAction.id}', 'Cancel pressed');
  }

  print('Notification ${receivedAction.id} Action: ${prefs.getString('notification_result_${receivedAction.id}')}');

  // Update UI if app is in foreground
  if (HomePage.homeKey.currentState != null) {
    HomePage.homeKey.currentState!.loadNotificationResults();
  }

  // If it's an alarm, show the alarm screen
  String? notifType = await prefs.getString('notification_type_${receivedAction.id}');
  if (notifType == 'alarm' && MyApp.navigatorKey.currentContext != null) {
    Navigator.of(MyApp.navigatorKey.currentContext!).push(
      MaterialPageRoute(
        builder: (context) => AlarmScreen(notificationId: receivedAction.id!),
      ),
    );
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  static final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navigatorKey,
      home: const HomePage(),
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
  // Notification 1 variables
  bool isRunning1 = false;
  String notificationResult1 = "No action yet";
  TimeOfDay? scheduledTime1;
  int intervalMinutes1 = 1;
  final int notificationId1 = 1001;
  String notificationType1 = 'notification'; // 'notification' or 'alarm'

  // Notification 2 variables
  bool isRunning2 = false;
  String notificationResult2 = "No action yet";
  TimeOfDay? scheduledTime2;
  int intervalMinutes2 = 1;
  final int notificationId2 = 1002;
  String notificationType2 = 'notification'; // 'notification' or 'alarm'

  @override
  void initState() {
    super.initState();
    loadAllSettings();
  }

  Future<void> loadAllSettings() async {
    await loadNotificationStatus(1);
    await loadNotificationStatus(2);
    await loadNotificationResults();
    await loadScheduledTime(1);
    await loadScheduledTime(2);
    await loadInterval(1);
    await loadInterval(2);
    await loadNotificationType(1);
    await loadNotificationType(2);
  }

  Future<void> loadNotificationStatus(int notifNum) async {
    final prefs = await SharedPreferences.getInstance();
    bool running = prefs.getBool('notification_running_$notifNum') ?? false;
    setState(() {
      if (notifNum == 1) {
        isRunning1 = running;
      } else {
        isRunning2 = running;
      }
    });
  }

  Future<void> saveNotificationStatus(int notifNum, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notification_running_$notifNum', value);
  }

  Future<void> loadNotificationResults() async {
    final prefs = await SharedPreferences.getInstance();
    String? result1 = prefs.getString('notification_result_$notificationId1');
    String? result2 = prefs.getString('notification_result_$notificationId2');
    setState(() {
      notificationResult1 = result1 ?? "No action yet";
      notificationResult2 = result2 ?? "No action yet";
    });
  }

  Future<void> loadScheduledTime(int notifNum) async {
    final prefs = await SharedPreferences.getInstance();
    int? hour = prefs.getInt('scheduled_hour_$notifNum');
    int? minute = prefs.getInt('scheduled_minute_$notifNum');
    
    if (hour != null && minute != null) {
      setState(() {
        if (notifNum == 1) {
          scheduledTime1 = TimeOfDay(hour: hour, minute: minute);
        } else {
          scheduledTime2 = TimeOfDay(hour: hour, minute: minute);
        }
      });
    }
  }

  Future<void> saveScheduledTime(int notifNum, TimeOfDay time) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('scheduled_hour_$notifNum', time.hour);
    await prefs.setInt('scheduled_minute_$notifNum', time.minute);
  }

  Future<void> loadInterval(int notifNum) async {
    final prefs = await SharedPreferences.getInstance();
    int? saved = prefs.getInt('interval_minutes_$notifNum');
    if (saved != null) {
      setState(() {
        if (notifNum == 1) {
          intervalMinutes1 = saved;
        } else {
          intervalMinutes2 = saved;
        }
      });
    }
  }

  Future<void> saveInterval(int notifNum, int minutes) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('interval_minutes_$notifNum', minutes);
  }

  Future<void> loadNotificationType(int notifNum) async {
    final prefs = await SharedPreferences.getInstance();
    String? type = prefs.getString('notification_type_$notifNum');
    setState(() {
      if (notifNum == 1) {
        notificationType1 = type ?? 'notification';
      } else {
        notificationType2 = type ?? 'notification';
      }
    });
  }

  Future<void> saveNotificationType(int notifNum, String type) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('notification_id_$notifNum', notifNum == 1 ? notificationId1 : notificationId2);
    await prefs.setString('notification_type_$notifNum', type);
    // Also save with notification ID for alarm screen access
    int notifId = notifNum == 1 ? notificationId1 : notificationId2;
    await prefs.setString('notification_type_$notifId', type);
  }

  Future<void> pickTime(int notifNum) async {
    TimeOfDay initialTime = notifNum == 1 
        ? (scheduledTime1 ?? TimeOfDay.now())
        : (scheduledTime2 ?? TimeOfDay.now());

    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: initialTime,
    );

    if (picked != null) {
      setState(() {
        if (notifNum == 1) {
          scheduledTime1 = picked;
        } else {
          scheduledTime2 = picked;
        }
      });
      await saveScheduledTime(notifNum, picked);
    }
  }

  void startScheduledNotification(int notifNum) async {
    // Check notification permission
    bool isAllowed = await AwesomeNotifications().isNotificationAllowed();
    
    if (!isAllowed) {
      bool granted = await AwesomeNotifications()
          .requestPermissionToSendNotifications();
      if (!granted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Notification permission denied!')),
        );
        return;
      }
    }

    TimeOfDay? selectedTime = notifNum == 1 ? scheduledTime1 : scheduledTime2;
    int notifId = notifNum == 1 ? notificationId1 : notificationId2;
    int interval = notifNum == 1 ? intervalMinutes1 : intervalMinutes2;
    String type = notifNum == 1 ? notificationType1 : notificationType2;

    if (selectedTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please select a time for Reminder $notifNum first!')),
      );
      return;
    }

    // Calculate the scheduled DateTime
    final now = DateTime.now();
    DateTime scheduledDateTime = DateTime(
      now.year,
      now.month,
      now.day,
      selectedTime.hour,
      selectedTime.minute,
    );

    // If scheduled time is in the past today, schedule for tomorrow
    if (scheduledDateTime.isBefore(now)) {
      scheduledDateTime = scheduledDateTime.add(const Duration(days: 1));
    }

    // Create the notification with schedule
    await AwesomeNotifications().createNotification(
      content: NotificationContent(
        id: notifId,
        channelKey: type == 'alarm' ? 'alarm_channel' : 'reminder_channel',
        title: type == 'alarm' ? 'Alarm $notifNum' : 'Reminder $notifNum',
        body: '$interval minute(s) completed!',
        wakeUpScreen: type == 'alarm',
        fullScreenIntent: type == 'alarm',
        criticalAlert: type == 'alarm',
        category: type == 'alarm' ? NotificationCategory.Alarm : NotificationCategory.Reminder,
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
      schedule: NotificationCalendar(
        hour: selectedTime.hour,
        minute: selectedTime.minute,
        second: 0,
        repeats: true,
        allowWhileIdle: true,
      ),
    );

    setState(() {
      if (notifNum == 1) {
        isRunning1 = true;
      } else {
        isRunning2 = true;
      }
    });
    await saveNotificationStatus(notifNum, true);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '${type == 'alarm' ? 'Alarm' : 'Reminder'} $notifNum scheduled at ${selectedTime.format(context)}',
        ),
      ),
    );
  }

  void startRepeatingNotification(int notifNum) async {
    // Check notification permission
    bool isAllowed = await AwesomeNotifications().isNotificationAllowed();
    
    if (!isAllowed) {
      bool granted = await AwesomeNotifications()
          .requestPermissionToSendNotifications();
      if (!granted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Notification permission denied!')),
        );
        return;
      }
    }

    int notifId = notifNum == 1 ? notificationId1 : notificationId2;
    int interval = notifNum == 1 ? intervalMinutes1 : intervalMinutes2;
    String type = notifNum == 1 ? notificationType1 : notificationType2;

    // Create immediate repeating notification
    await AwesomeNotifications().createNotification(
      content: NotificationContent(
        id: notifId,
        channelKey: type == 'alarm' ? 'alarm_channel' : 'reminder_channel',
        title: type == 'alarm' ? 'Alarm $notifNum' : 'Reminder $notifNum',
        body: '$interval minute(s) completed!',
        wakeUpScreen: type == 'alarm',
        fullScreenIntent: type == 'alarm',
        criticalAlert: type == 'alarm',
        category: type == 'alarm' ? NotificationCategory.Alarm : NotificationCategory.Reminder,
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
        interval: Duration(minutes: interval),
        repeats: true,
      ),
    );

    setState(() {
      if (notifNum == 1) {
        isRunning1 = true;
      } else {
        isRunning2 = true;
      }
    });
    await saveNotificationStatus(notifNum, true);
  }

  void stopRepeatingNotification(int notifNum) async {
    int notifId = notifNum == 1 ? notificationId1 : notificationId2;
    await AwesomeNotifications().cancel(notifId);
    
    setState(() {
      if (notifNum == 1) {
        isRunning1 = false;
      } else {
        isRunning2 = false;
      }
    });
    await saveNotificationStatus(notifNum, false);
  }

  Widget buildNotificationCard(int notifNum) {
    bool isRunning = notifNum == 1 ? isRunning1 : isRunning2;
    String notificationResult = notifNum == 1 ? notificationResult1 : notificationResult2;
    TimeOfDay? scheduledTime = notifNum == 1 ? scheduledTime1 : scheduledTime2;
    int intervalMinutes = notifNum == 1 ? intervalMinutes1 : intervalMinutes2;
    String notificationType = notifNum == 1 ? notificationType1 : notificationType2;

    return Card(
      elevation: 4,
      margin: const EdgeInsets.symmetric(vertical: 10),
      child: Padding(
        padding: const EdgeInsets.all(15.0),
        child: Column(
          children: [
            // Header
            Text(
              'Reminder $notifNum',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.teal,
              ),
            ),
            const Divider(),
            const SizedBox(height: 10),

            // Type Selector
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                children: [
                  const Text(
                    'Type',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: RadioListTile<String>(
                          title: const Text('Notification'),
                          value: 'notification',
                          groupValue: notificationType,
                          onChanged: isRunning ? null : (value) {
                            setState(() {
                              if (notifNum == 1) {
                                notificationType1 = value!;
                              } else {
                                notificationType2 = value!;
                              }
                            });
                            saveNotificationType(notifNum, value!);
                          },
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                      Expanded(
                        child: RadioListTile<String>(
                          title: const Text('Alarm'),
                          value: 'alarm',
                          groupValue: notificationType,
                          onChanged: isRunning ? null : (value) {
                            setState(() {
                              if (notifNum == 1) {
                                notificationType1 = value!;
                              } else {
                                notificationType2 = value!;
                              }
                            });
                            saveNotificationType(notifNum, value!);
                          },
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),

            // Status Display
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isRunning ? Colors.green.shade100 : Colors.grey.shade200,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                isRunning ? "RUNNING" : "STOPPED",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: isRunning ? Colors.green.shade800 : Colors.grey.shade800,
                ),
              ),
            ),
            const SizedBox(height: 10),
            
            // Last Action Display
            Text(
              "Last Action: $notificationResult",
              style: const TextStyle(fontSize: 14, color: Colors.blue),
            ),
            const SizedBox(height: 15),

            // Interval Selector
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                children: [
                  const Text(
                    'Repeat Interval (minutes)',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.remove_circle_outline),
                        onPressed: isRunning ? null : () {
                          if (intervalMinutes > 1) {
                            setState(() {
                              if (notifNum == 1) {
                                intervalMinutes1--;
                              } else {
                                intervalMinutes2--;
                              }
                            });
                            saveInterval(notifNum, notifNum == 1 ? intervalMinutes1 : intervalMinutes2);
                          }
                        },
                      ),
                      Text(
                        '$intervalMinutes',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.add_circle_outline),
                        onPressed: isRunning ? null : () {
                          setState(() {
                            if (notifNum == 1) {
                              intervalMinutes1++;
                            } else {
                              intervalMinutes2++;
                            }
                          });
                          saveInterval(notifNum, notifNum == 1 ? intervalMinutes1 : intervalMinutes2);
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 15),

            // Time Picker
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.access_time, color: Colors.teal),
              title: const Text('Scheduled Time'),
              subtitle: Text(
                scheduledTime != null
                    ? scheduledTime.format(context)
                    : 'Not set',
              ),
              trailing: IconButton(
                icon: const Icon(Icons.edit),
                onPressed: isRunning ? null : () => pickTime(notifNum),
              ),
              onTap: isRunning ? null : () => pickTime(notifNum),
            ),
            const SizedBox(height: 15),

            // Buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: isRunning ? null : () => startScheduledNotification(notifNum),
                    icon: const Icon(Icons.schedule, size: 18),
                    label: const Text("Scheduled", style: TextStyle(fontSize: 12)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.teal,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: isRunning ? null : () => startRepeatingNotification(notifNum),
                    icon: const Icon(Icons.play_arrow, size: 18),
                    label: const Text("Immediate", style: TextStyle(fontSize: 12)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: isRunning ? () => stopRepeatingNotification(notifNum) : null,
                icon: const Icon(Icons.stop),
                label: const Text("Stop Reminder"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: HomePage.homeKey,
      appBar: AppBar(
        title: const Text('Dual Reminder Scheduler'),
        backgroundColor: Colors.teal,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(15.0),
          child: Column(
            children: [
              buildNotificationCard(1),
              buildNotificationCard(2),
            ],
          ),
        ),
      ),
    );
  }
}

// Alarm Screen that shows when alarm triggers
class AlarmScreen extends StatelessWidget {
  final int notificationId;

  const AlarmScreen({super.key, required this.notificationId});

  Future<void> handleAction(BuildContext context, String action) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('notification_result_$notificationId', '$action pressed');
    
    // DON'T cancel the notification - let it keep repeating
    // Only store the action value in SharedPreferences
    
    // Update the home page
    if (HomePage.homeKey.currentState != null) {
      HomePage.homeKey.currentState!.loadNotificationResults();
    }
    
    // Close the alarm screen
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.red.shade700,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(30.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Alarm Icon
              Icon(
                Icons.alarm,
                size: 120,
                color: Colors.white,
              ),
              const SizedBox(height: 30),
              
              // Alarm Title
              const Text(
                'ALARM!',
                style: TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 20),
              
              // Time Display
              Text(
                TimeOfDay.now().format(context),
                style: const TextStyle(
                  fontSize: 36,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 60),
              
              // OK Button
              SizedBox(
                width: double.infinity,
                height: 60,
                child: ElevatedButton(
                  onPressed: () => handleAction(context, 'OK'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  child: const Text(
                    'OK',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              
              // Cancel Button
              SizedBox(
                width: double.infinity,
                height: 60,
                child: ElevatedButton(
                  onPressed: () => handleAction(context, 'Cancel'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.red.shade700,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  child: const Text(
                    'CANCEL',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}