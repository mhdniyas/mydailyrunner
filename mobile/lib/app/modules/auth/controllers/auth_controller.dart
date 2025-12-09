import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../data/services/auth_service.dart';

class AuthController extends GetxController {
  final mobileController = TextEditingController();
  final pinController = TextEditingController();
  final nameController = TextEditingController();
  final AuthService _authService = Get.find<AuthService>();

  final isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
  }

  @override
  void onReady() {
    super.onReady();
  }



  Future<void> login() async {
    if (mobileController.text.isEmpty || pinController.text.isEmpty) {
      Get.snackbar('Error', 'Please enter both mobile number and PIN');
      return;
    }

    isLoading.value = true;
    try {
      final data =
          await _authService.login(mobileController.text, pinController.text);
      final userName = (data['user']?['name'] ?? '').toString();
      Get.snackbar('Success', 'Welcome${userName.isNotEmpty ? ', $userName' : ''}!');
      Get.offAllNamed('/home'); 
    } catch (e) {
      Get.snackbar('Login Failed', e.toString());
    } finally {
      isLoading.value = false;
    }
  }




  @override
  void onClose() {
    mobileController.dispose();
    pinController.dispose();
    nameController.dispose();
    super.onClose();
  }



  Future<void> register() async {
    if (nameController.text.isEmpty || mobileController.text.isEmpty || pinController.text.isEmpty) {
      Get.snackbar('Error', 'Please fill all fields');
      return;
    }

    isLoading.value = true;
    try {
      final data = await _authService.register(
        nameController.text,
        mobileController.text,
        pinController.text,
      );
      final userName = (data['user']?['name'] ?? '').toString();
      Get.snackbar('Success', 'Account created! Welcome, $userName');
      Get.offAllNamed('/home');
    } catch (e) {
      Get.snackbar('Registration Failed', e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  void logout() {
    _authService.logout(); // Ensure AuthService has a logout method or handle clearing token here
    Get.offAllNamed('/welcome');
  }
}
