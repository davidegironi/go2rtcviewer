/// A go2rtc account: server URL and the internal go2rtc credentials.
library;

import 'package:equatable/equatable.dart';

class ServerAccount extends Equatable {
  const ServerAccount({
    required this.id,
    required this.url,
    required this.username,
    required this.password,
  });

  final String id;
  final String url;
  final String username;
  final String password;

  Map<String, String> toMap() => <String, String>{
    'id': id,
    'url': url,
    'username': username,
    'password': password,
  };

  static ServerAccount? fromMap(Map<String, dynamic> map) {
    final id = map['id'] as String?;
    final url = map['url'] as String?;
    final user = map['username'] as String?;
    final password = map['password'] as String?;
    if (id == null || url == null || user == null || password == null) {
      return null;
    }
    return ServerAccount(id: id, url: url, username: user, password: password);
  }

  @override
  List<Object?> get props => <Object?>[id, url, username, password];

  @override
  bool get stringify => false;
}
