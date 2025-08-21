import '../core/api_service.dart';
import '../models/user_model.dart';

class UserRepository {
  final ApiService _apiService = ApiService();

  Future<List<User>> fetchUsers(int page) async {
    final data = await _apiService.get("users?page=$page");
    final List users = data['data'];
    return users.map((u) => User.fromJson(u)).toList();
  }

  Future<User> createUser(String name, String job,String email) async {
    final data = await _apiService.post("users", {"name": name, "job": job, "email":email,});
    return User(
      id: data["id"].toString(),
      email: data["email"],
      firstName: data["name"],
      lastName: data["job"],
      avatar: "",
    );
  }

  Future<User> updateUser(String id, String name, String job,String email) async {
    final data = await _apiService.put("users/$id", {"name": name, "job": job, "email":email ,});
    return User(
      id: id,
      email: data["email"],
      firstName: data["name"],
      lastName: data["job"],
      avatar: "",
    );
  }

  Future<bool> deleteUser(String id) async {
    await _apiService.delete("users/$id");
    return true;
  }
}
