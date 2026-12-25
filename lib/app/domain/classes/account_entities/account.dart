import 'package:equatable/equatable.dart';
import 'package:uniceps/core/constants/constants.dart';

enum AccountType { guest, normal, business }

class Account extends Equatable {
  final String uid;
  final String email;
  final DateTime createdAt;
  final AccountType type;
  final AuthProvider provider;

  const Account({
    required this.uid,
    required this.email,
    required this.createdAt,
    required this.type,
    required this.provider,
  });

  @override
  List<Object?> get props => [uid, email, createdAt, type, provider];
}
