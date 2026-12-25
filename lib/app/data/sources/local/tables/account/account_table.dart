import 'package:drift/drift.dart';
import 'package:uniceps/app/domain/classes/account_entities/account.dart';
import 'package:uniceps/core/constants/constants.dart';

class Accounts extends Table {
  TextColumn get uid => text()();
  TextColumn get email => text().withLength(min: 1, max: 255)();
  TextColumn get type => textEnum<AccountType>()();
  TextColumn get provider => textEnum<AuthProvider>().withDefault(Constant(AuthProvider.email.name))();
  DateTimeColumn get createdAt => dateTime()();
}
