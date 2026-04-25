import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../data/services/auth_service.dart';
import '../../core/services/storage_service.dart';
import '../../data/models/user.dart';
import '../../data/models/photographer.dart';
import '../../data/services/photographer_service.dart';

class AuthController extends GetxController {
  final AuthService _authService = Get.find<AuthService>();
  final StorageService _storageService = Get.find<StorageService>();

  var isLoading = false.obs;
  var isGlobalLoading = false.obs;
  var currentUser = Rxn<User>();
  var currentPhotographer = Rxn<Photographer>();

  @override
  void onInit() {
    super.onInit();
    if (_storageService.hasToken) {
      loadUser();
    }
  }

  Future<void> login(String email, String password) async {
    try {
      isLoading.value = true;
      isGlobalLoading.value = true;
      final response = await _authService.login(email, password);
      
      final token = response['token'] ?? response['data']?['token'];
      if (token != null) {
        await _storageService.setToken(token);
        await loadUser();
        _navigateByRole();
      } else {
        Get.snackbar('Error', 'Invalid token received',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.shade50,
          colorText: Colors.red.shade800);
      }
    } catch (e) {
      Get.snackbar('Login Failed', 'Invalid credentials or connection error',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade50,
        colorText: Colors.red.shade800);
    } finally {
      isLoading.value = false;
      isGlobalLoading.value = false;
    }
  }

  Future<void> register(String name, String email, String password, {String role = 'user'}) async {
    try {
      isLoading.value = true;
      isGlobalLoading.value = true;
      final response = await _authService.register(name, email, password, role: role);
      
      final token = response['token'] ?? response['data']?['token'];
      if (token != null) {
        await _storageService.setToken(token);
        await loadUser();
        _navigateByRole();
      } else {
        Get.snackbar('Success', 'Registered successfully, please log in.',
          snackPosition: SnackPosition.BOTTOM);
      }
    } catch (e) {
      Get.snackbar('Registration Failed', 'Could not create account.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade50,
        colorText: Colors.red.shade800);
    } finally {
      isLoading.value = false;
      isGlobalLoading.value = false;
    }
  }

  Future<void> loadUser() async {
    try {
      final user = await _authService.getMe();
      currentUser.value = user;
      await _storageService.setRole(user.role);
      if (user.id.isNotEmpty) {
        await _storageService.setUserId(user.id);
      }
      
      // If user is a photographer, load their profile too
      if (user.role == 'photographer') {
        await loadPhotographerProfile();
      }
    } catch (e) {
      print('Error loading user: $e');
    }
  }

  Future<void> loadPhotographerProfile() async {
    try {
      final photographer = await Get.find<PhotographerService>().getMyProfile();
      currentPhotographer.value = photographer;
    } catch (e) {
      print('Error loading photographer profile: $e');
    }
  }

  void _navigateByRole() {
    final role = currentUser.value?.role ?? _storageService.getRole() ?? 'user';
    if (role == 'photographer') {
      Get.offAllNamed('/vendor-main');
    } else {
      Get.offAllNamed('/client-main');
    }
  }

  /// Check auth and route — called from splash
  Future<void> checkAuthAndRoute() async {
    if (_storageService.hasToken) {
      try {
        isGlobalLoading.value = true;
        await loadUser();
        _navigateByRole();
      } catch (e) {
        // Token expired or invalid
        await _storageService.clearAll();
        Get.offAllNamed('/landing');
      } finally {
        isGlobalLoading.value = false;
      }
    } else {
      Get.offAllNamed('/landing');
    }
  }

  Future<void> logout() async {
    await _storageService.clearAll();
    currentUser.value = null;
    Get.offAllNamed('/login');
  }
}
