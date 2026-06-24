import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/tenant.dart';
import '../repositories/auth_repository.dart';
import 'repository_providers.dart';

/// Auth state
final authStateProvider = StreamProvider<AuthState>((ref) {
  return ref.watch(authRepositoryProvider).authStateChanges;
});

/// Current tenant (cached)
final currentTenantProvider = FutureProvider<Tenant?>((ref) async {
  final repo = ref.watch(authRepositoryProvider);
  if (repo.currentUser == null) return null;
  return repo.getCurrentTenant();
});

/// Login form state
class LoginState {
  final String email;
  final String password;
  final bool isLoading;
  final String? error;

  const LoginState({
    this.email = '',
    this.password = '',
    this.isLoading = false,
    this.error,
  });

  LoginState copyWith({
    String? email,
    String? password,
    bool? isLoading,
    String? error,
    bool clearError = false,
  }) {
    return LoginState(
      email: email ?? this.email,
      password: password ?? this.password,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

class LoginController extends StateNotifier<LoginState> {
  final AuthRepository _repo;
  LoginController(this._repo) : super(const LoginState());

  void setEmail(String v) => state = state.copyWith(email: v, clearError: true);
  void setPassword(String v) =>
      state = state.copyWith(password: v, clearError: true);

  Future<bool> submit() async {
    if (state.email.isEmpty || state.password.isEmpty) {
      state = state.copyWith(error: 'من فضلك املا كل الحقول');
      return false;
    }
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      await _repo.login(email: state.email, password: state.password);
      state = state.copyWith(isLoading: false);
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: _mapError(e.toString()),
      );
      return false;
    }
  }

  String _mapError(String error) {
    if (error.contains('Invalid login credentials')) {
      return 'البريد أو كلمة المرور غلط';
    }
    if (error.contains('Email not confirmed')) {
      return 'فعّل حسابك من الإيميل';
    }
    return 'حصل خطأ، حاول تاني';
  }
}

final loginControllerProvider =
    StateNotifierProvider<LoginController, LoginState>((ref) {
  return LoginController(ref.watch(authRepositoryProvider));
});

/// Register form state
class RegisterState {
  final String storeName;
  final String email;
  final String phone;
  final String password;
  final String confirmPassword;
  final bool isLoading;
  final String? error;

  const RegisterState({
    this.storeName = '',
    this.email = '',
    this.phone = '',
    this.password = '',
    this.confirmPassword = '',
    this.isLoading = false,
    this.error,
  });

  RegisterState copyWith({
    String? storeName,
    String? email,
    String? phone,
    String? password,
    String? confirmPassword,
    bool? isLoading,
    String? error,
    bool clearError = false,
  }) {
    return RegisterState(
      storeName: storeName ?? this.storeName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      password: password ?? this.password,
      confirmPassword: confirmPassword ?? this.confirmPassword,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

class RegisterController extends StateNotifier<RegisterState> {
  final AuthRepository _repo;
  RegisterController(this._repo) : super(const RegisterState());

  void setStoreName(String v) =>
      state = state.copyWith(storeName: v, clearError: true);
  void setEmail(String v) =>
      state = state.copyWith(email: v, clearError: true);
  void setPhone(String v) =>
      state = state.copyWith(phone: v, clearError: true);
  void setPassword(String v) =>
      state = state.copyWith(password: v, clearError: true);
  void setConfirmPassword(String v) =>
      state = state.copyWith(confirmPassword: v, clearError: true);

  String? validate() {
    if (state.storeName.length < 3) return 'اسم المحل قصير جداً';
    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(state.email)) {
      return 'البريد الإلكتروني مش صحيح';
    }
    if (state.phone.length < 10) return 'رقم التليفون مش صحيح';
    if (state.password.length < 6) return 'كلمة المرور قصيرة جداً (6 حروف على الأقل)';
    if (state.password != state.confirmPassword) {
      return 'كلمة المرور وتأكيدها مش متطابقين';
    }
    return null;
  }

  Future<bool> submit() async {
    final validationError = validate();
    if (validationError != null) {
      state = state.copyWith(error: validationError);
      return false;
    }
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      await _repo.register(
        email: state.email,
        password: state.password,
        storeName: state.storeName,
        phone: state.phone,
      );
      state = state.copyWith(isLoading: false);
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'حصل خطأ، حاول تاني',
      );
      return false;
    }
  }
}

final registerControllerProvider =
    StateNotifierProvider<RegisterController, RegisterState>((ref) {
  return RegisterController(ref.watch(authRepositoryProvider));
});