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

const String reportsTableName = 'Reports';
const String reportsIdColumn = 'id';
const String dateColumn = 'date';
const String reportsLocationColumn = 'location';
const String reportsDescriptionColumn = 'description';
const String durationColumn = 'duration';
const String priceColumn = 'price';
const String payedColumn = 'payed';
const String signatureColumn = 'signature';
const String reportsTableDelete = 'DROP TABLE $reportsTableName';
const String reportsTableCreate =
    'CREATE TABLE $reportsTableName ($reportsIdColumn INTEGER PRIMARY KEY AUTOINCREMENT, $dateColumn TEXT NOT NULL, $reportsLocationColumn TEXT NOT NULL, $reportsDescriptionColumn TEXT NOT NULL, $durationColumn INT NOT NULL, $priceColumn INT NOT NULL, $payedColumn INT NOT NULL, $signatureColumn BLOB)';

const String tasksTableName = 'Tasks';
const String tasksIdColumn = 'id';
const String tasksLocationColumn = 'location';
const String nameColumn = 'name';
const String tasksDescriptionColumn = 'description';
const String completedColumn = 'column';
const String tasksTableDelete = 'DROP TABLE $tasksTableName';
const String tasksTableCreate =
    'CREATE TABLE $tasksTableName ($tasksIdColumn INTEGER PRIMARY KEY AUTOINCREMENT), $tasksLocationColumn TEXT NOT NULL, $nameColumn TEXT NOT NULL, $tasksDescriptionColumn TEXT NOT NULL, $completedColumn INT NOT NULL';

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
        await db.execute(reportsTableCreate);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        await db.rawQuery(reportsTableDelete);
        await db.execute(reportsTableCreate);
      },
    );
  });

  late var reportsListFuture = futureSignal<List<List<ClassReport>>>(() async {
    return await getReports();
  }, options: AsyncSignalOptions(dependencies: [database]));

  Future<List<List<ClassReport>>> getReports() async {
    databaseReportsMap.clear();
    if (database.value.value != null) {
      databaseReportsMap.addAll(
        await database.value.value!.query(reportsTableName),
      );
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
      reportsTableName,
      where: '$reportsIdColumn = ?',
      whereArgs: [report.id],
    );
  }

  Future<int> insertReport(ClassReport report) async {
    return await database.value.value!.insert(reportsTableName, report.toMap());
  }

  Future<int> updateReport(ClassReport report) async {
    return await database.value.value!.update(
      reportsTableName,
      report.toMap(),
      where: '$reportsIdColumn = ?',
      whereArgs: [report.id],
    );
  }

  Future<int> updateReportPayed(int id, int payed) async {
    return await database.value.value!.update(
      reportsTableName,
      {payedColumn: payed},
      where: '$reportsIdColumn = ?',
      whereArgs: [id],
    );
  }
}
