import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:medicine_app/controller/database.dart';
import 'package:medicine_app/controller/notifiction.dart';
import 'package:medicine_app/model/medicine_model.dart';
import 'package:medicine_app/widgets/snackbar.dart';
import 'package:timezone/timezone.dart' as tz;

class AddMedicineController extends GetxController {

  /// Days list
  final List<String> days = [
    "Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"
  ];

  RxList<MedicineModel> data = <MedicineModel>[].obs;

  /// Edit mode
  RxBool isEdit = false.obs;
  int? editId;

  /// Selected days
  final RxSet<String> selectedDays = <String>{}.obs;

  /// Selected time
  final Rx<TimeOfDay?> selectedTime = Rx<TimeOfDay?>(null);

  /// Text controllers
  final TextEditingController timeController = TextEditingController();
  final TextEditingController medicineNameController = TextEditingController();
  final TextEditingController doseController = TextEditingController();

  /// Toggle day selection
  void toggleDay(String day) {
    if (selectedDays.contains(day)) {
      selectedDays.remove(day);
    } else {
      selectedDays.add(day);
    }
  }

  /// Load data from DB
  Future<void> fetchMedicines() async {
    final medicine = await DatabaseHelper.instance.getMedicineData();
    data.assignAll(medicine);
  }

  /// Pick time
  Future<void> pickTime(BuildContext context) async {
    TimeOfDay? time = await showTimePicker(
      context: context,
      initialTime: selectedTime.value ?? TimeOfDay.now(),
    );

    if (time != null) {
      selectedTime.value = time;
      timeController.text = formatTimeWithAmPm(time);
    }
  }

  /// Format time
  String formatTimeWithAmPm(TimeOfDay time) {
    final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = time.period == DayPeriod.am ? 'AM' : 'PM';
    return '$hour:$minute $period';
  }

  /// SET DATA FOR EDIT
  void setEditData(MedicineModel medicine) {
    isEdit.value = true;
    editId = medicine.id;

    medicineNameController.text = medicine.medicineName;
    doseController.text = medicine.dose;
    timeController.text = formatTimeWithAmPm(medicine.time);
    selectedTime.value = medicine.time; 
    
    // Restore days
    selectedDays.clear();
    selectedDays.addAll(medicine.repeatDays);
  }

  /// 🔔 Schedule notifications for all selected days
/// 🔔 Schedule notifications for all selected days
/// 🔔 Schedule notifications for all selected days
Future<void> _scheduleNotifications(int medicineId) async {
  final time = selectedTime.value!;
  final medicineName = medicineNameController.text;
  final dose = doseController.text;

  print("🔔 Starting to schedule notifications for medicine ID: $medicineId");
  print("   Medicine: $medicineName");
  print("   Dose: $dose");
  print("   Time: ${time.hour}:${time.minute}");

  // Map day names to weekday numbers (1 = Monday, 7 = Sunday)
  final dayMap = {
    "Mon": DateTime.monday,
    "Tue": DateTime.tuesday,
    "Wed": DateTime.wednesday,
    "Thu": DateTime.thursday,
    "Fri": DateTime.friday,
    "Sat": DateTime.saturday,
    "Sun": DateTime.sunday,
  };

  final now = tz.TZDateTime.now(tz.local);
  print("   Current LOCAL time: $now");
  print("   Current weekday: ${now.weekday}");

  // Schedule notification for each selected day
  for (int i = 0; i < selectedDays.length; i++) {
    final dayName = selectedDays.elementAt(i);
    final weekday = dayMap[dayName]!;

    // Create notification ID (unique for each day)
    final notificationId = medicineId * 10 + i;

    // Use the helper method to get the next occurrence
    final scheduledDate = _nextInstanceOfWeekday(weekday, time);

    print("📆 Scheduling for $dayName (weekday: $weekday)");
    print("   Notification ID: $notificationId");
    print("   Will trigger at: $scheduledDate");
    print("   That's ${scheduledDate.difference(now).inMinutes} minutes from now");

    try {
      await NotificationService.scheduleMedicineNotification(
        id: notificationId,
        title: "Medicine Reminder 💊",
        body: "Time to take $medicineName - $dose",
        scheduledDate: scheduledDate,
      );
      print("   ✅ Successfully scheduled!");
    } catch (e) {
      print("   ❌ Error scheduling: $e");
    }
  }
}

