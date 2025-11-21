import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/validators.dart';
import '../../domain/entities/user_entity.dart';
import '../providers/user_data_providers.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/custom_date_field.dart';
import '../widgets/custom_dropdown.dart';

class UserDataCollectionPage extends HookConsumerWidget {
  const UserDataCollectionPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final formKey = useMemoized(() => GlobalKey<FormState>());
    final nameController = useTextEditingController();
    final heightController = useTextEditingController();
    final weightController = useTextEditingController();
    
    final selectedDate = useState<DateTime?>(null);
    final selectedGender = useState<String?>(null);
    final selectedRole = useState<String?>(null);

    final saveState = ref.watch(userDataStateProvider);

    ref.listen(userDataStateProvider, (previous, next) {
      next.whenOrNull(
        data: (id) {
          if (id != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Container(
                  padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFF00C9FF), Color(0xFF92FE9D)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16.r),
                    boxShadow: [
                      BoxShadow(
                        color: Color(0xFF00C9FF).withOpacity(0.3),
                        blurRadius: 20,
                        offset: Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: EdgeInsets.all(8.w),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.check_circle, color: Colors.white, size: 20.sp),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Text(
                          'Profile saved successfully!',
                          style: TextStyle(
                            fontSize: 14.sp, 
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                backgroundColor: Colors.transparent,
                behavior: SnackBarBehavior.floating,
                margin: EdgeInsets.all(16.w),
                elevation: 0,
                duration: Duration(seconds: 2),
                padding: EdgeInsets.zero,
              ),
            );
            // Reset form
            formKey.currentState?.reset();
            nameController.clear();
            heightController.clear();
            weightController.clear();
            selectedDate.value = null;
            selectedGender.value = null;
            selectedRole.value = null;
            ref.read(userDataStateProvider.notifier).reset();
          }
        },
        error: (error, stack) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Container(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFFFF512F), Color(0xFFDD2476)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16.r),
                  boxShadow: [
                    BoxShadow(
                      color: Color(0xFFFF512F).withOpacity(0.3),
                      blurRadius: 20,
                      offset: Offset(0, 8),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(8.w),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.error_outline, color: Colors.white, size: 20.sp),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: Text(
                        'Error: $error',
                        style: TextStyle(
                          fontSize: 14.sp, 
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              backgroundColor: Colors.transparent,
              behavior: SnackBarBehavior.floating,
              margin: EdgeInsets.all(16.w),
              elevation: 0,
              padding: EdgeInsets.zero,
            ),
          );
        },
      );
    });

    Future<void> selectDate() async {
      final picked = await showDatePicker(
        context: context,
        initialDate: DateTime(2000),
        firstDate: DateTime(1900),
        lastDate: DateTime.now(),
        builder: (context, child) {
          return Theme(
            data: Theme.of(context).copyWith(
              colorScheme: ColorScheme.light(
                primary: Color(0xFF667EEA),
                onPrimary: Colors.white,
                surface: AppColors.cardBackground,
                onSurface: AppColors.textPrimary,
              ),
            ),
            child: child!,
          );
        },
      );
      if (picked != null) {
        selectedDate.value = picked;
      }
    }

    void handleSave() {
      if (formKey.currentState?.validate() ?? false) {
        final user = UserEntity(
          name: nameController.text.trim(),
          dateOfBirth: selectedDate.value!,
          gender: selectedGender.value!,
          height: double.parse(heightController.text),
          weight: double.parse(weightController.text),
          primaryRole: selectedRole.value!,
        );
        ref.read(userDataStateProvider.notifier).saveUserData(user);
      }
    }

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFF5F7FA),
              Color(0xFFE8EAF6),
              Color(0xFFF3E7E9),
            ],
            stops: [0.0, 0.5, 1.0],
          ),
        ),
        child: CustomScrollView(
          slivers: [
           
            SliverToBoxAdapter(
              child: SafeArea(
                child: Padding(
                  padding: EdgeInsets.all(20.w),
                  child: Form(
                    key: formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Personal Details Section
                        _buildSectionCard(
                          title: 'Personal Details',
                          icon: Icons.person_outline,
                          gradientColors: [Color(0xFF667EEA), Color(0xFF764BA2)],
                          children: [
                            CustomTextField(
                              controller: nameController,
                              label: 'Full Name',
                              hint: 'Enter your full name',
                              icon: Icons.badge_outlined,
                              validator: Validators.validateName,
                            ),
                            SizedBox(height: 16.h),
                            CustomDateField(
                              label: 'Date of Birth',
                              hint: selectedDate.value == null
                                  ? 'Select your date of birth'
                                  : '${DateFormat('MMM dd, yyyy').format(selectedDate.value!)} • ${Validators.calculateAge(selectedDate.value!)} years',
                              icon: Icons.cake_outlined,
                              onTap: selectDate,
                              validator: (_) => Validators.validateDateOfBirth(selectedDate.value),
                            ),
                            SizedBox(height: 16.h),
                            CustomDropdown(
                              label: 'Gender',
                              hint: 'Select your gender',
                              icon: Icons.wc_outlined,
                              value: selectedGender.value,
                              items: ['Male', 'Female', 'Other'],
                              onChanged: (value) => selectedGender.value = value,
                              validator: Validators.validateGender,
                            ),
                          ],
                        ),
                        SizedBox(height: 20.h),
                
                        // Physical Information Section
                        _buildSectionCard(
                          title: 'Physical Information',
                          icon: Icons.accessibility_new,
                          gradientColors: [Color(0xFFFF6B9D), Color(0xFFFFC371)],
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: CustomTextField(
                                    controller: heightController,
                                    label: 'Height',
                                    hint: 'cm',
                                    icon: Icons.height_outlined,
                                    keyboardType: TextInputType.numberWithOptions(decimal: true),
                                    validator: Validators.validateHeight,
                                  ),
                                ),
                                SizedBox(width: 16.w),
                                Expanded(
                                  child: CustomTextField(
                                    controller: weightController,
                                    label: 'Weight',
                                    hint: 'kg',
                                    icon: Icons.monitor_weight_outlined,
                                    keyboardType: TextInputType.numberWithOptions(decimal: true),
                                    validator: Validators.validateWeight,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        SizedBox(height: 20.h),
                
                        // Professional Information Section
                        _buildSectionCard(
                          title: 'Professional Details',
                          icon: Icons.work_outline,
                          gradientColors: [Color(0xFF00C9FF), Color(0xFF92FE9D)],
                          children: [
                            CustomDropdown(
                              label: 'Primary Role',
                              hint: 'Select your primary role',
                              icon: Icons.business_center_outlined,
                              value: selectedRole.value,
                              items: ['Student', 'Working Professional', 'Other'],
                              onChanged: (value) => selectedRole.value = value,
                              validator: Validators.validatePrimaryRole,
                            ),
                          ],
                        ),
                        SizedBox(height: 32.h),
                
                        // Save Button with stunning gradient
                        Container(
                          width: double.infinity,
                          height: 60.h,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                Color(0xFF667EEA),
                                Color(0xFF764BA2),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(18.r),
                            boxShadow: [
                              BoxShadow(
                                color: Color(0xFF667EEA).withOpacity(0.4),
                                blurRadius: 20,
                                offset: Offset(0, 10),
                                spreadRadius: 0,
                              ),
                            ],
                          ),
                          child: ElevatedButton(
                            onPressed: saveState.isLoading ? null : handleSave,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              shadowColor: Colors.transparent,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(18.r),
                              ),
                            ),
                            child: saveState.isLoading
                                ? SizedBox(
                                    height: 24.h,
                                    width: 24.w,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 3,
                                    ),
                                  )
                                : Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.check_circle_outline, color: Colors.white, size: 22.sp),
                                      SizedBox(width: 10.w),
                                      Text(
                                        'Save Profile',
                                        style: TextStyle(
                                          fontSize: 17.sp,
                                          fontWeight: FontWeight.w700,
                                          color: Colors.white,
                                          letterSpacing: 0.5,
                                        ),
                                      ),
                                    ],
                                  ),
                          ),
                        ),
                        SizedBox(height: 20.h),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionCard({
    required String title,
    required IconData icon,
    required List<Color> gradientColors,
    required List<Widget> children,
  }) {
    return Container(
      padding: EdgeInsets.all(24.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24.r),
        boxShadow: [
          BoxShadow(
            color: gradientColors[0].withOpacity(0.15),
            blurRadius: 20,
            offset: Offset(0, 8),
            spreadRadius: 0,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(12.w),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: gradientColors,
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(14.r),
                  boxShadow: [
                    BoxShadow(
                      color: gradientColors[0].withOpacity(0.3),
                      blurRadius: 12,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Icon(
                  icon,
                  color: Colors.white,
                  size: 22.sp,
                ),
              ),
              SizedBox(width: 14.w),
              Text(
                title,
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF2D3748),
                  letterSpacing: -0.3,
                ),
              ),
            ],
          ),
          SizedBox(height: 24.h),
          ...children,
        ],
      ),
    );
  }
}