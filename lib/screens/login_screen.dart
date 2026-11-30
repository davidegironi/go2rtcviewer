/// Login screen: only server URL, Go2RTC username and password are requested.
/// The same screen can run in "retry" mode for a stored account.
library;

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/generated/app_localizations.dart';
import '../state/cameras/cameras_cubit.dart';
import '../state/login/login_cubit.dart';
import '../state/session/session_cubit.dart';
import '../utils/constants.dart';
import '../utils/error_messages.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, this.retry = false, this.error});

  static const String routeName = '/login';

  final bool retry;
  final AppErrorCode? error;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _urlController = TextEditingController();
  final _userController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _urlController.dispose();
    _userController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (widget.retry) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.appTitle)),
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Icon(
                    Icons.cloud_off_outlined,
                    size: 64,
                    color: Theme.of(context).colorScheme.error,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    l10n.restoreFailed,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  if (widget.error != null) ...<Widget>[
                    const SizedBox(height: 12),
                    Text(
                      errorMessage(l10n, widget.error),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ],
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: () => context.read<SessionCubit>().retry(),
                    child: Text(l10n.retry),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton(
                    onPressed: () => context.read<SessionCubit>().goToLogin(),
                    child: Text(l10n.chooseAccount),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return BlocListener<SessionCubit, SessionState>(
      listener: (context, state) {
        if (state.status == SessionStatus.ready &&
            ModalRoute.of(context)?.settings.name == AppRoutes.login &&
            context.mounted) {
          context.read<CamerasCubit>().refresh();
          Navigator.of(context).pop();
        }
      },
      child: BlocProvider<LoginCubit>(
        create: (context) => LoginCubit(context.read<SessionCubit>()),
        child: BlocListener<LoginCubit, LoginState>(
          listener: (context, state) {
            if (state is LoginFailure && context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(errorMessage(l10n, state.error))),
              );
            }
          },
          child: Scaffold(
            appBar: AppBar(title: Text(l10n.loginTitle)),
            body: SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        Icon(
                          Icons.videocam_outlined,
                          size: 64,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        const SizedBox(height: 24),
                        TextFormField(
                          controller: _urlController,
                          keyboardType: TextInputType.url,
                          autocorrect: false,
                          decoration: InputDecoration(
                            labelText: l10n.serverUrl,
                            hintText: l10n.serverUrlHint,
                            border: const OutlineInputBorder(),
                          ),
                          validator: (value) =>
                              (value == null || value.trim().isEmpty)
                              ? l10n.invalidUrl
                              : null,
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _userController,
                          autocorrect: false,
                          decoration: InputDecoration(
                            labelText: l10n.username,
                            hintText: l10n.usernameHint,
                            border: const OutlineInputBorder(),
                          ),
                          validator: (value) =>
                              (value == null || value.trim().isEmpty)
                              ? l10n.notLoggedIn
                              : null,
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _passwordController,
                          obscureText: _obscure,
                          decoration: InputDecoration(
                            labelText: l10n.password,
                            hintText: l10n.passwordHint,
                            border: const OutlineInputBorder(),
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscure
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                              ),
                              onPressed: () =>
                                  setState(() => _obscure = !_obscure),
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        BlocBuilder<LoginCubit, LoginState>(
                          builder: (context, state) => FilledButton(
                            onPressed: state is LoginLoading
                                ? null
                                : () => _submit(context.read<LoginCubit>()),
                            child: state is LoginLoading
                                ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : Text(l10n.signIn),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _submit(LoginCubit cubit) async {
    if (!_formKey.currentState!.validate()) return;
    await cubit.signIn(
      _urlController.text,
      _userController.text,
      _passwordController.text,
    );
  }
}
