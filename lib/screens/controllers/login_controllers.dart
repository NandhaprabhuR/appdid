import 'package:appdidtask/screens/model/login_model.dart';
import 'package:appdidtask/services/local_storage.dart';

class LoginController {
  Future<bool> loginUser(String username, String password) async {
    try {
      return await LocalStorage.login(username, password);
    } catch (e) {
      return false;
    }
  }

  Future<bool> isUserLoggedIn() async {
    return await LocalStorage.isLoggedIn();
  }
}
