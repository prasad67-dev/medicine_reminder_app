import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:medicine_app/controller/notifiction.dart';
import 'package:timezone/timezone.dart' as tz;

class TestNotificationScreen extends StatelessWidget {
  const TestNotificationScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Notification Test"),
        backgroundColor: Colors.teal,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header
            const Text(
              "Test Notifications",
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),

            // Test 1: Instant Notification
            _buildTestButton(
              title: "1. Instant Notification",
              description: "Shows immediately",
              color: Colors.green,
              onPressed: () async {
                print("🧪 TEST 1: Instant notification");
                await NotificationService.showNow(
                  id: 1,
                  title: "✅ Success!",
                  body: "Instant notification is working!",
                );
                print("✅ Sent instant notification");
                
                Get.snackbar(
                  "Success",
                  "Check your notification tray!",
                  backgroundColor: Colors.green,
                  colorText: Colors.white,
                );
              },
            ),

            const SizedBox(height: 15),

            // Test 2: 1-Minute Alarm
            _buildTestButton(
              title: "2. Set 1-Minute Alarm",
              description: "Will ring in 1 minute",
              color: Colors.blue,
              onPressed: () async {
                print("🧪 TEST 2: 1-minute alarm");
                
                final now = tz.TZDateTime.now(tz.local);
                final alarmTime = now.add(const Duration(minutes: 1));
                
                print("Current time: ${_formatTime(now)}");
                print("Alarm time: ${_formatTime(alarmTime)}");
                
                await NotificationService.scheduleOneTime(
                  id: 2,
                  title: "⏰ 1-Minute Test Alarm",
                  body: "This alarm was set 1 minute ago!",
                  scheduledDate: alarmTime,
                );
                
                print("✅ 1-minute alarm scheduled");
                
                // Check if scheduled
                final pending = await NotificationService.getPending();
                print("Pending count: ${pending.length}");
                
                Get.snackbar(
                  "Alarm Set!",
                  "Will ring at ${_formatTime(alarmTime)}",
                  backgroundColor: Colors.blue,
                  colorText: Colors.white,
                  duration: const Duration(seconds: 5),
                );
              },
            ),

            const SizedBox(height: 15),

            // Test 3: 30-Second Alarm
            _buildTestButton(
              title: "3. Set 30-Second Alarm",
              description: "Quick test - 30 seconds",
              color: Colors.orange,
              onPressed: () async {
                print("🧪 TEST 3: 30-second alarm");
                
                final now = tz.TZDateTime.now(tz.local);
                final alarmTime = now.add(const Duration(seconds: 30));
                
                print("Current time: ${_formatTime(now)}");
                print("Alarm time: ${_formatTime(alarmTime)}");
                
                await NotificationService.scheduleOneTime(
                  id: 3,
                  title: "⏰ 30-Second Test",
                  body: "Quick test alarm!",
                  scheduledDate: alarmTime,
                );
                
                print("✅ 30-second alarm scheduled");
                
                Get.snackbar(
                  "Quick Alarm Set!",
                  "Will ring in 30 seconds",
                  backgroundColor: Colors.orange,
                  colorText: Colors.white,
                  duration: const Duration(seconds: 5),
                );
              },
            ),

            const SizedBox(height: 15),

            // Test 4: Check Pending
            _buildTestButton(
              title: "4. Check Pending Notifications",
              description: "View all scheduled notifications",
              color: Colors.purple,
              onPressed: () async {
                print("========== PENDING NOTIFICATIONS ==========");
                final pending = await NotificationService.getPending();
                
                print("Total pending: ${pending.length}");
                
                if (pending.isEmpty) {
                  print("No pending notifications");
                  Get.snackbar(
                    "No Pending",
                    "No notifications scheduled",
                    backgroundColor: Colors.grey,
                    colorText: Colors.white,
                  );
                } else {
                  for (var p in pending) {
                    print("─────────────────");
                    print("ID: ${p.id}");
                    print("Title: ${p.title}");
                    print("Body: ${p.body}");
                  }
                  print("==========================================");
                  
                  Get.snackbar(
                    "Pending Notifications",
                    "${pending.length} notifications scheduled (check console)",
                    backgroundColor: Colors.purple,
                    colorText: Colors.white,
                  );
                }
              },
            ),

            const SizedBox(height: 15),

            // Test 5: Debug Info
            _buildTestButton(
              title: "5. Show Debug Info",
              description: "Check timezone and time",
              color: Colors.teal,
              onPressed: () {
                print("========== DEBUG INFO ==========");
                final now = tz.TZDateTime.now(tz.local);
                print("Timezone: ${tz.local.name}");
                print("Current time: $now");
                print("Formatted: ${_formatTime(now)}");
                print("Hour: ${now.hour}, Minute: ${now.minute}, Second: ${now.second}");
                print("================================");
                
                Get.snackbar(
                  "Debug Info",
                  "Time: ${_formatTime(now)} (check console for details)",
                  backgroundColor: Colors.teal,
                  colorText: Colors.white,
                );
              },
            ),

            const SizedBox(height: 15),

            // Test 6: Cancel All
            _buildTestButton(
              title: "6. Cancel All Notifications",
              description: "Remove all scheduled notifications",
              color: Colors.red,
              onPressed: () async {
                print("🗑️ Cancelling all notifications...");
                await NotificationService.cancelAll();
                print("✅ All notifications cancelled");
                
                Get.snackbar(
                  "Cancelled",
                  "All notifications removed",
                  backgroundColor: Colors.red,
                  colorText: Colors.white,
                );
              },
            ),

            const SizedBox(height: 30),

            // Info Card
            
          ],
        ),
      ),
    );
  }

  Widget _buildTestButton({
    required String title,
    required String description,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        padding: const EdgeInsets.all(15),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            description,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.white70,
            ),
          ),
        ],
      ),
    );
  }

  String _formatTime(tz.TZDateTime time) {
    return "${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}:${time.second.toString().padLeft(2, '0')}";
  }
}