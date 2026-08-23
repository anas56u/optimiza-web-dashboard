import 'package:optimiza_dashboard/core/constants/api_constants.dart';
import 'package:optimiza_dashboard/core/errors/exceptions.dart';
import 'package:optimiza_dashboard/core/network/http_api_client.dart';
import 'package:optimiza_dashboard/features/auth/data/models/auth_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract class RemoteDataSource {
  Future<UserModel> login(String email, String password);
}

class RemoteDataSourceImpl implements RemoteDataSource {
  final HttpApiClient _apiClient;
  final SharedPreferences _shar;
  RemoteDataSourceImpl(this._apiClient, this._shar);
  @override
  Future<UserModel> login(String email, String password) async {
    final responseData = await _apiClient.post(
      ApiConstants.login,
      body: {'email': email, 'password': password},
    );
    final data = responseData['data'];
    final token = data['token'];
    final userJson = data['user'];
    
    final user = UserModel.fromJson(userJson);
    
    // Enforce Admin only access
    if (user.role != 'ADMIN') {
      throw ServerException(
        error: 'Access Denied', 
        details: 'غير مصرح لك بالدخول، هذه اللوحة للمسؤولين (ADMIN) فقط',
      );
    }

    await _shar.setString('token', token);
    await _shar.setInt('userId', user.id);
    return user;
  }
}
