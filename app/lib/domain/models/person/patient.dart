import 'package:logging/logging.dart';
import 'package:uuid/uuid.dart';

import '../../../domain/models/location/address.dart';
import 'gp_practice.dart';
import 'person.dart';

final class Patient implements Person {
  Patient._({
    required this.id,
    this.name,
    this.age,
    this.dateOfBirth,
    this.gpPractice,
    this.homeAddress,
  });

  Patient({
    this.name,
    this.age,
    this.dateOfBirth,
    this.gpPractice,
    this.homeAddress,
  }) : id = Uuid().v4();

  Patient copyWith({
    String? name,
    int? age,
    DateTime? dateOfBirth,
    GPPractice? gpPractice,
    Address? homeAddress,
  }) {
    _log.finer('Current ID: $id');
    return Patient._(
      id: id,
      name: name ?? this.name,
      age: age ?? this.age,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      gpPractice: gpPractice ?? this.gpPractice,
      homeAddress: homeAddress ?? this.homeAddress,
    );
  }

  factory Patient.fromJson(Map<String, dynamic> json) => Patient(
    name: json['name'],
    age: json['age'],
    dateOfBirth: (json['dateOfBirth'] == null)
        ? null
        : DateTime.tryParse(json['dateOfBirth']),
    homeAddress: (json['homeAddress'] == null)
        ? null
        : Address.tryParse(json['homeAddress']),
    gpPractice: (json['gpPractice'] == null)
        ? null
        : GPPractice.tryParse(json['gpPractice']),
  );

  @override
  bool operator ==(Object other) =>
      (other is Patient) &&
      (other.id == id) &&
      (other.name == name) &&
      (other.age == age) &&
      (other.dateOfBirth == dateOfBirth) &&
      (other.gpPractice == gpPractice) &&
      (other.homeAddress == homeAddress);

  @override
  String? name;

  /// Person's age in integer years.
  int? age;

  /// Person's date of birth, usually displayed in the dd/mm/yyyy format.
  DateTime? dateOfBirth;

  GPPractice? gpPractice;

  @override
  int get hashCode =>
      Object.hashAll([id, name, age, dateOfBirth, homeAddress, gpPractice]);

  Address? homeAddress;

  final String id;

  Logger get _log {
    final Logger log = Logger('Patient');
    log.level = Level.ALL;
    return log;
  }

  Map<String, dynamic> toJson() => {
    "name": name,
    "age": age,
    "dateOfBirth": dateOfBirth == null
        ? null
        : '${dateOfBirth!.year}-${dateOfBirth!.month}-${dateOfBirth!.day}',
    "homeAddress": homeAddress,
    "gpPractice": gpPractice?.toJson(),
  };

  @override
  String toString() =>
      'Patient(name: $name, age: $age, DOB: $dateOfBirth, GP practice: $gpPractice, home address: $homeAddress)';
}
