import 'dart:typed_data';

import '../models/user_model.dart';

abstract class UserRemoteDataSource {
  Future<List<UserModel>> getUsers();
  Future<UserModel> createUser(Map<String, dynamic> data);
  Future<UserModel> updateUser(int id, Map<String, dynamic> data);
  Future<void> deleteUser(int id);
  Future<UserModel> uploadProfilePicture(int id, Uint8List imageBytes, String fileName);
}
