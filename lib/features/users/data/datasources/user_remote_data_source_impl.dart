import 'dart:typed_data';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/http_api_client.dart';
import '../models/user_model.dart';
import 'user_remote_data_source.dart';

class UserRemoteDataSourceImpl implements UserRemoteDataSource {
  final HttpApiClient apiClient;

  UserRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<List<UserModel>> getUsers() async {
    final responseData = await apiClient.get(ApiConstants.users);
    final data = responseData['data'] != null ? responseData['data'] as List : responseData as List;
    return data.map((e) => UserModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  @override
  Future<UserModel> createUser(Map<String, dynamic> data) async {
    final responseData = await apiClient.post(ApiConstants.users, body: data);
    final result = responseData['data'] != null ? responseData['data'] : responseData;
    return UserModel.fromJson(result as Map<String, dynamic>);
  }

  @override
  Future<UserModel> updateUser(int id, Map<String, dynamic> data) async {
    final url = ApiConstants.userById.replaceAll(':id', id.toString());
    final responseData = await apiClient.patch(url, body: data);
    final result = responseData['data'] != null ? responseData['data'] : responseData;
    return UserModel.fromJson(result as Map<String, dynamic>);
  }

  @override
  Future<void> deleteUser(int id) async {
    final url = ApiConstants.userById.replaceAll(':id', id.toString());
    await apiClient.delete(url);
  }

  @override
  Future<UserModel> uploadProfilePicture(int id, Uint8List imageBytes, String fileName) async {
    final url = ApiConstants.userProfilePicture.replaceAll(':id', id.toString());
    
    final responseData = await apiClient.multipartPatch(
      url,
      fieldName: 'image',
      fileBytes: imageBytes,
      fileName: fileName,
    );
    
    final result = responseData['data'] != null ? responseData['data'] : responseData;
    return UserModel.fromJson(result as Map<String, dynamic>);
  }
}
