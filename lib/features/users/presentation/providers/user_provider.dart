import 'dart:typed_data';

import 'package:flutter/material.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/usecases/create_user_usecase.dart';
import '../../domain/usecases/delete_user_usecase.dart';
import '../../domain/usecases/get_users_usecase.dart';
import '../../domain/usecases/update_user_usecase.dart';
import '../../domain/usecases/upload_profile_picture_usecase.dart';

class UserProvider extends ChangeNotifier {
  final GetUsersUseCase getUsersUseCase;
  final CreateUserUseCase createUserUseCase;
  final UpdateUserUseCase updateUserUseCase;
  final DeleteUserUseCase deleteUserUseCase;
  final UploadProfilePictureUseCase uploadProfilePictureUseCase;

  UserProvider({
    required this.getUsersUseCase,
    required this.createUserUseCase,
    required this.updateUserUseCase,
    required this.deleteUserUseCase,
    required this.uploadProfilePictureUseCase,
  });

  List<UserEntity> _users = [];
  List<UserEntity> get users => _users;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  Future<void> fetchUsers() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await getUsersUseCase();

    result.fold(
      (failure) {
        _errorMessage = failure.message;
      },
      (usersList) {
        _users = usersList;
      },
    );

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> createUser(Map<String, dynamic> data) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await createUserUseCase(data);

    return result.fold(
      (failure) {
        _errorMessage = failure.message;
        _isLoading = false;
        notifyListeners();
        return false;
      },
      (user) {
        _users.add(user);
        _isLoading = false;
        notifyListeners();
        return true;
      },
    );
  }

  Future<bool> updateUser(int id, Map<String, dynamic> data) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await updateUserUseCase(id, data);

    return result.fold(
      (failure) {
        _errorMessage = failure.message;
        _isLoading = false;
        notifyListeners();
        return false;
      },
      (user) {
        final index = _users.indexWhere((u) => u.id == id);
        if (index != -1) {
          _users[index] = user;
        }
        _isLoading = false;
        notifyListeners();
        return true;
      },
    );
  }

  Future<bool> deleteUser(int id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await deleteUserUseCase(id);

    return result.fold(
      (failure) {
        _errorMessage = failure.message;
        _isLoading = false;
        notifyListeners();
        return false;
      },
      (_) {
        _users.removeWhere((u) => u.id == id);
        _isLoading = false;
        notifyListeners();
        return true;
      },
    );
  }

  Future<bool> uploadProfilePicture(int id, Uint8List imageBytes, String fileName) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await uploadProfilePictureUseCase(id, imageBytes, fileName);

    return result.fold(
      (failure) {
        _errorMessage = failure.message;
        _isLoading = false;
        notifyListeners();
        return false;
      },
      (user) {
        final index = _users.indexWhere((u) => u.id == id);
        if (index != -1) {
          _users[index] = user;
        }
        _isLoading = false;
        notifyListeners();
        return true;
      },
    );
  }
}
