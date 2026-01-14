import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:medicine_app/controller/add_medicine_controller.dart';
import 'package:medicine_app/controller/database.dart';
import 'package:medicine_app/model/medicine_model.dart';
import 'package:medicine_app/theme/colors.dart';
import 'package:medicine_app/theme/test_style.dart';
import 'package:medicine_app/widgets/snackbar.dart';

class EditScreen extends StatefulWidget {
  const EditScreen({super.key});

  @override
  State<EditScreen> createState() => _EditScreenState();
}

class _EditScreenState extends State<EditScreen> {

  
  AddMedicineController controller=Get.find<AddMedicineController>();
  @override
  Widget build(BuildContext context) {
    return  Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: AppColors.primaryTeal,
        title: Row(
          children: [
            IconButton(
              onPressed: () => Get.back(),
              icon: Icon(Icons.arrow_back, color: AppColors.white),
            ),
            Text("Edit Medicine", style: AppTextStyles.headingLarge),
          ],
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(20.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// Medicine Name
              Text("Medicine Name", style: AppTextStyles.bodyPrimary),
              SizedBox(height: 10.h),
              TextField(
                controller: controller.medicineNameController,
                decoration: buildInputDecoration("Medicine Name"),
              ),

              SizedBox(height: 10.h),

              /// Dose
              Text("Dose", style: AppTextStyles.bodyPrimary),
              SizedBox(height: 10.h),
              TextField(
                controller: controller.doseController,
                decoration: buildInputDecoration("Tablet(s)"),
              ),

              SizedBox(height: 10.h),

              /// Time
              Text("Time", style: AppTextStyles.bodyPrimary),
              SizedBox(height: 10.h),
              TextField(
                controller: controller.timeController,
                readOnly: true,
                decoration: buildInputDecoration(
                  "ex. 9:00 AM",
                  suffixIcon: IconButton(
                    icon: Icon(Icons.access_time, color: AppColors.lightTeal),
                    onPressed: () => controller.pickTime(context),
                  ),
                ),
              ),

              SizedBox(height: 10.h),

              /// Days Selection
              Obx(
                () => Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children:
                      controller.days.map((day) {
                        final isSelected = controller.selectedDays.contains(
                          day,
                        );

                        return ChoiceChip(
                          label: Text(day),
                          selected: isSelected,
                          selectedColor: AppColors.lightTeal,
                          onSelected: (_) => controller.toggleDay(day),
                          labelStyle: TextStyle(
                            color: isSelected ? Colors.white : Colors.black,
                          ),
                        );
                      }).toList(),
                ),
              ),

              SizedBox(height: 20.h),

              /// Save Button
              SizedBox(
                width: double.infinity,
                height: 50.h,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.accentOrange,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15.r),
                    ),
                  ),
                  onPressed: () {
                    controller.saveMedicine();
                    Get.back();
                  },
                  child: Text("Save", style: AppTextStyles.buttonText),
                ),
              ),
            ],
          ),
        ),
      ),
    ); 
  }
  InputDecoration buildInputDecoration(String hint, {Widget? suffixIcon}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: AppTextStyles.bodySecondary,
      filled: true,
      fillColor: AppColors.white,
      suffixIcon: suffixIcon,
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15.r),
        borderSide: BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15.r),
        borderSide: BorderSide(color: AppColors.border),
      ),
    );
  }

 
}