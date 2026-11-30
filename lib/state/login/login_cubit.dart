/// Login form state, following the reference app's LoginCubit pattern.
library;

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../state/session/session_cubit.dart';
import '../../utils/constants.dart';

part 'login_state.dart';

class LoginCubit extends Cubit<LoginState> {
  LoginCubit(this.session) : super(const LoginInitial());

  final SessionCubit session;

  Future<void> signIn(String url, String username, String password) async {
    emit(const LoginLoading());
    final error = await session.signIn(url, username, password);
    if (!isClosed) {
      emit(error == null ? const LoginSuccess() : LoginFailure(error));
    }
  }
}
