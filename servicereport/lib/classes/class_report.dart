import 'dart:typed_data';

import 'package:servicereport/signals/signal_sqflite.dart';

class ClassReport {
  int id = 0;
  String date = DateTime.now().toIso8601String();
  String location = 'none';
  String description = 'none';
  int duration = 0;
  int price = 0;
  int payed = 0;
  Uint8List? signature;

  ClassReport();

  ClassReport.create(
    this.id,
    this.date,
    this.location,
    this.description,
    this.duration,
    this.price,
    this.payed,
  );

  ClassReport.fromMap(Map<String, Object?> map)
    : id = map[reportsIdColumn] as int,
      date = map[dateColumn] as String,
      location = map[reportsLocationColumn] as String,
      description = map[reportsDescriptionColumn] as String,
      duration = map[durationColumn] as int,
      price = map[priceColumn] as int,
      payed = map[payedColumn] as int,
      signature = map[signatureColumn] as Uint8List?;

  Map<String, Object?> toMap() {
    return <String, Object?>{
      dateColumn: date,
      reportsLocationColumn: location,
      reportsDescriptionColumn: description,
      durationColumn: duration,
      priceColumn: price,
      payedColumn: payed,
      signatureColumn: signature,
    };
  }

  void setId(int id) {
    this.id = id;
  }

  void setDate(String date) {
    this.date = date;
  }

  void setLocation(String location) {
    this.location = location;
  }

  void setDescription(String description) {
    this.description = description;
  }

  void setDuration(int duration) {
    this.duration = duration;
  }

  void setPrice(int price) {
    this.price = price;
  }

  void setPayed(int payed) {
    this.payed = payed;
  }

  void setSignature(Uint8List signature) {
    this.signature = signature;
  }
}
