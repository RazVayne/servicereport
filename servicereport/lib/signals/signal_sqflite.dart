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
const String tableDelete = 'DROP TABLE $tableName';
const String tableCreate =
    'CREATE TABLE $tableName ($idColumn INTEGER PRIMARY KEY AUTOINCREMENT, $dateColumn TEXT NOT NULL, $locationColumn TEXT NOT NULL, $descriptionColumn TEXT NOT NULL, $durationColumn INT NOT NULL, $priceColumn INT NOT NULL, $payedColumn INT NOT NULL)';

class SignalSqflite {
  var reportsList = listSignal<ClassReport>([]);
  var locationsList = listSignal<String>([]);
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
      version: 2,
      onCreate: (db, version) async {
        await db.execute(tableCreate);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        await db.rawQuery(tableDelete);
        await db.execute(tableCreate);
      },
    );
  });

  late var databaseReportsList = <Map<String, Object?>>[];
  late var reportsListFuture = futureSignal<List<ClassReport>>(() async {
    return await getReports();
  }, options: AsyncSignalOptions(dependencies: [database]));

  Future<List<ClassReport>> getReports() async {
    databaseReportsList.clear();
    if (database.value.value != null) {
      databaseReportsList.addAll(await database.value.value!.query(tableName));
    }

    reportsList.clear();
    if (databaseReportsList.isNotEmpty) {
      for (var databaseReport in databaseReportsList) {
        reportsList.add(ClassReport.fromMap(databaseReport));
      }
    }

    locationsList.clear();
    unpayedReportsCount.value = 0;
    if (reportsList.isNotEmpty) {
      for (var report in reportsList) {
        if (report.payed == 0) {
          unpayedReportsCount.value++;
        }
        locationsList.add(report.location);
      }
    }

    return reportsList;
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