  /// Helper: Get next occurrence of a specific weekday at a specific time
 /// Helper: Get next occurrence of a specific weekday at a specific time
tz.TZDateTime _nextInstanceOfWeekday(int weekday, TimeOfDay time) {
  // Get current time in LOCAL timezone
  final tz.TZDateTime now = tz.TZDateTime.now(tz.local);
  
  print("   Current LOCAL time: $now");
  print("   Current weekday: ${now.weekday} (1=Mon, 7=Sun)");
  print("   Target weekday: $weekday");
  print("   Target time: ${time.hour}:${time.minute}");
  
  // Create scheduled time for TODAY at the specified time
  tz.TZDateTime scheduledDate = tz.TZDateTime(
    tz.local,
    now.year,
    now.month,
    now.day,
    time.hour,
    time.minute,
    0,
    0,
  );

  print("   Initial scheduled date (today): $scheduledDate");

  // If the scheduled time today has already passed, start from tomorrow
  if (scheduledDate.isBefore(now)) {
    scheduledDate = scheduledDate.add(const Duration(days: 1));
    print("   Time already passed today, moved to tomorrow: $scheduledDate");
  }

  // Now find the next occurrence of the target weekday
  int daysToAdd = 0;
  while (scheduledDate.weekday != weekday) {
    scheduledDate = scheduledDate.add(const Duration(days: 1));
    daysToAdd++;
    
    // Safety check
    if (daysToAdd > 7) {
      print("   ERROR: Infinite loop detected!");
      break;
    }
  }

  print("   Days added: $daysToAdd");
  print("   Final scheduled date: $scheduledDate");
  print("   Final weekday: ${scheduledDate.weekday}");
  
  return scheduledDate;
}
  /// 💾 Save Medicine
  Future<void> saveMedicine() async {
    if (!isValid()) {
      AppSnackBar.error("Please fill all fields");
      return;
    }

    final medicine = MedicineModel(
      id: isEdit.value ? editId! : null,
      medicineName: medicineNameController.text,
      dose: doseController.text.trim(),
      time: selectedTime.value!,
      repeatDays: selectedDays.toList(),
      createdAt: DateTime.now()
    );

    int medicineId;

    if (isEdit.value) {
      // UPDATE
      medicineId = editId!;
      await DatabaseHelper.instance.updateMedicine(medicine);
      
      // Cancel old notifications
      await NotificationService.cancelMedicineNotifications(medicineId);
      
      AppSnackBar.success("Medicine updated");
    } else {
      // INSERT
      medicineId = await DatabaseHelper.instance.insertData(medicine);
      AppSnackBar.success("Medicine added");
    }

    // 🔥 DEBUG: Print medicine ID
    print("🆔 Medicine ID: $medicineId");
    print("⏰ Time: ${selectedTime.value!.hour}:${selectedTime.value!.minute}");
    print("📅 Days: ${selectedDays.toList()}");

    // Schedule new notifications
    await _scheduleNotifications(medicineId);

    // 🔥 DEBUG: Check pending notifications
    final pending = await NotificationService.getPending();
    print("📋 Total pending notifications: ${pending.length}");
    for (var notif in pending) {
      print("   ID: ${notif.id}, Title: ${notif.title}");
    }

    await fetchMedicines();
    clearController();
    
  }

  /// Clear for Add
  void clearController() {
    isEdit.value = false;
    editId = null;

    medicineNameController.clear();
    doseController.clear();
    timeController.clear();

    selectedDays.clear();
    selectedTime.value = null;
  }

  /// Validation
  bool isValid() {
    return medicineNameController.text.isNotEmpty &&
        doseController.text.isNotEmpty &&
        selectedTime.value != null &&
        selectedDays.isNotEmpty;
  }

  /// 🗑️ Delete Medicine (with notification cleanup)
  Future<void> deleteMedicine(int id) async {
    await DatabaseHelper.instance.deleteMedicine(id);
    await NotificationService.cancelMedicineNotifications(id);
    await fetchMedicines();
    AppSnackBar.success("Medicine deleted");
  }

  @override
  void onInit() {
    fetchMedicines();
    super.onInit();
  }

  @override
  void onClose() {
    medicineNameController.dispose();
    doseController.dispose();
    timeController.dispose();
    super.onClose();
  }
}