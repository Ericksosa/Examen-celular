import 'package:drift/native.dart';
import 'package:examen_app/core/database/app_database.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('database opens in memory and answers a query', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);

    final row = await db.customSelect('SELECT 1 AS one').getSingle();

    expect(row.read<int>('one'), 1);
    expect(db.schemaVersion, 4);
  });
}
