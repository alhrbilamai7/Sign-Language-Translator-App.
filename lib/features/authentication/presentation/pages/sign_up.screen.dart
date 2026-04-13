//t2 استيراد الحزم الأساسية
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../../../Data/Model/User/gender.dart';
import '../../../../core/Services/Auth/auth.service.dart';
import '../../../../core/Services/Auth/models/auth.model.dart';
import '../../../../core/Services/Auth/src/Providers/auth_provider.dart';
import '../../../../core/utils/SnackBar/snackbar.helper.dart';
import '../../../../core/widgets/primary_button.dart';

//t2 استيراد التبعيات
//t3 الخدمات
//t3 النماذج
//t1 التصدير
class SignUpScreen extends StatefulWidget {
  //القسم - معطيات الودجت
  //!SECTION
  //
  const SignUpScreen({
    Key? key,
  }) : super(
    key: key,
  );

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  //
  //القسم - المتغيرات الحالة
  //t2 --المتحكمات
  final TextEditingController _fNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _ageController = TextEditingController();

  bool hasMinLength = false;
  bool hasUpperCase = false;
  bool hasLowerCase = false;
  bool hasNumber = false;
  bool hasSpecialChar = false;
  Gender? selectedGender;

  //t2 --المتحكمات
  //
  //t2 --الحالة
  //t2 --الحالة
  //
  //t2 --الثوابت
  final _formKey = GlobalKey<FormState>();

  //t2 --الثوابت
  //!SECTION
  //القسم - دوال غير متغيرة
  //!SECTION

  //القسم - ردود الأفعال
  //!SECTION

  @override
  Widget build(BuildContext context) {
    //القسم - إعداد البناء
    //t2 -القيم
    // double w = MediaQuery.of(context).size.width;
    // double h = MediaQuery.of(context).size.height;
    //t2 -القيم
    //
    //t2 -الودجات
    //t2 -الودجات
    //!SECTION

    //القسم - النتيجة
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            'إنشاء حساب',
          ),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'معلومات الحساب',
                  style: TextStyle(
                    fontSize: 16,
                    fontFamily: 'Roboto',
                    fontWeight: FontWeight.w500,
                    letterSpacing: 0.15,
                  ),
                ),
                const SizedBox(
                  height: 16,
                ),
                TextFormField(
                  controller: _emailController,
                  decoration: const InputDecoration(
                    hintText: "example@example.com",
                    labelText: "البريد الإلكتروني",
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'يرجى إدخال البريد الإلكتروني';
                    }
                    final emailRegex = RegExp(r'^[^@]+@[^@]+\.[^@]+');
                    if (!emailRegex.hasMatch(value)) {
                      return 'يرجى إدخال بريد إلكتروني صالح';
                    }
                    return null;
                  },
                  keyboardType: TextInputType.emailAddress,
                ),
                const SizedBox(
                  height: 16,
                ),
                TextFormField(
                  controller: _passwordController,
                  obscureText: true,
                  decoration: const InputDecoration(
                    hintText: "كلمة المرور",
                    labelText: "كلمة المرور",
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (value) {
                    setState(() {
                      hasMinLength = value.length >= 8;
                      hasUpperCase = RegExp(r'[A-Z]').hasMatch(value);
                      hasLowerCase = RegExp(r'[a-z]').hasMatch(value);
                      hasNumber = RegExp(r'[0-9]').hasMatch(value);
                      hasSpecialChar =
                          RegExp(r'[!@#$%^&*(),.?":{}|<>]').hasMatch(value);
                    });
                  },
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'لا يمكن أن تكون كلمة المرور فارغة';
                    } else if (!hasMinLength) {
                      return 'يجب أن تكون كلمة المرور على الأقل 8 أحرف';
                    } else if (!hasUpperCase) {
                      return 'يجب أن تحتوي كلمة المرور على حرف كبير واحد على الأقل';
                    } else if (!hasLowerCase) {
                      return 'يجب أن تحتوي كلمة المرور على حرف صغير واحد على الأقل';
                    } else if (!hasNumber) {
                      return 'يجب أن تحتوي كلمة المرور على رقم واحد على الأقل';
                    } else if (!hasSpecialChar) {
                      return 'يجب أن تحتوي كلمة المرور على رمز خاص واحد على الأقل';
                    }
                    return null;
                  },
                ),
                const SizedBox(
                  height: 16,
                ),
                const Text(
                  'المعلومات الشخصية',
                  style: TextStyle(
                    fontSize: 16,
                    fontFamily: 'Roboto',
                    fontWeight: FontWeight.w500,
                    letterSpacing: 0.15,
                  ),
                ),
                const SizedBox(
                  height: 16,
                ),
                TextFormField(
                  controller: _fNameController,
                  decoration: const InputDecoration(
                    hintText: "الاسم",
                    labelText: "الاسم",
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'لا يمكن أن يكون الاسم فارغًا';
                    } else if (value.length < 3) {
                      return 'يجب أن يكون الاسم على الأقل 3 أحرف';
                    }
                    return null;
                  },
                ),
                const SizedBox(
                  height: 16,
                ),
                TextFormField(
                  controller: _ageController,
                  decoration: const InputDecoration(
                    hintText: "العمر",
                    labelText: "العمر",
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'لا يمكن أن يكون العمر فارغًا';
                    }
                    final age = int.tryParse(value);
                    if (age == null) {
                      return 'يجب إدخال رقم صحيح';
                    }
                    if (age < 1) {
                      return 'يجب أن يكون العمر أكبر من 0';
                    }
                    return null;
                  },
                ),
                const SizedBox(
                  height: 16,
                ),
                DropdownButtonFormField<Gender>(
                  value: selectedGender,
                  decoration: const InputDecoration(
                    labelText: "اختر الجنس",
                    border: OutlineInputBorder(),
                  ),
                  items: Gender.values.map((Gender gender) {
                    return DropdownMenuItem<Gender>(
                      value: gender,
                      child: Text(gender.name),
                    );
                  }).toList(),
                  onChanged: (Gender? newGender) {
                    setState(() {
                      selectedGender = newGender!;
                    });
                  },
                ),
              ],
            ),
          ),
        ),
        bottomNavigationBar: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: double.infinity,
                child: PrimaryButton(
                  onPressed: () async {
                    if (_formKey.currentState!.validate()) {
                      AuthService authService = AuthService(
                        authProvider: FirebaseAuthProvider(
                          firebaseAuth: FirebaseAuth.instance,
                        ),
                      );

                      AuthModel? authModel = await authService.signUp(
                        _emailController.text.trim(),
                        _passwordController.text,
                      );

                      if (authModel != null) {
                        SnackbarHelper.showTemplated(context,
                            title: 'تم إنشاء الحساب بنجاح');
                      } else {
                        SnackbarHelper.showError(context,
                            title: 'فشل في إنشاء الحساب');
                      }
                    }
                  },
                  title: "إنشاء حساب",
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
