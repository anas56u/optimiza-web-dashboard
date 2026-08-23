import 'package:flutter/cupertino.dart';
import 'package:optimiza_dashboard/features/auth/domain/entities/auth_entity.dart';
import 'package:optimiza_dashboard/features/auth/domain/usecases/login_usecase.dart';

class AuthProvider extends ChangeNotifier {
  final LoginUseCase _loginUseCase;

  AuthProvider(this._loginUseCase);

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  UserEntity? _currentUser;
  UserEntity? get currentUser => _currentUser;

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await _loginUseCase(email, password);

    return result.fold(
      (failure) {
        _isLoading = false;
        _errorMessage = failure.message;
        notifyListeners();
        return false;
      },
      (user) {
        _isLoading = false;
        _currentUser = user;
        notifyListeners();
        return true;
      },
    );
  }
}
