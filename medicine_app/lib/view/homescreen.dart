import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:medicine_app/controller/add_medicine_controller.dart';
import 'package:medicine_app/theme/colors.dart';
import 'package:medicine_app/theme/test_style.dart';
import 'package:medicine_app/view/add-medicine.dart';
import 'package:medicine_app/view/edit_screen.dart';
import 'package:medicine_app/view/test.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final AddMedicineController controller = Get.put(AddMedicineController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: AppColors.primaryTeal,
        title: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10.r),
              child: Image.asset(
                "assets/images/medicinne_logo.jpg",
                height: 32.h,
                width: 32.w,
                fit: BoxFit.fill,
              ),
            ),
            SizedBox(width: 12.w),
            Text("Medicine Remainder", style: AppTextStyles.headingLarge),
          ],
        ),
        actions: [Icon(Icons.notifications, color: AppColors.white)],
        actionsPadding: EdgeInsets.only(right: 15.w),
      ),
      body: Obx(() {
        if (controller.data.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.medication, size: 80.sp, color: Colors.grey),
                SizedBox(height: 20.h),
                Text(
                  "No medicines added yet",
                  style: TextStyle(fontSize: 18.sp, color: Colors.grey),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          itemCount: controller.data.length,
          itemBuilder: (BuildContext context, int listIndex) {
            return card(listIndex);
          },
        );
      }),
      floatingActionButton: Column(
  mainAxisAlignment: MainAxisAlignment.end,
  children: [
    // Test button (remove after testing)
    FloatingActionButton(
      heroTag: "test",
      mini: true,
      onPressed: () {
        Get.to(() => const TestNotificationScreen());
      },
      backgroundColor: Colors.red,
      child: const Icon(Icons.bug_report, color: Colors.white, size: 20),
    ),
    const SizedBox(height: 10),
    // Add medicine button
    FloatingActionButton(
      heroTag: "add",
      onPressed: () {
        controller.clearController();
        Get.to(() => const AddMedicineScreen());
      },
      backgroundColor: AppColors.accentOrange,
      child: Icon(Icons.add, color: AppColors.white, size: 30.sp),
    ),
  ],
),
    );
  }

  Widget card(int index) {
    final med = controller.data[index];

    return SizedBox(
      child: Card(
        color: AppColors.cardBg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20.r),
        ),
        margin: EdgeInsets.symmetric(vertical: 8.h, horizontal: 20.w),
        child: Padding(
          padding: EdgeInsets.all(12.w),
          child: Row(
            children: [
              /// LEFT SIDE: Medicine Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Medicine Name
                    Text(
                      med.medicineName,
                      style: AppTextStyles.bodyPrimary,
                    ),
                    SizedBox(height: 4.h),

                    // Dose
                    Text(
                      "Dose: ${med.dose}",
                      style: AppTextStyles.bodySecondary,
                    ),
                    SizedBox(height: 6.h),

                    // Repeat Days Badges
                    Wrap(
                      spacing: 6.w,
                      runSpacing: 4.h,
                      children: med.repeatDays.map((day) {
                        return Container(
                          padding: EdgeInsets.symmetric(
                              vertical: 2.h, horizontal: 6.w),
                          decoration: BoxDecoration(
                            color: AppColors.lightTeal.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(6.r),
                          ),
                          child: Text(
                            day,
                            style: TextStyle(
                                fontSize: 12.sp, color: AppColors.primaryTeal),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),

              /// RIGHT SIDE: Time + Actions
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  // Time
                  Row(
                    children: [
                      Icon(Icons.access_time,
                          color: AppColors.lightTeal, size: 18.sp),
                      SizedBox(width: 4.w),
                      Text(
                        controller.formatTimeWithAmPm(med.time),
                        style: AppTextStyles.bodySecondary,
                      ),
                    ],
                  ),
                  SizedBox(height: 8.h),

                  // Edit Icon
                  GestureDetector(
                    onTap: () {
                      controller.setEditData(med);
                      Get.to(() => const EditScreen());
                    },
                    child: Icon(Icons.edit, color: AppColors.lightTeal),
                  ),
                  SizedBox(height: 8.h),

                  // Delete Icon with confirmation
                  GestureDetector(
                    onTap: () async {
                      bool? confirm = await showDialog(
                        context: context,
                        builder: (_) => AlertDialog(
                          title: const Text("Delete Medicine?"),
                          content: Text(
                              "Are you sure you want to delete ${med.medicineName}?"),
                          actions: [
                            TextButton(
                                onPressed: () => Navigator.pop(context, false),
                                child: const Text("Cancel")),
                            TextButton(
                                onPressed: () => Navigator.pop(context, true),
                                child: const Text("Delete",
                                    style: TextStyle(color: Colors.red))),
                          ],
                        ),
                      );

                      if (confirm == true && med.id != null) {
                        // Use controller's deleteMedicine method
                        await controller.deleteMedicine(med.id!);
                      }
                    },
                    child: Icon(Icons.delete, color: Colors.red),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}