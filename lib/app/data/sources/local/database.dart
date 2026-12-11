import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:uniceps/app/data/sources/local/schema_versions.dart';
import 'package:uniceps/app/data/sources/local/tables/account/account_table.dart';
import 'package:uniceps/app/data/sources/local/tables/diet/diet_logs_table.dart';
import 'package:uniceps/app/data/sources/local/tables/diet/ingredients_table.dart';
import 'package:uniceps/app/data/sources/local/tables/measurement/measurement_table.dart';
import 'package:uniceps/app/data/sources/local/tables/practice/t_logs_table.dart';
import 'package:uniceps/app/data/sources/local/tables/practice/t_sessions_table.dart';
import 'package:uniceps/app/data/sources/local/tables/routine/days_group_table.dart';
import 'package:uniceps/app/data/sources/local/tables/routine/exercises_table.dart';
import 'package:uniceps/app/data/sources/local/tables/routine/routine_items_table.dart';
import 'package:uniceps/app/data/sources/local/tables/routine/routines_table.dart';
import 'package:uniceps/app/data/sources/local/tables/routine/sets_table.dart';
import 'package:uniceps/core/constants/constants.dart';

import '../../../domain/classes/account_entities/account.dart';

part 'database.g.dart';

@DriftDatabase(
  tables: [
    // - User
    Accounts,
    // - Training
    Routines,
    DaysGroup,
    RoutineItems,
    RoutineSets,
    Exercises,
    TSessions,
    TLogs,
    // - Measurements
    Measurements,
    // - Diet
    Ingredients,
    DietLogs,
  ],
)
class AppDatabase extends _$AppDatabase {
  // After generating code, this class needs to define a `schemaVersion` getter
  // and a constructor telling drift where the database should be stored.
  // These are described in the getting started guide: https://drift.simonbinder.eu/setup/
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  static QueryExecutor _openConnection() {
    return driftDatabase(
      name: 'my_database',
      native: const DriftNativeOptions(
        // By default, `driftDatabase` from `package:drift_flutter` stores the
        // database files in `getApplicationDocumentsDirectory()`.
        // databasePath: getApplicationSupportDirectory,
      ),
      // If you need web support, see https://drift.simonbinder.eu/platforms/web/
    );
  }

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async => await m.createAll(),
    onUpgrade: _schemaUpgrade,
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  @override
  int get schemaVersion => 8;
}

