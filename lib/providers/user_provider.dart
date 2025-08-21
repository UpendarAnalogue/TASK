import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../repositories/user_repository.dart';

class UserProvider extends ChangeNotifier {
  final UserRepository _repository = UserRepository();
  List<User> _users = [];
  bool _loading = false;
  String? _error;

  List<User> get users => _users;
  bool get loading => _loading;
  String? get error => _error;

  /// GET Users
  Future<void> fetchUsers({int page = 1}) async {
    _loading = true;
    notifyListeners();
    try {
      _users = await _repository.fetchUsers(page);
      _error = null;
    } catch (e) {
      _error = e.toString();
    }
    _loading = false;
    notifyListeners();
  }

  /// POST User
  Future<void> addUser(String name, String job,String email) async {
    _loading = true;
    notifyListeners();
    try {
      final user = await _repository.createUser(name, job,email);
      _users.add(user);
      _error = null;
    } catch (e) {
      _error = e.toString();
    }
    _loading = false;
    notifyListeners();
  }

  /// PUT User
  Future<void> updateUser(String id, String name, String job,String email) async {
    _loading = true;
    notifyListeners();
    try {
      final updatedUser = await _repository.updateUser(id, name, job,email);
      final index = _users.indexWhere((u) => u.id == id);
      if (index != -1) _users[index] = updatedUser;
      _error = null;
    } catch (e) {
      _error = e.toString();
    }
    _loading = false;
    notifyListeners();
  }

  /// DELETE User
  Future<void> deleteUser(String id) async {
    _loading = true;
    notifyListeners();
    try {
      await _repository.deleteUser(id);
      _users.removeWhere((u) => u.id == id);
      _error = null;
    } catch (e) {
      _error = e.toString();
    }
    _loading = false;
    notifyListeners();
  }
}
