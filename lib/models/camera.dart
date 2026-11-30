/// One stream returned by Go2RTC. The name is displayed exactly as received.
library;

import 'package:equatable/equatable.dart';

class Camera extends Equatable {
  const Camera({required this.name, required this.accountId});

  final String name;
  final String accountId;

  @override
  List<Object?> get props => <Object?>[name, accountId];
}