extension Migrations on GeneratedDatabase {
  // Extracting the `stepByStep` call into a static field or method ensures that you're not
  // accidentally referring to the current database schema (via a getter on the database class).
  // This ensures that each step brings the database into the correct snapshot.
  OnUpgrade get _schemaUpgrade => stepByStep(
    from1To2: (m, schema) async {
      // 1. DISABLE foreign keys for the duration of this step
      await m.database.customStatement('PRAGMA foreign_keys = OFF;');

      // 2. Clear tables (Drop and Recreate)
      // Drop in reverse order of dependencies
      await m.drop(schema.routineSets);
      await m.drop(schema.routineItems);
      await m.drop(schema.daysGroup);
      await m.drop(schema.routines);
      await m.drop(schema.exercises);
      await m.drop(schema.tLogs);
      await m.drop(schema.tSessions);

      // Recreate with new schema
      await m.createTable(schema.tSessions);
      await m.createTable(schema.tLogs);
      await m.createTable(schema.routines);
      await m.createTable(schema.exercises);
      await m.createTable(schema.daysGroup);
      await m.createTable(schema.routineItems);
      await m.createTable(schema.routineSets);

      // 3. RE-ENABLE foreign keys
      await m.database.customStatement('PRAGMA foreign_keys = ON;');
    },
    from2To3: (m, schema) async {
      await m.alterTable(
        // ignore: experimental_member_use
        TableMigration(
          schema.tLogs,
          columnTransformer: {
            // Set the new column 'finishedReps' to the value of the existing 'reps'
            schema.tLogs.finishedReps: schema.tLogs.reps,
          },
          // Ensure existing data is preserved
          newColumns: [schema.tLogs.finishedReps],
        ),
      );
    },
    from3To4: (m, schema) async {
      await m.createTable(schema.ingredients);
      await m.createTable(schema.dietPlans);
      await m.createTable(schema.dietDays);
      await m.createTable(schema.dietMeals);
      await m.createTable(schema.dietMealIngredients);
    },
    from4To5: (m, schema) async {
      final oldSchema = Schema4(database: m.database);

      // Disable foreign keys temporarily for the drop
      await m.database.customStatement('PRAGMA foreign_keys = OFF;');

      await m.drop(oldSchema.ingredients);
      await m.drop(oldSchema.dietMealIngredients);
      await m.drop(oldSchema.dietMeals);
      await m.drop(oldSchema.dietDays);
      await m.drop(oldSchema.dietPlans);

      await m.createTable(schema.ingredients);
      await m.createTable(schema.dietLogs);

      await m.database.customStatement(
        'UPDATE ${schema.tSessions.actualTableName} SET ${schema.tSessions.isSynced.name} = 0',
      );

      // Re-enable foreign keys
      await m.database.customStatement('PRAGMA foreign_keys = ON;');
    },
    from5To6: (m, schema) async {
      // 1. Programmatically find and delete duplicate rows based on api_id in Dart
      final rows = await m.database.customSelect('SELECT id, api_id FROM measurements WHERE api_id IS NOT NULL').get();

      final seenApiIds = <int, int>{}; // api_id -> highest id
      final idsToDelete = <int>[];

      for (final row in rows) {
        final id = row.read<int>('id');
        final apiId = row.read<int>('api_id');

        if (seenApiIds.containsKey(apiId)) {
          final existingId = seenApiIds[apiId]!;
          if (id > existingId) {
            idsToDelete.add(existingId);
            seenApiIds[apiId] = id;
          } else {
            idsToDelete.add(id);
          }
        } else {
          seenApiIds[apiId] = id;
        }
      }

      if (idsToDelete.isNotEmpty) {
        final placeholderString = idsToDelete.join(',');
        await m.database.customStatement('DELETE FROM measurements WHERE id IN ($placeholderString)');
      }

      // 2. Migrate the tables to apply unique constraint on measurements and add 'deleted' columns to all three
      await m.alterTable(TableMigration(schema.measurements, newColumns: [schema.measurements.deleted]));
      await m.addColumn(schema.dietLogs, schema.dietLogs.deleted);
      await m.addColumn(schema.ingredients, schema.ingredients.deleted);
    },
    from6To7: (m, schema) async {
      await m.addColumn(schema.exercises, schema.exercises.mediaVersion);
    },
    from7To8: (m, schema) async {
      await m.addColumn(schema.accounts, schema.accounts.provider);
    },
  );
}

// name: Staging Build
//
// on:
// push:
// branches:
// - staging
//
// jobs:
// build:
// runs-on: ubuntu-latest
//
// steps:
// - name: Checkout Code
// uses: actions/checkout@v4
//
// - name: Set up Java 21
// uses: actions/setup-java@v3
// with:
// distribution: 'zulu'
// java-version: '21'
//
// - name: Set up Flutter
// uses: subosito/flutter-action@v2
// with:
// channel: 'stable'
//
// # Create native Google Services file from GitHub Secrets
// - name: Create Native Sensitive Files
// run: |
// mkdir -p android/app/src/staging/
// echo '${{ secrets.GOOGLE_SERVICES_JSON }}' > android/app/src/staging/google-services.json
//
// - name: Install Dependencies
// run: flutter pub get
//
// # Build using the root config file tracked in git
// - name: Build Staging APK
// run: |
// flutter build apk --release --flavor staging \
// --dart-define-from-file=config_staging.json
//
// - name: Upload APK Artifact
// uses: actions/upload-artifact@v4
// with:
// name: staging-apk
// path: build/app/outputs/flutter-apk/app-staging-release.apk
// retention-days: 90
