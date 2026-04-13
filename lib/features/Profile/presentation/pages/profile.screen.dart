import 'dart:ui' as ui; // Import dart:ui explicitly

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../Data/Model/User/user.model.dart';
import '../../../../Data/Repositories/user.repo.dart';
import '../../../../core/Services/Auth/auth.service.dart';
import '../../../../core/Services/Auth/src/Providers/auth_provider.dart';
import '../../../../core/utils/SnackBar/snackbar.helper.dart';
import '../../../authentication/presentation/pages/landing.screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  UserModel? appUser;
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _userNameController = TextEditingController();
  final TextEditingController _dobController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();

  bool isLoading = true;

  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    String? userId = AuthService(
      authProvider: FirebaseAuthProvider(firebaseAuth: FirebaseAuth.instance),
    ).getCurrentUserId();
    if (userId != null) {
      AppUserRepo().readSingle(userId).then((value) {
        setState(() {
          appUser = value;
          _nameController.text = "${appUser?.name}";
          _emailController.text = "${appUser?.email}";
          _userNameController.text = appUser!.userName;
          _dobController.text = appUser!.age.toString();
          _locationController.text = appUser!.location.toString();
          isLoading = false;
        });
      });
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now().subtract(const Duration(days: 365 * 20)),
      // Default to 20 years ago
      firstDate: DateTime(1900),
      // Minimum age limit
      lastDate: DateTime.now(), // Can't select future dates
    );

    if (pickedDate != null) {
      String formattedDate = DateFormat('yyyy-MM-dd').format(pickedDate);
      setState(() {
        _dobController.text = formattedDate;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Directionality(
      textDirection: ui.TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: colorScheme.primary,
          actions: [
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: ElevatedButton(
                style: ButtonStyle(
                  backgroundColor: WidgetStateProperty.all<Color>(
                      Theme.of(context).colorScheme.error),
                  foregroundColor: WidgetStateProperty.all<Color>(
                      Theme.of(context).colorScheme.onError),
                ),
                onPressed: () async {
                  await  AuthService(
                    authProvider: FirebaseAuthProvider(
                      firebaseAuth: FirebaseAuth.instance,
                    ),
                  ).signOut();
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute<void>(
                      builder: (BuildContext context) => const LandingScreen(),
                    ),
                        (route) => false,
                  );
                },
                child: Text("Sign Out"),
              ),
            ),
          ],
        ),
        backgroundColor: colorScheme.surface,
        body: isLoading
            ? Center(
          child: CircularProgressIndicator(),
        )
            : SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(context),
              Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  children: [
                    TextFormField(
                      controller: _nameController,
                      decoration: InputDecoration(
                        labelText: "الأسم",
                        labelStyle: textTheme.bodyMedium,
                        hintText: "الأسم",
                        hintStyle: textTheme.bodyLarge?.copyWith(
                            color:
                            colorScheme.onSurface.withOpacity(0.6)),
                        prefixIcon: Icon(Icons.person_outlined,
                            color: colorScheme.primary),
                        border: OutlineInputBorder(),
                      ),
                    ),
                    SizedBox(
                      height: 16,
                    ),
                    TextFormField(
                      controller: _emailController,
                      decoration: InputDecoration(
                        labelText: "البريد الألكتروني",
                        labelStyle: textTheme.bodyMedium,
                        hintText: "البريد الألكتروني",
                        hintStyle: textTheme.bodyLarge?.copyWith(
                            color:
                            colorScheme.onSurface.withOpacity(0.6)),
                        prefixIcon: Icon(Icons.email_outlined,
                            color: colorScheme.primary),
                        border: OutlineInputBorder(),
                      ),
                    ),
                    SizedBox(
                      height: 16,
                    ),
                    TextFormField(
                      controller: _dobController,
                      readOnly: true,
                      // Make the field read-only
                      decoration: const InputDecoration(
                        hintText: "تاريخ الميلاد",
                        labelText: "تاريخ الميلاد",
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.calendar_today_outlined),
                      ),
                      onTap: () => _selectDate(context),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'يرجى اختيار تاريخ الميلاد';
                        }
                        return null;
                      },
                    ),
                    SizedBox(
                      height: 16,
                    ),
                    TextFormField(
                      controller: _locationController,
                      decoration: InputDecoration(
                        labelText: "الموقع",
                        labelStyle: textTheme.bodyMedium,
                        hintText: "الموقع",
                        hintStyle: textTheme.bodyLarge?.copyWith(
                            color:
                            colorScheme.onSurface.withOpacity(0.6)),
                        prefixIcon: Icon(Icons.location_on_outlined,
                            color: colorScheme.primary),
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () async {
                          if (_formKey.currentState!.validate()) {
                            appUser?.name = _nameController.text;
                            appUser?.email = _emailController.text;

                            await AppUserRepo()
                                .updateSingle(appUser!.id, appUser!);
                            SnackbarHelper.showTemplated(
                              context,
                              title:
                              "Your profile has been successfully updated!",
                            );

                            Navigator.pop(context);
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: colorScheme.primary,
                          padding:
                          const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: Text(
                          'حفظ',
                          style: textTheme.labelLarge
                              ?.copyWith(color: colorScheme.onPrimary),
                        ),
                      ),
                    ),
                  ],
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      decoration: BoxDecoration(
        color: colorScheme.primary,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
      ),
      child: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            CircleAvatar(
              radius: 50,
              backgroundColor: Colors.white,
              child: Icon(
                Icons.person,
                size: 50,
                color: Color(
                  0xff858EA9,
                ),
              ),
            ),
            const SizedBox(height: 20),
            Center(
              child: Text(
                appUser?.name ?? "",
                style: textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: colorScheme.onPrimary,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Center(
              child: Text(
                appUser?.location ?? "",
                textAlign: TextAlign.center,
                style: textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
