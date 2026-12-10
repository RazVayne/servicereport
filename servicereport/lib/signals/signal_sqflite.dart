import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:servicereport/classes/class_report.dart';
import 'package:signals/signals_flutter.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart'
    show databaseFactoryFfi, sqfliteFfiInit;
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

const String databaseName = 'reports.db';
const String tableName = 'Reports';
const String idColumn = 'id';
const String dateColumn = 'date';
const String locationColumn = 'location';
const String descriptionColumn = 'description';
const String durationColumn = 'duration';
const String priceColumn = 'price';
const String payedColumn = 'payed';
const String signatureColumn = 'signature';
const String tableDelete = 'DROP TABLE $tableName';
const String tableCreate =
    'CREATE TABLE $tableName ($idColumn INTEGER PRIMARY KEY AUTOINCREMENT, $dateColumn TEXT NOT NULL, $locationColumn TEXT NOT NULL, $descriptionColumn TEXT NOT NULL, $durationColumn INT NOT NULL, $priceColumn INT NOT NULL, $payedColumn INT NOT NULL, $signatureColumn BLOB)';

class SignalSqflite {
  var reportsListPayed = listSignal<ClassReport>([]);
  var reportsListUnpayed = listSignal<ClassReport>([]);
  var reportsListDatabase = listSignal<ClassReport>([]);

  late var databaseReportsMap = <Map<String, Object?>>[];

  var locationsList = listSignal<String>([]);

  var unpayedLocationsValueMap = mapSignal<String, int>({});
  late var unpayedLocationsList = Computed(() {
    return unpayedLocationsValueMap.entries
        .where((entry) => entry.key != 'total')
        .toList();
  });

  var payedLocationsValueMap = mapSignal<String, int>({});
  late var payedLocationsList = Computed(() {
    return payedLocationsValueMap.entries
        .where((entry) => entry.key != 'total')
        .toList();
  });

  var unpayedReportsCount = signal(0);

  var database = futureSignal<Database>(() async {
    if (kIsWeb) {
      databaseFactory = databaseFactoryFfiWeb;
    } else if (defaultTargetPlatform == TargetPlatform.windows ||
        defaultTargetPlatform == TargetPlatform.linux) {
      sqfliteFfiInit();

      databaseFactory = databaseFactoryFfi;
      var dir = await getApplicationSupportDirectory();
      await databaseFactory.setDatabasesPath(join(dir.path, 'databases'));
    }

    var path = join(await getDatabasesPath(), databaseName);

    return await openDatabase(
      path,
      version: 3,
      onCreate: (db, version) async {
        await db.execute(tableCreate);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        await db.rawQuery(tableDelete);
        await db.execute(tableCreate);
      },
    );
  });

  late var reportsListFuture = futureSignal<List<List<ClassReport>>>(() async {
    return await getReports();
  }, options: AsyncSignalOptions(dependencies: [database]));

  Future<List<List<ClassReport>>> getReports() async {
    databaseReportsMap.clear();
    if (database.value.value != null) {
      databaseReportsMap.addAll(await database.value.value!.query(tableName));
    }

    reportsListDatabase.clear();
    if (databaseReportsMap.isNotEmpty) {
      for (var databaseReport in databaseReportsMap) {
        reportsListDatabase.add(ClassReport.fromMap(databaseReport));
      }
    }

    return processList();
  }

  List<List<ClassReport>> processList() {
    reportsListPayed.clear();
    reportsListUnpayed.clear();
    locationsList.clear();

    unpayedLocationsValueMap.clear();
    payedLocationsValueMap.clear();

    unpayedReportsCount.value = 0;

    if (reportsListDatabase.isNotEmpty) {
      for (var report in reportsListDatabase) {
        if (report.payed == 0) {
          unpayedReportsCount.value++;

          addTotals(report, unpayedLocationsValueMap);

          reportsListUnpayed.add(report);
        } else {
          addTotals(report, payedLocationsValueMap);

          reportsListPayed.add(report);
        }

        if (!locationsList.contains(report.location)) {
          locationsList.add(report.location);
        }
      }
    }

    return [reportsListUnpayed, reportsListPayed];
  }

  void addTotals(ClassReport report, Map<String, int> map) {
    map['total'] = (map['total'] ?? 0) + report.price;
    map[report.location] = (map[report.location] ?? 0) + report.price;
  }

  Future<int> deleteReport(ClassReport report) async {
    return await database.value.value!.delete(
      tableName,
      where: '$idColumn = ?',
      whereArgs: [report.id],
    );
  }

  Future<int> insertReport(ClassReport report) async {
    return await database.value.value!.insert(tableName, report.toMap());
  }

  Future<int> updateReport(ClassReport report) async {
    return await database.value.value!.update(
      tableName,
      report.toMap(),
      where: '$idColumn = ?',
      whereArgs: [report.id],
    );
  }

  Future<int> updateReportPayed(int id, int payed) async {
    return await database.value.value!.update(
      tableName,
      {payedColumn: payed},
      where: '$idColumn = ?',
      whereArgs: [id],
    );
  }
}
