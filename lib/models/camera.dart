/// One stream returned by go2rtc. The name is displayed exactly as received.
library;

import 'package:equatable/equatable.dart';

class Camera extends Equatable {
  const Camera({required this.name, required this.accountId});

  final String name;
  final String accountId;

  @override
  List<Object?> get props => <Object?>[name, accountId];
}
