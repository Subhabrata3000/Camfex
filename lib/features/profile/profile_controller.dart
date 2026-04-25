import 'package:get/get.dart';
import '../../features/auth/auth_controller.dart';
import '../../data/models/user.dart';

class ProfileController extends GetxController {
  final AuthController _authController = Get.find<AuthController>();

  User? get user => _authController.currentUser.value;

  void logout() {
    _authController.logout();
  }
}
