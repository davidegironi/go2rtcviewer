part of 'session_cubit.dart';

enum SessionStatus { splash, login, retry, ready }

class SessionState extends Equatable {
  const SessionState._({
    required this.status,
    this.account,
    this.accounts = const <ServerAccount>[],
    this.error,
  });

  const SessionState.splash() : this._(status: SessionStatus.splash);

  const SessionState.login({AppErrorCode? error})
    : this._(status: SessionStatus.login, error: error);

  const SessionState.retry({AppErrorCode? error})
    : this._(status: SessionStatus.retry, error: error);

  const SessionState.ready(ServerAccount account, List<ServerAccount> accounts)
    : this._(status: SessionStatus.ready, account: account, accounts: accounts);

  final SessionStatus status;
  final ServerAccount? account;
  final List<ServerAccount> accounts;
  final AppErrorCode? error;

  @override
  List<Object?> get props => <Object?>[status, account, accounts, error];
}
