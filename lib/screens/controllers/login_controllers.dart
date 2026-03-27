import 'package:get/get.dart';
import 'package:appdidtask/services/local_storage.dart';

class LoginController extends GetxController {
  var isLoading = false.obs;
  var errorMessage = ''.obs;

  Future<bool> loginUser(String username, String password) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      
      final result = await LocalStorage.login(username, password);
      
      if (result) {
        Get.offNamed('/home');
        return true;
      } else {
        errorMessage.value = 'Invalid username or password';
        return false;
      }
    } catch (e) {
      errorMessage.value = 'Error: ${e.toString()}';
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> isUserLoggedIn() async {
    return await LocalStorage.isLoggedIn();
  }
}
