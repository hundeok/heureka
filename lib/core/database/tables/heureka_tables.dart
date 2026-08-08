import 'package:drift/drift.dart';

class SavedAtoms extends Table {
  TextColumn get id => text()();
  TextColumn get label => text()();
  TextColumn get summary => text()();
  TextColumn get category => text()();
  TextColumn get rarity => text()();
  
  @override
  Set<Column> get primaryKey => {id};
}

class SavedDiscoveries extends Table {
  TextColumn get id => text()();
  TextColumn get atomIdsJson => text()(); // JSON string list
  TextColumn get title => text()();
  TextColumn get pitch => text()();
  TextColumn get whyItWorks => text()();
  TextColumn get tagsJson => text()(); // JSON string list
  TextColumn get possibleFormsJson => text()(); // JSON string list
  RealColumn get noveltyScore => real()();
  RealColumn get feasibilityScore => real()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  
  @override
  Set<Column> get primaryKey => {id};
}
