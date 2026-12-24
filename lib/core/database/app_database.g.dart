// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $VehiclesTable extends Vehicles with TableInfo<$VehiclesTable, Vehicle> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $VehiclesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _makeMeta = const VerificationMeta('make');
  @override
  late final GeneratedColumn<String> make = GeneratedColumn<String>(
    'make',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _modelMeta = const VerificationMeta('model');
  @override
  late final GeneratedColumn<String> model = GeneratedColumn<String>(
    'model',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _yearMeta = const VerificationMeta('year');
  @override
  late final GeneratedColumn<int> year = GeneratedColumn<int>(
    'year',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _vinMeta = const VerificationMeta('vin');
  @override
  late final GeneratedColumn<String> vin = GeneratedColumn<String>(
    'vin',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _engineMeta = const VerificationMeta('engine');
  @override
  late final GeneratedColumn<String> engine = GeneratedColumn<String>(
    'engine',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _transmissionMeta = const VerificationMeta(
    'transmission',
  );
  @override
  late final GeneratedColumn<String> transmission = GeneratedColumn<String>(
    'transmission',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _drivetrainMeta = const VerificationMeta(
    'drivetrain',
  );
  @override
  late final GeneratedColumn<String> drivetrain = GeneratedColumn<String>(
    'drivetrain',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtUtcMsMeta = const VerificationMeta(
    'createdAtUtcMs',
  );
  @override
  late final GeneratedColumn<int> createdAtUtcMs = GeneratedColumn<int>(
    'created_at_utc_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    make,
    model,
    year,
    vin,
    engine,
    transmission,
    drivetrain,
    notes,
    createdAtUtcMs,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'vehicles';
  @override
  VerificationContext validateIntegrity(
    Insertable<Vehicle> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('make')) {
      context.handle(
        _makeMeta,
        make.isAcceptableOrUnknown(data['make']!, _makeMeta),
      );
    } else if (isInserting) {
      context.missing(_makeMeta);
    }
    if (data.containsKey('model')) {
      context.handle(
        _modelMeta,
        model.isAcceptableOrUnknown(data['model']!, _modelMeta),
      );
    } else if (isInserting) {
      context.missing(_modelMeta);
    }
    if (data.containsKey('year')) {
      context.handle(
        _yearMeta,
        year.isAcceptableOrUnknown(data['year']!, _yearMeta),
      );
    } else if (isInserting) {
      context.missing(_yearMeta);
    }
    if (data.containsKey('vin')) {
      context.handle(
        _vinMeta,
        vin.isAcceptableOrUnknown(data['vin']!, _vinMeta),
      );
    }
    if (data.containsKey('engine')) {
      context.handle(
        _engineMeta,
        engine.isAcceptableOrUnknown(data['engine']!, _engineMeta),
      );
    } else if (isInserting) {
      context.missing(_engineMeta);
    }
    if (data.containsKey('transmission')) {
      context.handle(
        _transmissionMeta,
        transmission.isAcceptableOrUnknown(
          data['transmission']!,
          _transmissionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_transmissionMeta);
    }
    if (data.containsKey('drivetrain')) {
      context.handle(
        _drivetrainMeta,
        drivetrain.isAcceptableOrUnknown(data['drivetrain']!, _drivetrainMeta),
      );
    } else if (isInserting) {
      context.missing(_drivetrainMeta);
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('created_at_utc_ms')) {
      context.handle(
        _createdAtUtcMsMeta,
        createdAtUtcMs.isAcceptableOrUnknown(
          data['created_at_utc_ms']!,
          _createdAtUtcMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtUtcMsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Vehicle map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Vehicle(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      make: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}make'],
      )!,
      model: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}model'],
      )!,
      year: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}year'],
      )!,
      vin: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}vin'],
      ),
      engine: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}engine'],
      )!,
      transmission: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}transmission'],
      )!,
      drivetrain: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}drivetrain'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      createdAtUtcMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_utc_ms'],
      )!,
    );
  }

  @override
  $VehiclesTable createAlias(String alias) {
    return $VehiclesTable(attachedDatabase, alias);
  }
}

class Vehicle extends DataClass implements Insertable<Vehicle> {
  final int id;
  final String name;
  final String make;
  final String model;
  final int year;
  final String? vin;
  final String engine;
  final String transmission;
  final String drivetrain;
  final String? notes;
  final int createdAtUtcMs;
  const Vehicle({
    required this.id,
    required this.name,
    required this.make,
    required this.model,
    required this.year,
    this.vin,
    required this.engine,
    required this.transmission,
    required this.drivetrain,
    this.notes,
    required this.createdAtUtcMs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['make'] = Variable<String>(make);
    map['model'] = Variable<String>(model);
    map['year'] = Variable<int>(year);
    if (!nullToAbsent || vin != null) {
      map['vin'] = Variable<String>(vin);
    }
    map['engine'] = Variable<String>(engine);
    map['transmission'] = Variable<String>(transmission);
    map['drivetrain'] = Variable<String>(drivetrain);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['created_at_utc_ms'] = Variable<int>(createdAtUtcMs);
    return map;
  }

  VehiclesCompanion toCompanion(bool nullToAbsent) {
    return VehiclesCompanion(
      id: Value(id),
      name: Value(name),
      make: Value(make),
      model: Value(model),
      year: Value(year),
      vin: vin == null && nullToAbsent ? const Value.absent() : Value(vin),
      engine: Value(engine),
      transmission: Value(transmission),
      drivetrain: Value(drivetrain),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      createdAtUtcMs: Value(createdAtUtcMs),
    );
  }

  factory Vehicle.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Vehicle(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      make: serializer.fromJson<String>(json['make']),
      model: serializer.fromJson<String>(json['model']),
      year: serializer.fromJson<int>(json['year']),
      vin: serializer.fromJson<String?>(json['vin']),
      engine: serializer.fromJson<String>(json['engine']),
      transmission: serializer.fromJson<String>(json['transmission']),
      drivetrain: serializer.fromJson<String>(json['drivetrain']),
      notes: serializer.fromJson<String?>(json['notes']),
      createdAtUtcMs: serializer.fromJson<int>(json['createdAtUtcMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'make': serializer.toJson<String>(make),
      'model': serializer.toJson<String>(model),
      'year': serializer.toJson<int>(year),
      'vin': serializer.toJson<String?>(vin),
      'engine': serializer.toJson<String>(engine),
      'transmission': serializer.toJson<String>(transmission),
      'drivetrain': serializer.toJson<String>(drivetrain),
      'notes': serializer.toJson<String?>(notes),
      'createdAtUtcMs': serializer.toJson<int>(createdAtUtcMs),
    };
  }

  Vehicle copyWith({
    int? id,
    String? name,
    String? make,
    String? model,
    int? year,
    Value<String?> vin = const Value.absent(),
    String? engine,
    String? transmission,
    String? drivetrain,
    Value<String?> notes = const Value.absent(),
    int? createdAtUtcMs,
  }) => Vehicle(
    id: id ?? this.id,
    name: name ?? this.name,
    make: make ?? this.make,
    model: model ?? this.model,
    year: year ?? this.year,
    vin: vin.present ? vin.value : this.vin,
    engine: engine ?? this.engine,
    transmission: transmission ?? this.transmission,
    drivetrain: drivetrain ?? this.drivetrain,
    notes: notes.present ? notes.value : this.notes,
    createdAtUtcMs: createdAtUtcMs ?? this.createdAtUtcMs,
  );
  Vehicle copyWithCompanion(VehiclesCompanion data) {
    return Vehicle(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      make: data.make.present ? data.make.value : this.make,
      model: data.model.present ? data.model.value : this.model,
      year: data.year.present ? data.year.value : this.year,
      vin: data.vin.present ? data.vin.value : this.vin,
      engine: data.engine.present ? data.engine.value : this.engine,
      transmission: data.transmission.present
          ? data.transmission.value
          : this.transmission,
      drivetrain: data.drivetrain.present
          ? data.drivetrain.value
          : this.drivetrain,
      notes: data.notes.present ? data.notes.value : this.notes,
      createdAtUtcMs: data.createdAtUtcMs.present
          ? data.createdAtUtcMs.value
          : this.createdAtUtcMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Vehicle(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('make: $make, ')
          ..write('model: $model, ')
          ..write('year: $year, ')
          ..write('vin: $vin, ')
          ..write('engine: $engine, ')
          ..write('transmission: $transmission, ')
          ..write('drivetrain: $drivetrain, ')
          ..write('notes: $notes, ')
          ..write('createdAtUtcMs: $createdAtUtcMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    make,
    model,
    year,
    vin,
    engine,
    transmission,
    drivetrain,
    notes,
    createdAtUtcMs,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Vehicle &&
          other.id == this.id &&
          other.name == this.name &&
          other.make == this.make &&
          other.model == this.model &&
          other.year == this.year &&
          other.vin == this.vin &&
          other.engine == this.engine &&
          other.transmission == this.transmission &&
          other.drivetrain == this.drivetrain &&
          other.notes == this.notes &&
          other.createdAtUtcMs == this.createdAtUtcMs);
}

class VehiclesCompanion extends UpdateCompanion<Vehicle> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> make;
  final Value<String> model;
  final Value<int> year;
  final Value<String?> vin;
  final Value<String> engine;
  final Value<String> transmission;
  final Value<String> drivetrain;
  final Value<String?> notes;
  final Value<int> createdAtUtcMs;
  const VehiclesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.make = const Value.absent(),
    this.model = const Value.absent(),
    this.year = const Value.absent(),
    this.vin = const Value.absent(),
    this.engine = const Value.absent(),
    this.transmission = const Value.absent(),
    this.drivetrain = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAtUtcMs = const Value.absent(),
  });
  VehiclesCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required String make,
    required String model,
    required int year,
    this.vin = const Value.absent(),
    required String engine,
    required String transmission,
    required String drivetrain,
    this.notes = const Value.absent(),
    required int createdAtUtcMs,
  }) : name = Value(name),
       make = Value(make),
       model = Value(model),
       year = Value(year),
       engine = Value(engine),
       transmission = Value(transmission),
       drivetrain = Value(drivetrain),
       createdAtUtcMs = Value(createdAtUtcMs);
  static Insertable<Vehicle> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? make,
    Expression<String>? model,
    Expression<int>? year,
    Expression<String>? vin,
    Expression<String>? engine,
    Expression<String>? transmission,
    Expression<String>? drivetrain,
    Expression<String>? notes,
    Expression<int>? createdAtUtcMs,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (make != null) 'make': make,
      if (model != null) 'model': model,
      if (year != null) 'year': year,
      if (vin != null) 'vin': vin,
      if (engine != null) 'engine': engine,
      if (transmission != null) 'transmission': transmission,
      if (drivetrain != null) 'drivetrain': drivetrain,
      if (notes != null) 'notes': notes,
      if (createdAtUtcMs != null) 'created_at_utc_ms': createdAtUtcMs,
    });
  }

  VehiclesCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? make,
    Value<String>? model,
    Value<int>? year,
    Value<String?>? vin,
    Value<String>? engine,
    Value<String>? transmission,
    Value<String>? drivetrain,
    Value<String?>? notes,
    Value<int>? createdAtUtcMs,
  }) {
    return VehiclesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      make: make ?? this.make,
      model: model ?? this.model,
      year: year ?? this.year,
      vin: vin ?? this.vin,
      engine: engine ?? this.engine,
      transmission: transmission ?? this.transmission,
      drivetrain: drivetrain ?? this.drivetrain,
      notes: notes ?? this.notes,
      createdAtUtcMs: createdAtUtcMs ?? this.createdAtUtcMs,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (make.present) {
      map['make'] = Variable<String>(make.value);
    }
    if (model.present) {
      map['model'] = Variable<String>(model.value);
    }
    if (year.present) {
      map['year'] = Variable<int>(year.value);
    }
    if (vin.present) {
      map['vin'] = Variable<String>(vin.value);
    }
    if (engine.present) {
      map['engine'] = Variable<String>(engine.value);
    }
    if (transmission.present) {
      map['transmission'] = Variable<String>(transmission.value);
    }
    if (drivetrain.present) {
      map['drivetrain'] = Variable<String>(drivetrain.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (createdAtUtcMs.present) {
      map['created_at_utc_ms'] = Variable<int>(createdAtUtcMs.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('VehiclesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('make: $make, ')
          ..write('model: $model, ')
          ..write('year: $year, ')
          ..write('vin: $vin, ')
          ..write('engine: $engine, ')
          ..write('transmission: $transmission, ')
          ..write('drivetrain: $drivetrain, ')
          ..write('notes: $notes, ')
          ..write('createdAtUtcMs: $createdAtUtcMs')
          ..write(')'))
        .toString();
  }
}

class $VehicleComponentsTable extends VehicleComponents
    with TableInfo<$VehicleComponentsTable, VehicleComponent> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $VehicleComponentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _vehicleIdMeta = const VerificationMeta(
    'vehicleId',
  );
  @override
  late final GeneratedColumn<int> vehicleId = GeneratedColumn<int>(
    'vehicle_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES vehicles (id)',
    ),
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _detailsMeta = const VerificationMeta(
    'details',
  );
  @override
  late final GeneratedColumn<String> details = GeneratedColumn<String>(
    'details',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _installedAtUtcMsMeta = const VerificationMeta(
    'installedAtUtcMs',
  );
  @override
  late final GeneratedColumn<int> installedAtUtcMs = GeneratedColumn<int>(
    'installed_at_utc_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _installedOdometerKmMeta =
      const VerificationMeta('installedOdometerKm');
  @override
  late final GeneratedColumn<int> installedOdometerKm = GeneratedColumn<int>(
    'installed_odometer_km',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _costMinorMeta = const VerificationMeta(
    'costMinor',
  );
  @override
  late final GeneratedColumn<int> costMinor = GeneratedColumn<int>(
    'cost_minor',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtUtcMsMeta = const VerificationMeta(
    'createdAtUtcMs',
  );
  @override
  late final GeneratedColumn<int> createdAtUtcMs = GeneratedColumn<int>(
    'created_at_utc_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    vehicleId,
    kind,
    name,
    details,
    installedAtUtcMs,
    installedOdometerKm,
    costMinor,
    note,
    createdAtUtcMs,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'vehicle_components';
  @override
  VerificationContext validateIntegrity(
    Insertable<VehicleComponent> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('vehicle_id')) {
      context.handle(
        _vehicleIdMeta,
        vehicleId.isAcceptableOrUnknown(data['vehicle_id']!, _vehicleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_vehicleIdMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('details')) {
      context.handle(
        _detailsMeta,
        details.isAcceptableOrUnknown(data['details']!, _detailsMeta),
      );
    }
    if (data.containsKey('installed_at_utc_ms')) {
      context.handle(
        _installedAtUtcMsMeta,
        installedAtUtcMs.isAcceptableOrUnknown(
          data['installed_at_utc_ms']!,
          _installedAtUtcMsMeta,
        ),
      );
    }
    if (data.containsKey('installed_odometer_km')) {
      context.handle(
        _installedOdometerKmMeta,
        installedOdometerKm.isAcceptableOrUnknown(
          data['installed_odometer_km']!,
          _installedOdometerKmMeta,
        ),
      );
    }
    if (data.containsKey('cost_minor')) {
      context.handle(
        _costMinorMeta,
        costMinor.isAcceptableOrUnknown(data['cost_minor']!, _costMinorMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('created_at_utc_ms')) {
      context.handle(
        _createdAtUtcMsMeta,
        createdAtUtcMs.isAcceptableOrUnknown(
          data['created_at_utc_ms']!,
          _createdAtUtcMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtUtcMsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  VehicleComponent map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return VehicleComponent(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      vehicleId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}vehicle_id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      details: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}details'],
      ),
      installedAtUtcMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}installed_at_utc_ms'],
      ),
      installedOdometerKm: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}installed_odometer_km'],
      ),
      costMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cost_minor'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      createdAtUtcMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_utc_ms'],
      )!,
    );
  }

  @override
  $VehicleComponentsTable createAlias(String alias) {
    return $VehicleComponentsTable(attachedDatabase, alias);
  }
}

class VehicleComponent extends DataClass
    implements Insertable<VehicleComponent> {
  final int id;
  final int vehicleId;
  final String kind;
  final String name;
  final String? details;
  final int? installedAtUtcMs;
  final int? installedOdometerKm;
  final int? costMinor;
  final String? note;
  final int createdAtUtcMs;
  const VehicleComponent({
    required this.id,
    required this.vehicleId,
    required this.kind,
    required this.name,
    this.details,
    this.installedAtUtcMs,
    this.installedOdometerKm,
    this.costMinor,
    this.note,
    required this.createdAtUtcMs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['vehicle_id'] = Variable<int>(vehicleId);
    map['kind'] = Variable<String>(kind);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || details != null) {
      map['details'] = Variable<String>(details);
    }
    if (!nullToAbsent || installedAtUtcMs != null) {
      map['installed_at_utc_ms'] = Variable<int>(installedAtUtcMs);
    }
    if (!nullToAbsent || installedOdometerKm != null) {
      map['installed_odometer_km'] = Variable<int>(installedOdometerKm);
    }
    if (!nullToAbsent || costMinor != null) {
      map['cost_minor'] = Variable<int>(costMinor);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['created_at_utc_ms'] = Variable<int>(createdAtUtcMs);
    return map;
  }

  VehicleComponentsCompanion toCompanion(bool nullToAbsent) {
    return VehicleComponentsCompanion(
      id: Value(id),
      vehicleId: Value(vehicleId),
      kind: Value(kind),
      name: Value(name),
      details: details == null && nullToAbsent
          ? const Value.absent()
          : Value(details),
      installedAtUtcMs: installedAtUtcMs == null && nullToAbsent
          ? const Value.absent()
          : Value(installedAtUtcMs),
      installedOdometerKm: installedOdometerKm == null && nullToAbsent
          ? const Value.absent()
          : Value(installedOdometerKm),
      costMinor: costMinor == null && nullToAbsent
          ? const Value.absent()
          : Value(costMinor),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      createdAtUtcMs: Value(createdAtUtcMs),
    );
  }

  factory VehicleComponent.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return VehicleComponent(
      id: serializer.fromJson<int>(json['id']),
      vehicleId: serializer.fromJson<int>(json['vehicleId']),
      kind: serializer.fromJson<String>(json['kind']),
      name: serializer.fromJson<String>(json['name']),
      details: serializer.fromJson<String?>(json['details']),
      installedAtUtcMs: serializer.fromJson<int?>(json['installedAtUtcMs']),
      installedOdometerKm: serializer.fromJson<int?>(
        json['installedOdometerKm'],
      ),
      costMinor: serializer.fromJson<int?>(json['costMinor']),
      note: serializer.fromJson<String?>(json['note']),
      createdAtUtcMs: serializer.fromJson<int>(json['createdAtUtcMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'vehicleId': serializer.toJson<int>(vehicleId),
      'kind': serializer.toJson<String>(kind),
      'name': serializer.toJson<String>(name),
      'details': serializer.toJson<String?>(details),
      'installedAtUtcMs': serializer.toJson<int?>(installedAtUtcMs),
      'installedOdometerKm': serializer.toJson<int?>(installedOdometerKm),
      'costMinor': serializer.toJson<int?>(costMinor),
      'note': serializer.toJson<String?>(note),
      'createdAtUtcMs': serializer.toJson<int>(createdAtUtcMs),
    };
  }

  VehicleComponent copyWith({
    int? id,
    int? vehicleId,
    String? kind,
    String? name,
    Value<String?> details = const Value.absent(),
    Value<int?> installedAtUtcMs = const Value.absent(),
    Value<int?> installedOdometerKm = const Value.absent(),
    Value<int?> costMinor = const Value.absent(),
    Value<String?> note = const Value.absent(),
    int? createdAtUtcMs,
  }) => VehicleComponent(
    id: id ?? this.id,
    vehicleId: vehicleId ?? this.vehicleId,
    kind: kind ?? this.kind,
    name: name ?? this.name,
    details: details.present ? details.value : this.details,
    installedAtUtcMs: installedAtUtcMs.present
        ? installedAtUtcMs.value
        : this.installedAtUtcMs,
    installedOdometerKm: installedOdometerKm.present
        ? installedOdometerKm.value
        : this.installedOdometerKm,
    costMinor: costMinor.present ? costMinor.value : this.costMinor,
    note: note.present ? note.value : this.note,
    createdAtUtcMs: createdAtUtcMs ?? this.createdAtUtcMs,
  );
  VehicleComponent copyWithCompanion(VehicleComponentsCompanion data) {
    return VehicleComponent(
      id: data.id.present ? data.id.value : this.id,
      vehicleId: data.vehicleId.present ? data.vehicleId.value : this.vehicleId,
      kind: data.kind.present ? data.kind.value : this.kind,
      name: data.name.present ? data.name.value : this.name,
      details: data.details.present ? data.details.value : this.details,
      installedAtUtcMs: data.installedAtUtcMs.present
          ? data.installedAtUtcMs.value
          : this.installedAtUtcMs,
      installedOdometerKm: data.installedOdometerKm.present
          ? data.installedOdometerKm.value
          : this.installedOdometerKm,
      costMinor: data.costMinor.present ? data.costMinor.value : this.costMinor,
      note: data.note.present ? data.note.value : this.note,
      createdAtUtcMs: data.createdAtUtcMs.present
          ? data.createdAtUtcMs.value
          : this.createdAtUtcMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('VehicleComponent(')
          ..write('id: $id, ')
          ..write('vehicleId: $vehicleId, ')
          ..write('kind: $kind, ')
          ..write('name: $name, ')
          ..write('details: $details, ')
          ..write('installedAtUtcMs: $installedAtUtcMs, ')
          ..write('installedOdometerKm: $installedOdometerKm, ')
          ..write('costMinor: $costMinor, ')
          ..write('note: $note, ')
          ..write('createdAtUtcMs: $createdAtUtcMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    vehicleId,
    kind,
    name,
    details,
    installedAtUtcMs,
    installedOdometerKm,
    costMinor,
    note,
    createdAtUtcMs,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is VehicleComponent &&
          other.id == this.id &&
          other.vehicleId == this.vehicleId &&
          other.kind == this.kind &&
          other.name == this.name &&
          other.details == this.details &&
          other.installedAtUtcMs == this.installedAtUtcMs &&
          other.installedOdometerKm == this.installedOdometerKm &&
          other.costMinor == this.costMinor &&
          other.note == this.note &&
          other.createdAtUtcMs == this.createdAtUtcMs);
}

class VehicleComponentsCompanion extends UpdateCompanion<VehicleComponent> {
  final Value<int> id;
  final Value<int> vehicleId;
  final Value<String> kind;
  final Value<String> name;
  final Value<String?> details;
  final Value<int?> installedAtUtcMs;
  final Value<int?> installedOdometerKm;
  final Value<int?> costMinor;
  final Value<String?> note;
  final Value<int> createdAtUtcMs;
  const VehicleComponentsCompanion({
    this.id = const Value.absent(),
    this.vehicleId = const Value.absent(),
    this.kind = const Value.absent(),
    this.name = const Value.absent(),
    this.details = const Value.absent(),
    this.installedAtUtcMs = const Value.absent(),
    this.installedOdometerKm = const Value.absent(),
    this.costMinor = const Value.absent(),
    this.note = const Value.absent(),
    this.createdAtUtcMs = const Value.absent(),
  });
  VehicleComponentsCompanion.insert({
    this.id = const Value.absent(),
    required int vehicleId,
    required String kind,
    required String name,
    this.details = const Value.absent(),
    this.installedAtUtcMs = const Value.absent(),
    this.installedOdometerKm = const Value.absent(),
    this.costMinor = const Value.absent(),
    this.note = const Value.absent(),
    required int createdAtUtcMs,
  }) : vehicleId = Value(vehicleId),
       kind = Value(kind),
       name = Value(name),
       createdAtUtcMs = Value(createdAtUtcMs);
  static Insertable<VehicleComponent> custom({
    Expression<int>? id,
    Expression<int>? vehicleId,
    Expression<String>? kind,
    Expression<String>? name,
    Expression<String>? details,
    Expression<int>? installedAtUtcMs,
    Expression<int>? installedOdometerKm,
    Expression<int>? costMinor,
    Expression<String>? note,
    Expression<int>? createdAtUtcMs,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (vehicleId != null) 'vehicle_id': vehicleId,
      if (kind != null) 'kind': kind,
      if (name != null) 'name': name,
      if (details != null) 'details': details,
      if (installedAtUtcMs != null) 'installed_at_utc_ms': installedAtUtcMs,
      if (installedOdometerKm != null)
        'installed_odometer_km': installedOdometerKm,
      if (costMinor != null) 'cost_minor': costMinor,
      if (note != null) 'note': note,
      if (createdAtUtcMs != null) 'created_at_utc_ms': createdAtUtcMs,
    });
  }

  VehicleComponentsCompanion copyWith({
    Value<int>? id,
    Value<int>? vehicleId,
    Value<String>? kind,
    Value<String>? name,
    Value<String?>? details,
    Value<int?>? installedAtUtcMs,
    Value<int?>? installedOdometerKm,
    Value<int?>? costMinor,
    Value<String?>? note,
    Value<int>? createdAtUtcMs,
  }) {
    return VehicleComponentsCompanion(
      id: id ?? this.id,
      vehicleId: vehicleId ?? this.vehicleId,
      kind: kind ?? this.kind,
      name: name ?? this.name,
      details: details ?? this.details,
      installedAtUtcMs: installedAtUtcMs ?? this.installedAtUtcMs,
      installedOdometerKm: installedOdometerKm ?? this.installedOdometerKm,
      costMinor: costMinor ?? this.costMinor,
      note: note ?? this.note,
      createdAtUtcMs: createdAtUtcMs ?? this.createdAtUtcMs,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (vehicleId.present) {
      map['vehicle_id'] = Variable<int>(vehicleId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (details.present) {
      map['details'] = Variable<String>(details.value);
    }
    if (installedAtUtcMs.present) {
      map['installed_at_utc_ms'] = Variable<int>(installedAtUtcMs.value);
    }
    if (installedOdometerKm.present) {
      map['installed_odometer_km'] = Variable<int>(installedOdometerKm.value);
    }
    if (costMinor.present) {
      map['cost_minor'] = Variable<int>(costMinor.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (createdAtUtcMs.present) {
      map['created_at_utc_ms'] = Variable<int>(createdAtUtcMs.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('VehicleComponentsCompanion(')
          ..write('id: $id, ')
          ..write('vehicleId: $vehicleId, ')
          ..write('kind: $kind, ')
          ..write('name: $name, ')
          ..write('details: $details, ')
          ..write('installedAtUtcMs: $installedAtUtcMs, ')
          ..write('installedOdometerKm: $installedOdometerKm, ')
          ..write('costMinor: $costMinor, ')
          ..write('note: $note, ')
          ..write('createdAtUtcMs: $createdAtUtcMs')
          ..write(')'))
        .toString();
  }
}

class $OdometerRecordsTable extends OdometerRecords
    with TableInfo<$OdometerRecordsTable, OdometerRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OdometerRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _vehicleIdMeta = const VerificationMeta(
    'vehicleId',
  );
  @override
  late final GeneratedColumn<int> vehicleId = GeneratedColumn<int>(
    'vehicle_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES vehicles (id)',
    ),
  );
  static const VerificationMeta _odometerKmMeta = const VerificationMeta(
    'odometerKm',
  );
  @override
  late final GeneratedColumn<int> odometerKm = GeneratedColumn<int>(
    'odometer_km',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _recordedAtUtcMsMeta = const VerificationMeta(
    'recordedAtUtcMs',
  );
  @override
  late final GeneratedColumn<int> recordedAtUtcMs = GeneratedColumn<int>(
    'recorded_at_utc_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    vehicleId,
    odometerKm,
    recordedAtUtcMs,
    source,
    note,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'odometer_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<OdometerRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('vehicle_id')) {
      context.handle(
        _vehicleIdMeta,
        vehicleId.isAcceptableOrUnknown(data['vehicle_id']!, _vehicleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_vehicleIdMeta);
    }
    if (data.containsKey('odometer_km')) {
      context.handle(
        _odometerKmMeta,
        odometerKm.isAcceptableOrUnknown(data['odometer_km']!, _odometerKmMeta),
      );
    } else if (isInserting) {
      context.missing(_odometerKmMeta);
    }
    if (data.containsKey('recorded_at_utc_ms')) {
      context.handle(
        _recordedAtUtcMsMeta,
        recordedAtUtcMs.isAcceptableOrUnknown(
          data['recorded_at_utc_ms']!,
          _recordedAtUtcMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_recordedAtUtcMsMeta);
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  OdometerRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OdometerRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      vehicleId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}vehicle_id'],
      )!,
      odometerKm: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}odometer_km'],
      )!,
      recordedAtUtcMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}recorded_at_utc_ms'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
    );
  }

  @override
  $OdometerRecordsTable createAlias(String alias) {
    return $OdometerRecordsTable(attachedDatabase, alias);
  }
}

class OdometerRecord extends DataClass implements Insertable<OdometerRecord> {
  final int id;
  final int vehicleId;
  final int odometerKm;
  final int recordedAtUtcMs;
  final String source;
  final String? note;
  const OdometerRecord({
    required this.id,
    required this.vehicleId,
    required this.odometerKm,
    required this.recordedAtUtcMs,
    required this.source,
    this.note,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['vehicle_id'] = Variable<int>(vehicleId);
    map['odometer_km'] = Variable<int>(odometerKm);
    map['recorded_at_utc_ms'] = Variable<int>(recordedAtUtcMs);
    map['source'] = Variable<String>(source);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    return map;
  }

  OdometerRecordsCompanion toCompanion(bool nullToAbsent) {
    return OdometerRecordsCompanion(
      id: Value(id),
      vehicleId: Value(vehicleId),
      odometerKm: Value(odometerKm),
      recordedAtUtcMs: Value(recordedAtUtcMs),
      source: Value(source),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
    );
  }

  factory OdometerRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OdometerRecord(
      id: serializer.fromJson<int>(json['id']),
      vehicleId: serializer.fromJson<int>(json['vehicleId']),
      odometerKm: serializer.fromJson<int>(json['odometerKm']),
      recordedAtUtcMs: serializer.fromJson<int>(json['recordedAtUtcMs']),
      source: serializer.fromJson<String>(json['source']),
      note: serializer.fromJson<String?>(json['note']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'vehicleId': serializer.toJson<int>(vehicleId),
      'odometerKm': serializer.toJson<int>(odometerKm),
      'recordedAtUtcMs': serializer.toJson<int>(recordedAtUtcMs),
      'source': serializer.toJson<String>(source),
      'note': serializer.toJson<String?>(note),
    };
  }

  OdometerRecord copyWith({
    int? id,
    int? vehicleId,
    int? odometerKm,
    int? recordedAtUtcMs,
    String? source,
    Value<String?> note = const Value.absent(),
  }) => OdometerRecord(
    id: id ?? this.id,
    vehicleId: vehicleId ?? this.vehicleId,
    odometerKm: odometerKm ?? this.odometerKm,
    recordedAtUtcMs: recordedAtUtcMs ?? this.recordedAtUtcMs,
    source: source ?? this.source,
    note: note.present ? note.value : this.note,
  );
  OdometerRecord copyWithCompanion(OdometerRecordsCompanion data) {
    return OdometerRecord(
      id: data.id.present ? data.id.value : this.id,
      vehicleId: data.vehicleId.present ? data.vehicleId.value : this.vehicleId,
      odometerKm: data.odometerKm.present
          ? data.odometerKm.value
          : this.odometerKm,
      recordedAtUtcMs: data.recordedAtUtcMs.present
          ? data.recordedAtUtcMs.value
          : this.recordedAtUtcMs,
      source: data.source.present ? data.source.value : this.source,
      note: data.note.present ? data.note.value : this.note,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OdometerRecord(')
          ..write('id: $id, ')
          ..write('vehicleId: $vehicleId, ')
          ..write('odometerKm: $odometerKm, ')
          ..write('recordedAtUtcMs: $recordedAtUtcMs, ')
          ..write('source: $source, ')
          ..write('note: $note')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, vehicleId, odometerKm, recordedAtUtcMs, source, note);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OdometerRecord &&
          other.id == this.id &&
          other.vehicleId == this.vehicleId &&
          other.odometerKm == this.odometerKm &&
          other.recordedAtUtcMs == this.recordedAtUtcMs &&
          other.source == this.source &&
          other.note == this.note);
}

class OdometerRecordsCompanion extends UpdateCompanion<OdometerRecord> {
  final Value<int> id;
  final Value<int> vehicleId;
  final Value<int> odometerKm;
  final Value<int> recordedAtUtcMs;
  final Value<String> source;
  final Value<String?> note;
  const OdometerRecordsCompanion({
    this.id = const Value.absent(),
    this.vehicleId = const Value.absent(),
    this.odometerKm = const Value.absent(),
    this.recordedAtUtcMs = const Value.absent(),
    this.source = const Value.absent(),
    this.note = const Value.absent(),
  });
  OdometerRecordsCompanion.insert({
    this.id = const Value.absent(),
    required int vehicleId,
    required int odometerKm,
    required int recordedAtUtcMs,
    required String source,
    this.note = const Value.absent(),
  }) : vehicleId = Value(vehicleId),
       odometerKm = Value(odometerKm),
       recordedAtUtcMs = Value(recordedAtUtcMs),
       source = Value(source);
  static Insertable<OdometerRecord> custom({
    Expression<int>? id,
    Expression<int>? vehicleId,
    Expression<int>? odometerKm,
    Expression<int>? recordedAtUtcMs,
    Expression<String>? source,
    Expression<String>? note,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (vehicleId != null) 'vehicle_id': vehicleId,
      if (odometerKm != null) 'odometer_km': odometerKm,
      if (recordedAtUtcMs != null) 'recorded_at_utc_ms': recordedAtUtcMs,
      if (source != null) 'source': source,
      if (note != null) 'note': note,
    });
  }

  OdometerRecordsCompanion copyWith({
    Value<int>? id,
    Value<int>? vehicleId,
    Value<int>? odometerKm,
    Value<int>? recordedAtUtcMs,
    Value<String>? source,
    Value<String?>? note,
  }) {
    return OdometerRecordsCompanion(
      id: id ?? this.id,
      vehicleId: vehicleId ?? this.vehicleId,
      odometerKm: odometerKm ?? this.odometerKm,
      recordedAtUtcMs: recordedAtUtcMs ?? this.recordedAtUtcMs,
      source: source ?? this.source,
      note: note ?? this.note,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (vehicleId.present) {
      map['vehicle_id'] = Variable<int>(vehicleId.value);
    }
    if (odometerKm.present) {
      map['odometer_km'] = Variable<int>(odometerKm.value);
    }
    if (recordedAtUtcMs.present) {
      map['recorded_at_utc_ms'] = Variable<int>(recordedAtUtcMs.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OdometerRecordsCompanion(')
          ..write('id: $id, ')
          ..write('vehicleId: $vehicleId, ')
          ..write('odometerKm: $odometerKm, ')
          ..write('recordedAtUtcMs: $recordedAtUtcMs, ')
          ..write('source: $source, ')
          ..write('note: $note')
          ..write(')'))
        .toString();
  }
}

class $AdapterProfilesTable extends AdapterProfiles
    with TableInfo<$AdapterProfilesTable, AdapterProfile> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AdapterProfilesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _vehicleIdMeta = const VerificationMeta(
    'vehicleId',
  );
  @override
  late final GeneratedColumn<int> vehicleId = GeneratedColumn<int>(
    'vehicle_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES vehicles (id)',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _addressMeta = const VerificationMeta(
    'address',
  );
  @override
  late final GeneratedColumn<String> address = GeneratedColumn<String>(
    'address',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _protocolHintMeta = const VerificationMeta(
    'protocolHint',
  );
  @override
  late final GeneratedColumn<String> protocolHint = GeneratedColumn<String>(
    'protocol_hint',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtUtcMsMeta = const VerificationMeta(
    'createdAtUtcMs',
  );
  @override
  late final GeneratedColumn<int> createdAtUtcMs = GeneratedColumn<int>(
    'created_at_utc_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    vehicleId,
    name,
    address,
    protocolHint,
    createdAtUtcMs,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'adapter_profiles';
  @override
  VerificationContext validateIntegrity(
    Insertable<AdapterProfile> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('vehicle_id')) {
      context.handle(
        _vehicleIdMeta,
        vehicleId.isAcceptableOrUnknown(data['vehicle_id']!, _vehicleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_vehicleIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('address')) {
      context.handle(
        _addressMeta,
        address.isAcceptableOrUnknown(data['address']!, _addressMeta),
      );
    } else if (isInserting) {
      context.missing(_addressMeta);
    }
    if (data.containsKey('protocol_hint')) {
      context.handle(
        _protocolHintMeta,
        protocolHint.isAcceptableOrUnknown(
          data['protocol_hint']!,
          _protocolHintMeta,
        ),
      );
    }
    if (data.containsKey('created_at_utc_ms')) {
      context.handle(
        _createdAtUtcMsMeta,
        createdAtUtcMs.isAcceptableOrUnknown(
          data['created_at_utc_ms']!,
          _createdAtUtcMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtUtcMsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AdapterProfile map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AdapterProfile(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      vehicleId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}vehicle_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      address: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}address'],
      )!,
      protocolHint: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}protocol_hint'],
      ),
      createdAtUtcMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_utc_ms'],
      )!,
    );
  }

  @override
  $AdapterProfilesTable createAlias(String alias) {
    return $AdapterProfilesTable(attachedDatabase, alias);
  }
}

class AdapterProfile extends DataClass implements Insertable<AdapterProfile> {
  final int id;
  final int vehicleId;
  final String name;
  final String address;
  final String? protocolHint;
  final int createdAtUtcMs;
  const AdapterProfile({
    required this.id,
    required this.vehicleId,
    required this.name,
    required this.address,
    this.protocolHint,
    required this.createdAtUtcMs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['vehicle_id'] = Variable<int>(vehicleId);
    map['name'] = Variable<String>(name);
    map['address'] = Variable<String>(address);
    if (!nullToAbsent || protocolHint != null) {
      map['protocol_hint'] = Variable<String>(protocolHint);
    }
    map['created_at_utc_ms'] = Variable<int>(createdAtUtcMs);
    return map;
  }

  AdapterProfilesCompanion toCompanion(bool nullToAbsent) {
    return AdapterProfilesCompanion(
      id: Value(id),
      vehicleId: Value(vehicleId),
      name: Value(name),
      address: Value(address),
      protocolHint: protocolHint == null && nullToAbsent
          ? const Value.absent()
          : Value(protocolHint),
      createdAtUtcMs: Value(createdAtUtcMs),
    );
  }

  factory AdapterProfile.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AdapterProfile(
      id: serializer.fromJson<int>(json['id']),
      vehicleId: serializer.fromJson<int>(json['vehicleId']),
      name: serializer.fromJson<String>(json['name']),
      address: serializer.fromJson<String>(json['address']),
      protocolHint: serializer.fromJson<String?>(json['protocolHint']),
      createdAtUtcMs: serializer.fromJson<int>(json['createdAtUtcMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'vehicleId': serializer.toJson<int>(vehicleId),
      'name': serializer.toJson<String>(name),
      'address': serializer.toJson<String>(address),
      'protocolHint': serializer.toJson<String?>(protocolHint),
      'createdAtUtcMs': serializer.toJson<int>(createdAtUtcMs),
    };
  }

  AdapterProfile copyWith({
    int? id,
    int? vehicleId,
    String? name,
    String? address,
    Value<String?> protocolHint = const Value.absent(),
    int? createdAtUtcMs,
  }) => AdapterProfile(
    id: id ?? this.id,
    vehicleId: vehicleId ?? this.vehicleId,
    name: name ?? this.name,
    address: address ?? this.address,
    protocolHint: protocolHint.present ? protocolHint.value : this.protocolHint,
    createdAtUtcMs: createdAtUtcMs ?? this.createdAtUtcMs,
  );
  AdapterProfile copyWithCompanion(AdapterProfilesCompanion data) {
    return AdapterProfile(
      id: data.id.present ? data.id.value : this.id,
      vehicleId: data.vehicleId.present ? data.vehicleId.value : this.vehicleId,
      name: data.name.present ? data.name.value : this.name,
      address: data.address.present ? data.address.value : this.address,
      protocolHint: data.protocolHint.present
          ? data.protocolHint.value
          : this.protocolHint,
      createdAtUtcMs: data.createdAtUtcMs.present
          ? data.createdAtUtcMs.value
          : this.createdAtUtcMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AdapterProfile(')
          ..write('id: $id, ')
          ..write('vehicleId: $vehicleId, ')
          ..write('name: $name, ')
          ..write('address: $address, ')
          ..write('protocolHint: $protocolHint, ')
          ..write('createdAtUtcMs: $createdAtUtcMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, vehicleId, name, address, protocolHint, createdAtUtcMs);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AdapterProfile &&
          other.id == this.id &&
          other.vehicleId == this.vehicleId &&
          other.name == this.name &&
          other.address == this.address &&
          other.protocolHint == this.protocolHint &&
          other.createdAtUtcMs == this.createdAtUtcMs);
}

class AdapterProfilesCompanion extends UpdateCompanion<AdapterProfile> {
  final Value<int> id;
  final Value<int> vehicleId;
  final Value<String> name;
  final Value<String> address;
  final Value<String?> protocolHint;
  final Value<int> createdAtUtcMs;
  const AdapterProfilesCompanion({
    this.id = const Value.absent(),
    this.vehicleId = const Value.absent(),
    this.name = const Value.absent(),
    this.address = const Value.absent(),
    this.protocolHint = const Value.absent(),
    this.createdAtUtcMs = const Value.absent(),
  });
  AdapterProfilesCompanion.insert({
    this.id = const Value.absent(),
    required int vehicleId,
    required String name,
    required String address,
    this.protocolHint = const Value.absent(),
    required int createdAtUtcMs,
  }) : vehicleId = Value(vehicleId),
       name = Value(name),
       address = Value(address),
       createdAtUtcMs = Value(createdAtUtcMs);
  static Insertable<AdapterProfile> custom({
    Expression<int>? id,
    Expression<int>? vehicleId,
    Expression<String>? name,
    Expression<String>? address,
    Expression<String>? protocolHint,
    Expression<int>? createdAtUtcMs,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (vehicleId != null) 'vehicle_id': vehicleId,
      if (name != null) 'name': name,
      if (address != null) 'address': address,
      if (protocolHint != null) 'protocol_hint': protocolHint,
      if (createdAtUtcMs != null) 'created_at_utc_ms': createdAtUtcMs,
    });
  }

  AdapterProfilesCompanion copyWith({
    Value<int>? id,
    Value<int>? vehicleId,
    Value<String>? name,
    Value<String>? address,
    Value<String?>? protocolHint,
    Value<int>? createdAtUtcMs,
  }) {
    return AdapterProfilesCompanion(
      id: id ?? this.id,
      vehicleId: vehicleId ?? this.vehicleId,
      name: name ?? this.name,
      address: address ?? this.address,
      protocolHint: protocolHint ?? this.protocolHint,
      createdAtUtcMs: createdAtUtcMs ?? this.createdAtUtcMs,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (vehicleId.present) {
      map['vehicle_id'] = Variable<int>(vehicleId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (address.present) {
      map['address'] = Variable<String>(address.value);
    }
    if (protocolHint.present) {
      map['protocol_hint'] = Variable<String>(protocolHint.value);
    }
    if (createdAtUtcMs.present) {
      map['created_at_utc_ms'] = Variable<int>(createdAtUtcMs.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AdapterProfilesCompanion(')
          ..write('id: $id, ')
          ..write('vehicleId: $vehicleId, ')
          ..write('name: $name, ')
          ..write('address: $address, ')
          ..write('protocolHint: $protocolHint, ')
          ..write('createdAtUtcMs: $createdAtUtcMs')
          ..write(')'))
        .toString();
  }
}

class $ConnectionSessionsTable extends ConnectionSessions
    with TableInfo<$ConnectionSessionsTable, ConnectionSession> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ConnectionSessionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _vehicleIdMeta = const VerificationMeta(
    'vehicleId',
  );
  @override
  late final GeneratedColumn<int> vehicleId = GeneratedColumn<int>(
    'vehicle_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES vehicles (id)',
    ),
  );
  static const VerificationMeta _adapterProfileIdMeta = const VerificationMeta(
    'adapterProfileId',
  );
  @override
  late final GeneratedColumn<int> adapterProfileId = GeneratedColumn<int>(
    'adapter_profile_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _startedAtUtcMsMeta = const VerificationMeta(
    'startedAtUtcMs',
  );
  @override
  late final GeneratedColumn<int> startedAtUtcMs = GeneratedColumn<int>(
    'started_at_utc_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endedAtUtcMsMeta = const VerificationMeta(
    'endedAtUtcMs',
  );
  @override
  late final GeneratedColumn<int> endedAtUtcMs = GeneratedColumn<int>(
    'ended_at_utc_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _protocolMeta = const VerificationMeta(
    'protocol',
  );
  @override
  late final GeneratedColumn<String> protocol = GeneratedColumn<String>(
    'protocol',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _adapterVersionMeta = const VerificationMeta(
    'adapterVersion',
  );
  @override
  late final GeneratedColumn<String> adapterVersion = GeneratedColumn<String>(
    'adapter_version',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _errorMeta = const VerificationMeta('error');
  @override
  late final GeneratedColumn<String> error = GeneratedColumn<String>(
    'error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _demoMeta = const VerificationMeta('demo');
  @override
  late final GeneratedColumn<bool> demo = GeneratedColumn<bool>(
    'demo',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("demo" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    vehicleId,
    adapterProfileId,
    startedAtUtcMs,
    endedAtUtcMs,
    status,
    protocol,
    adapterVersion,
    error,
    demo,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'connection_sessions';
  @override
  VerificationContext validateIntegrity(
    Insertable<ConnectionSession> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('vehicle_id')) {
      context.handle(
        _vehicleIdMeta,
        vehicleId.isAcceptableOrUnknown(data['vehicle_id']!, _vehicleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_vehicleIdMeta);
    }
    if (data.containsKey('adapter_profile_id')) {
      context.handle(
        _adapterProfileIdMeta,
        adapterProfileId.isAcceptableOrUnknown(
          data['adapter_profile_id']!,
          _adapterProfileIdMeta,
        ),
      );
    }
    if (data.containsKey('started_at_utc_ms')) {
      context.handle(
        _startedAtUtcMsMeta,
        startedAtUtcMs.isAcceptableOrUnknown(
          data['started_at_utc_ms']!,
          _startedAtUtcMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_startedAtUtcMsMeta);
    }
    if (data.containsKey('ended_at_utc_ms')) {
      context.handle(
        _endedAtUtcMsMeta,
        endedAtUtcMs.isAcceptableOrUnknown(
          data['ended_at_utc_ms']!,
          _endedAtUtcMsMeta,
        ),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('protocol')) {
      context.handle(
        _protocolMeta,
        protocol.isAcceptableOrUnknown(data['protocol']!, _protocolMeta),
      );
    }
    if (data.containsKey('adapter_version')) {
      context.handle(
        _adapterVersionMeta,
        adapterVersion.isAcceptableOrUnknown(
          data['adapter_version']!,
          _adapterVersionMeta,
        ),
      );
    }
    if (data.containsKey('error')) {
      context.handle(
        _errorMeta,
        error.isAcceptableOrUnknown(data['error']!, _errorMeta),
      );
    }
    if (data.containsKey('demo')) {
      context.handle(
        _demoMeta,
        demo.isAcceptableOrUnknown(data['demo']!, _demoMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ConnectionSession map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ConnectionSession(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      vehicleId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}vehicle_id'],
      )!,
      adapterProfileId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}adapter_profile_id'],
      ),
      startedAtUtcMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}started_at_utc_ms'],
      )!,
      endedAtUtcMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ended_at_utc_ms'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      protocol: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}protocol'],
      ),
      adapterVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}adapter_version'],
      ),
      error: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}error'],
      ),
      demo: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}demo'],
      )!,
    );
  }

  @override
  $ConnectionSessionsTable createAlias(String alias) {
    return $ConnectionSessionsTable(attachedDatabase, alias);
  }
}

class ConnectionSession extends DataClass
    implements Insertable<ConnectionSession> {
  final int id;
  final int vehicleId;
  final int? adapterProfileId;
  final int startedAtUtcMs;
  final int? endedAtUtcMs;
  final String status;
  final String? protocol;
  final String? adapterVersion;
  final String? error;
  final bool demo;
  const ConnectionSession({
    required this.id,
    required this.vehicleId,
    this.adapterProfileId,
    required this.startedAtUtcMs,
    this.endedAtUtcMs,
    required this.status,
    this.protocol,
    this.adapterVersion,
    this.error,
    required this.demo,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['vehicle_id'] = Variable<int>(vehicleId);
    if (!nullToAbsent || adapterProfileId != null) {
      map['adapter_profile_id'] = Variable<int>(adapterProfileId);
    }
    map['started_at_utc_ms'] = Variable<int>(startedAtUtcMs);
    if (!nullToAbsent || endedAtUtcMs != null) {
      map['ended_at_utc_ms'] = Variable<int>(endedAtUtcMs);
    }
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || protocol != null) {
      map['protocol'] = Variable<String>(protocol);
    }
    if (!nullToAbsent || adapterVersion != null) {
      map['adapter_version'] = Variable<String>(adapterVersion);
    }
    if (!nullToAbsent || error != null) {
      map['error'] = Variable<String>(error);
    }
    map['demo'] = Variable<bool>(demo);
    return map;
  }

  ConnectionSessionsCompanion toCompanion(bool nullToAbsent) {
    return ConnectionSessionsCompanion(
      id: Value(id),
      vehicleId: Value(vehicleId),
      adapterProfileId: adapterProfileId == null && nullToAbsent
          ? const Value.absent()
          : Value(adapterProfileId),
      startedAtUtcMs: Value(startedAtUtcMs),
      endedAtUtcMs: endedAtUtcMs == null && nullToAbsent
          ? const Value.absent()
          : Value(endedAtUtcMs),
      status: Value(status),
      protocol: protocol == null && nullToAbsent
          ? const Value.absent()
          : Value(protocol),
      adapterVersion: adapterVersion == null && nullToAbsent
          ? const Value.absent()
          : Value(adapterVersion),
      error: error == null && nullToAbsent
          ? const Value.absent()
          : Value(error),
      demo: Value(demo),
    );
  }

  factory ConnectionSession.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ConnectionSession(
      id: serializer.fromJson<int>(json['id']),
      vehicleId: serializer.fromJson<int>(json['vehicleId']),
      adapterProfileId: serializer.fromJson<int?>(json['adapterProfileId']),
      startedAtUtcMs: serializer.fromJson<int>(json['startedAtUtcMs']),
      endedAtUtcMs: serializer.fromJson<int?>(json['endedAtUtcMs']),
      status: serializer.fromJson<String>(json['status']),
      protocol: serializer.fromJson<String?>(json['protocol']),
      adapterVersion: serializer.fromJson<String?>(json['adapterVersion']),
      error: serializer.fromJson<String?>(json['error']),
      demo: serializer.fromJson<bool>(json['demo']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'vehicleId': serializer.toJson<int>(vehicleId),
      'adapterProfileId': serializer.toJson<int?>(adapterProfileId),
      'startedAtUtcMs': serializer.toJson<int>(startedAtUtcMs),
      'endedAtUtcMs': serializer.toJson<int?>(endedAtUtcMs),
      'status': serializer.toJson<String>(status),
      'protocol': serializer.toJson<String?>(protocol),
      'adapterVersion': serializer.toJson<String?>(adapterVersion),
      'error': serializer.toJson<String?>(error),
      'demo': serializer.toJson<bool>(demo),
    };
  }

  ConnectionSession copyWith({
    int? id,
    int? vehicleId,
    Value<int?> adapterProfileId = const Value.absent(),
    int? startedAtUtcMs,
    Value<int?> endedAtUtcMs = const Value.absent(),
    String? status,
    Value<String?> protocol = const Value.absent(),
    Value<String?> adapterVersion = const Value.absent(),
    Value<String?> error = const Value.absent(),
    bool? demo,
  }) => ConnectionSession(
    id: id ?? this.id,
    vehicleId: vehicleId ?? this.vehicleId,
    adapterProfileId: adapterProfileId.present
        ? adapterProfileId.value
        : this.adapterProfileId,
    startedAtUtcMs: startedAtUtcMs ?? this.startedAtUtcMs,
    endedAtUtcMs: endedAtUtcMs.present ? endedAtUtcMs.value : this.endedAtUtcMs,
    status: status ?? this.status,
    protocol: protocol.present ? protocol.value : this.protocol,
    adapterVersion: adapterVersion.present
        ? adapterVersion.value
        : this.adapterVersion,
    error: error.present ? error.value : this.error,
    demo: demo ?? this.demo,
  );
  ConnectionSession copyWithCompanion(ConnectionSessionsCompanion data) {
    return ConnectionSession(
      id: data.id.present ? data.id.value : this.id,
      vehicleId: data.vehicleId.present ? data.vehicleId.value : this.vehicleId,
      adapterProfileId: data.adapterProfileId.present
          ? data.adapterProfileId.value
          : this.adapterProfileId,
      startedAtUtcMs: data.startedAtUtcMs.present
          ? data.startedAtUtcMs.value
          : this.startedAtUtcMs,
      endedAtUtcMs: data.endedAtUtcMs.present
          ? data.endedAtUtcMs.value
          : this.endedAtUtcMs,
      status: data.status.present ? data.status.value : this.status,
      protocol: data.protocol.present ? data.protocol.value : this.protocol,
      adapterVersion: data.adapterVersion.present
          ? data.adapterVersion.value
          : this.adapterVersion,
      error: data.error.present ? data.error.value : this.error,
      demo: data.demo.present ? data.demo.value : this.demo,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ConnectionSession(')
          ..write('id: $id, ')
          ..write('vehicleId: $vehicleId, ')
          ..write('adapterProfileId: $adapterProfileId, ')
          ..write('startedAtUtcMs: $startedAtUtcMs, ')
          ..write('endedAtUtcMs: $endedAtUtcMs, ')
          ..write('status: $status, ')
          ..write('protocol: $protocol, ')
          ..write('adapterVersion: $adapterVersion, ')
          ..write('error: $error, ')
          ..write('demo: $demo')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    vehicleId,
    adapterProfileId,
    startedAtUtcMs,
    endedAtUtcMs,
    status,
    protocol,
    adapterVersion,
    error,
    demo,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ConnectionSession &&
          other.id == this.id &&
          other.vehicleId == this.vehicleId &&
          other.adapterProfileId == this.adapterProfileId &&
          other.startedAtUtcMs == this.startedAtUtcMs &&
          other.endedAtUtcMs == this.endedAtUtcMs &&
          other.status == this.status &&
          other.protocol == this.protocol &&
          other.adapterVersion == this.adapterVersion &&
          other.error == this.error &&
          other.demo == this.demo);
}

class ConnectionSessionsCompanion extends UpdateCompanion<ConnectionSession> {
  final Value<int> id;
  final Value<int> vehicleId;
  final Value<int?> adapterProfileId;
  final Value<int> startedAtUtcMs;
  final Value<int?> endedAtUtcMs;
  final Value<String> status;
  final Value<String?> protocol;
  final Value<String?> adapterVersion;
  final Value<String?> error;
  final Value<bool> demo;
  const ConnectionSessionsCompanion({
    this.id = const Value.absent(),
    this.vehicleId = const Value.absent(),
    this.adapterProfileId = const Value.absent(),
    this.startedAtUtcMs = const Value.absent(),
    this.endedAtUtcMs = const Value.absent(),
    this.status = const Value.absent(),
    this.protocol = const Value.absent(),
    this.adapterVersion = const Value.absent(),
    this.error = const Value.absent(),
    this.demo = const Value.absent(),
  });
  ConnectionSessionsCompanion.insert({
    this.id = const Value.absent(),
    required int vehicleId,
    this.adapterProfileId = const Value.absent(),
    required int startedAtUtcMs,
    this.endedAtUtcMs = const Value.absent(),
    required String status,
    this.protocol = const Value.absent(),
    this.adapterVersion = const Value.absent(),
    this.error = const Value.absent(),
    this.demo = const Value.absent(),
  }) : vehicleId = Value(vehicleId),
       startedAtUtcMs = Value(startedAtUtcMs),
       status = Value(status);
  static Insertable<ConnectionSession> custom({
    Expression<int>? id,
    Expression<int>? vehicleId,
    Expression<int>? adapterProfileId,
    Expression<int>? startedAtUtcMs,
    Expression<int>? endedAtUtcMs,
    Expression<String>? status,
    Expression<String>? protocol,
    Expression<String>? adapterVersion,
    Expression<String>? error,
    Expression<bool>? demo,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (vehicleId != null) 'vehicle_id': vehicleId,
      if (adapterProfileId != null) 'adapter_profile_id': adapterProfileId,
      if (startedAtUtcMs != null) 'started_at_utc_ms': startedAtUtcMs,
      if (endedAtUtcMs != null) 'ended_at_utc_ms': endedAtUtcMs,
      if (status != null) 'status': status,
      if (protocol != null) 'protocol': protocol,
      if (adapterVersion != null) 'adapter_version': adapterVersion,
      if (error != null) 'error': error,
      if (demo != null) 'demo': demo,
    });
  }

  ConnectionSessionsCompanion copyWith({
    Value<int>? id,
    Value<int>? vehicleId,
    Value<int?>? adapterProfileId,
    Value<int>? startedAtUtcMs,
    Value<int?>? endedAtUtcMs,
    Value<String>? status,
    Value<String?>? protocol,
    Value<String?>? adapterVersion,
    Value<String?>? error,
    Value<bool>? demo,
  }) {
    return ConnectionSessionsCompanion(
      id: id ?? this.id,
      vehicleId: vehicleId ?? this.vehicleId,
      adapterProfileId: adapterProfileId ?? this.adapterProfileId,
      startedAtUtcMs: startedAtUtcMs ?? this.startedAtUtcMs,
      endedAtUtcMs: endedAtUtcMs ?? this.endedAtUtcMs,
      status: status ?? this.status,
      protocol: protocol ?? this.protocol,
      adapterVersion: adapterVersion ?? this.adapterVersion,
      error: error ?? this.error,
      demo: demo ?? this.demo,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (vehicleId.present) {
      map['vehicle_id'] = Variable<int>(vehicleId.value);
    }
    if (adapterProfileId.present) {
      map['adapter_profile_id'] = Variable<int>(adapterProfileId.value);
    }
    if (startedAtUtcMs.present) {
      map['started_at_utc_ms'] = Variable<int>(startedAtUtcMs.value);
    }
    if (endedAtUtcMs.present) {
      map['ended_at_utc_ms'] = Variable<int>(endedAtUtcMs.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (protocol.present) {
      map['protocol'] = Variable<String>(protocol.value);
    }
    if (adapterVersion.present) {
      map['adapter_version'] = Variable<String>(adapterVersion.value);
    }
    if (error.present) {
      map['error'] = Variable<String>(error.value);
    }
    if (demo.present) {
      map['demo'] = Variable<bool>(demo.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ConnectionSessionsCompanion(')
          ..write('id: $id, ')
          ..write('vehicleId: $vehicleId, ')
          ..write('adapterProfileId: $adapterProfileId, ')
          ..write('startedAtUtcMs: $startedAtUtcMs, ')
          ..write('endedAtUtcMs: $endedAtUtcMs, ')
          ..write('status: $status, ')
          ..write('protocol: $protocol, ')
          ..write('adapterVersion: $adapterVersion, ')
          ..write('error: $error, ')
          ..write('demo: $demo')
          ..write(')'))
        .toString();
  }
}

class $TripsTable extends Trips with TableInfo<$TripsTable, Trip> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TripsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _vehicleIdMeta = const VerificationMeta(
    'vehicleId',
  );
  @override
  late final GeneratedColumn<int> vehicleId = GeneratedColumn<int>(
    'vehicle_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES vehicles (id)',
    ),
  );
  static const VerificationMeta _startedAtUtcMsMeta = const VerificationMeta(
    'startedAtUtcMs',
  );
  @override
  late final GeneratedColumn<int> startedAtUtcMs = GeneratedColumn<int>(
    'started_at_utc_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endedAtUtcMsMeta = const VerificationMeta(
    'endedAtUtcMs',
  );
  @override
  late final GeneratedColumn<int> endedAtUtcMs = GeneratedColumn<int>(
    'ended_at_utc_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _startMonoUsMeta = const VerificationMeta(
    'startMonoUs',
  );
  @override
  late final GeneratedColumn<int> startMonoUs = GeneratedColumn<int>(
    'start_mono_us',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _distanceMMeta = const VerificationMeta(
    'distanceM',
  );
  @override
  late final GeneratedColumn<double> distanceM = GeneratedColumn<double>(
    'distance_m',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _movingMsMeta = const VerificationMeta(
    'movingMs',
  );
  @override
  late final GeneratedColumn<int> movingMs = GeneratedColumn<int>(
    'moving_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _stoppedMsMeta = const VerificationMeta(
    'stoppedMs',
  );
  @override
  late final GeneratedColumn<int> stoppedMs = GeneratedColumn<int>(
    'stopped_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _avgSpeedKmhMeta = const VerificationMeta(
    'avgSpeedKmh',
  );
  @override
  late final GeneratedColumn<double> avgSpeedKmh = GeneratedColumn<double>(
    'avg_speed_kmh',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _movingAvgSpeedKmhMeta = const VerificationMeta(
    'movingAvgSpeedKmh',
  );
  @override
  late final GeneratedColumn<double> movingAvgSpeedKmh =
      GeneratedColumn<double>(
        'moving_avg_speed_kmh',
        aliasedName,
        false,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
        defaultValue: const Constant(0),
      );
  static const VerificationMeta _maxGpsSpeedKmhMeta = const VerificationMeta(
    'maxGpsSpeedKmh',
  );
  @override
  late final GeneratedColumn<double> maxGpsSpeedKmh = GeneratedColumn<double>(
    'max_gps_speed_kmh',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _maxObdSpeedKmhMeta = const VerificationMeta(
    'maxObdSpeedKmh',
  );
  @override
  late final GeneratedColumn<double> maxObdSpeedKmh = GeneratedColumn<double>(
    'max_obd_speed_kmh',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _gapCountMeta = const VerificationMeta(
    'gapCount',
  );
  @override
  late final GeneratedColumn<int> gapCount = GeneratedColumn<int>(
    'gap_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _locationCountMeta = const VerificationMeta(
    'locationCount',
  );
  @override
  late final GeneratedColumn<int> locationCount = GeneratedColumn<int>(
    'location_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _motionBatchCountMeta = const VerificationMeta(
    'motionBatchCount',
  );
  @override
  late final GeneratedColumn<int> motionBatchCount = GeneratedColumn<int>(
    'motion_batch_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _obdSampleCountMeta = const VerificationMeta(
    'obdSampleCount',
  );
  @override
  late final GeneratedColumn<int> obdSampleCount = GeneratedColumn<int>(
    'obd_sample_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _hasGpsMeta = const VerificationMeta('hasGps');
  @override
  late final GeneratedColumn<bool> hasGps = GeneratedColumn<bool>(
    'has_gps',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("has_gps" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _hasImuMeta = const VerificationMeta('hasImu');
  @override
  late final GeneratedColumn<bool> hasImu = GeneratedColumn<bool>(
    'has_imu',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("has_imu" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _hasObdMeta = const VerificationMeta('hasObd');
  @override
  late final GeneratedColumn<bool> hasObd = GeneratedColumn<bool>(
    'has_obd',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("has_obd" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _demoMeta = const VerificationMeta('demo');
  @override
  late final GeneratedColumn<bool> demo = GeneratedColumn<bool>(
    'demo',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("demo" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _errorMeta = const VerificationMeta('error');
  @override
  late final GeneratedColumn<String> error = GeneratedColumn<String>(
    'error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtUtcMsMeta = const VerificationMeta(
    'updatedAtUtcMs',
  );
  @override
  late final GeneratedColumn<int> updatedAtUtcMs = GeneratedColumn<int>(
    'updated_at_utc_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    vehicleId,
    startedAtUtcMs,
    endedAtUtcMs,
    startMonoUs,
    status,
    distanceM,
    movingMs,
    stoppedMs,
    avgSpeedKmh,
    movingAvgSpeedKmh,
    maxGpsSpeedKmh,
    maxObdSpeedKmh,
    gapCount,
    locationCount,
    motionBatchCount,
    obdSampleCount,
    hasGps,
    hasImu,
    hasObd,
    demo,
    error,
    updatedAtUtcMs,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'trips';
  @override
  VerificationContext validateIntegrity(
    Insertable<Trip> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('vehicle_id')) {
      context.handle(
        _vehicleIdMeta,
        vehicleId.isAcceptableOrUnknown(data['vehicle_id']!, _vehicleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_vehicleIdMeta);
    }
    if (data.containsKey('started_at_utc_ms')) {
      context.handle(
        _startedAtUtcMsMeta,
        startedAtUtcMs.isAcceptableOrUnknown(
          data['started_at_utc_ms']!,
          _startedAtUtcMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_startedAtUtcMsMeta);
    }
    if (data.containsKey('ended_at_utc_ms')) {
      context.handle(
        _endedAtUtcMsMeta,
        endedAtUtcMs.isAcceptableOrUnknown(
          data['ended_at_utc_ms']!,
          _endedAtUtcMsMeta,
        ),
      );
    }
    if (data.containsKey('start_mono_us')) {
      context.handle(
        _startMonoUsMeta,
        startMonoUs.isAcceptableOrUnknown(
          data['start_mono_us']!,
          _startMonoUsMeta,
        ),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('distance_m')) {
      context.handle(
        _distanceMMeta,
        distanceM.isAcceptableOrUnknown(data['distance_m']!, _distanceMMeta),
      );
    }
    if (data.containsKey('moving_ms')) {
      context.handle(
        _movingMsMeta,
        movingMs.isAcceptableOrUnknown(data['moving_ms']!, _movingMsMeta),
      );
    }
    if (data.containsKey('stopped_ms')) {
      context.handle(
        _stoppedMsMeta,
        stoppedMs.isAcceptableOrUnknown(data['stopped_ms']!, _stoppedMsMeta),
      );
    }
    if (data.containsKey('avg_speed_kmh')) {
      context.handle(
        _avgSpeedKmhMeta,
        avgSpeedKmh.isAcceptableOrUnknown(
          data['avg_speed_kmh']!,
          _avgSpeedKmhMeta,
        ),
      );
    }
    if (data.containsKey('moving_avg_speed_kmh')) {
      context.handle(
        _movingAvgSpeedKmhMeta,
        movingAvgSpeedKmh.isAcceptableOrUnknown(
          data['moving_avg_speed_kmh']!,
          _movingAvgSpeedKmhMeta,
        ),
      );
    }
    if (data.containsKey('max_gps_speed_kmh')) {
      context.handle(
        _maxGpsSpeedKmhMeta,
        maxGpsSpeedKmh.isAcceptableOrUnknown(
          data['max_gps_speed_kmh']!,
          _maxGpsSpeedKmhMeta,
        ),
      );
    }
    if (data.containsKey('max_obd_speed_kmh')) {
      context.handle(
        _maxObdSpeedKmhMeta,
        maxObdSpeedKmh.isAcceptableOrUnknown(
          data['max_obd_speed_kmh']!,
          _maxObdSpeedKmhMeta,
        ),
      );
    }
    if (data.containsKey('gap_count')) {
      context.handle(
        _gapCountMeta,
        gapCount.isAcceptableOrUnknown(data['gap_count']!, _gapCountMeta),
      );
    }
    if (data.containsKey('location_count')) {
      context.handle(
        _locationCountMeta,
        locationCount.isAcceptableOrUnknown(
          data['location_count']!,
          _locationCountMeta,
        ),
      );
    }
    if (data.containsKey('motion_batch_count')) {
      context.handle(
        _motionBatchCountMeta,
        motionBatchCount.isAcceptableOrUnknown(
          data['motion_batch_count']!,
          _motionBatchCountMeta,
        ),
      );
    }
    if (data.containsKey('obd_sample_count')) {
      context.handle(
        _obdSampleCountMeta,
        obdSampleCount.isAcceptableOrUnknown(
          data['obd_sample_count']!,
          _obdSampleCountMeta,
        ),
      );
    }
    if (data.containsKey('has_gps')) {
      context.handle(
        _hasGpsMeta,
        hasGps.isAcceptableOrUnknown(data['has_gps']!, _hasGpsMeta),
      );
    }
    if (data.containsKey('has_imu')) {
      context.handle(
        _hasImuMeta,
        hasImu.isAcceptableOrUnknown(data['has_imu']!, _hasImuMeta),
      );
    }
    if (data.containsKey('has_obd')) {
      context.handle(
        _hasObdMeta,
        hasObd.isAcceptableOrUnknown(data['has_obd']!, _hasObdMeta),
      );
    }
    if (data.containsKey('demo')) {
      context.handle(
        _demoMeta,
        demo.isAcceptableOrUnknown(data['demo']!, _demoMeta),
      );
    }
    if (data.containsKey('error')) {
      context.handle(
        _errorMeta,
        error.isAcceptableOrUnknown(data['error']!, _errorMeta),
      );
    }
    if (data.containsKey('updated_at_utc_ms')) {
      context.handle(
        _updatedAtUtcMsMeta,
        updatedAtUtcMs.isAcceptableOrUnknown(
          data['updated_at_utc_ms']!,
          _updatedAtUtcMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedAtUtcMsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Trip map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Trip(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      vehicleId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}vehicle_id'],
      )!,
      startedAtUtcMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}started_at_utc_ms'],
      )!,
      endedAtUtcMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ended_at_utc_ms'],
      ),
      startMonoUs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}start_mono_us'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      distanceM: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}distance_m'],
      )!,
      movingMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}moving_ms'],
      )!,
      stoppedMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}stopped_ms'],
      )!,
      avgSpeedKmh: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}avg_speed_kmh'],
      )!,
      movingAvgSpeedKmh: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}moving_avg_speed_kmh'],
      )!,
      maxGpsSpeedKmh: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}max_gps_speed_kmh'],
      )!,
      maxObdSpeedKmh: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}max_obd_speed_kmh'],
      )!,
      gapCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}gap_count'],
      )!,
      locationCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}location_count'],
      )!,
      motionBatchCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}motion_batch_count'],
      )!,
      obdSampleCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}obd_sample_count'],
      )!,
      hasGps: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}has_gps'],
      )!,
      hasImu: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}has_imu'],
      )!,
      hasObd: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}has_obd'],
      )!,
      demo: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}demo'],
      )!,
      error: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}error'],
      ),
      updatedAtUtcMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_utc_ms'],
      )!,
    );
  }

  @override
  $TripsTable createAlias(String alias) {
    return $TripsTable(attachedDatabase, alias);
  }
}

class Trip extends DataClass implements Insertable<Trip> {
  final int id;
  final int vehicleId;
  final int startedAtUtcMs;
  final int? endedAtUtcMs;
  final int? startMonoUs;
  final String status;
  final double distanceM;
  final int movingMs;
  final int stoppedMs;
  final double avgSpeedKmh;
  final double movingAvgSpeedKmh;
  final double maxGpsSpeedKmh;
  final double maxObdSpeedKmh;
  final int gapCount;
  final int locationCount;
  final int motionBatchCount;
  final int obdSampleCount;
  final bool hasGps;
  final bool hasImu;
  final bool hasObd;
  final bool demo;
  final String? error;
  final int updatedAtUtcMs;
  const Trip({
    required this.id,
    required this.vehicleId,
    required this.startedAtUtcMs,
    this.endedAtUtcMs,
    this.startMonoUs,
    required this.status,
    required this.distanceM,
    required this.movingMs,
    required this.stoppedMs,
    required this.avgSpeedKmh,
    required this.movingAvgSpeedKmh,
    required this.maxGpsSpeedKmh,
    required this.maxObdSpeedKmh,
    required this.gapCount,
    required this.locationCount,
    required this.motionBatchCount,
    required this.obdSampleCount,
    required this.hasGps,
    required this.hasImu,
    required this.hasObd,
    required this.demo,
    this.error,
    required this.updatedAtUtcMs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['vehicle_id'] = Variable<int>(vehicleId);
    map['started_at_utc_ms'] = Variable<int>(startedAtUtcMs);
    if (!nullToAbsent || endedAtUtcMs != null) {
      map['ended_at_utc_ms'] = Variable<int>(endedAtUtcMs);
    }
    if (!nullToAbsent || startMonoUs != null) {
      map['start_mono_us'] = Variable<int>(startMonoUs);
    }
    map['status'] = Variable<String>(status);
    map['distance_m'] = Variable<double>(distanceM);
    map['moving_ms'] = Variable<int>(movingMs);
    map['stopped_ms'] = Variable<int>(stoppedMs);
    map['avg_speed_kmh'] = Variable<double>(avgSpeedKmh);
    map['moving_avg_speed_kmh'] = Variable<double>(movingAvgSpeedKmh);
    map['max_gps_speed_kmh'] = Variable<double>(maxGpsSpeedKmh);
    map['max_obd_speed_kmh'] = Variable<double>(maxObdSpeedKmh);
    map['gap_count'] = Variable<int>(gapCount);
    map['location_count'] = Variable<int>(locationCount);
    map['motion_batch_count'] = Variable<int>(motionBatchCount);
    map['obd_sample_count'] = Variable<int>(obdSampleCount);
    map['has_gps'] = Variable<bool>(hasGps);
    map['has_imu'] = Variable<bool>(hasImu);
    map['has_obd'] = Variable<bool>(hasObd);
    map['demo'] = Variable<bool>(demo);
    if (!nullToAbsent || error != null) {
      map['error'] = Variable<String>(error);
    }
    map['updated_at_utc_ms'] = Variable<int>(updatedAtUtcMs);
    return map;
  }

  TripsCompanion toCompanion(bool nullToAbsent) {
    return TripsCompanion(
      id: Value(id),
      vehicleId: Value(vehicleId),
      startedAtUtcMs: Value(startedAtUtcMs),
      endedAtUtcMs: endedAtUtcMs == null && nullToAbsent
          ? const Value.absent()
          : Value(endedAtUtcMs),
      startMonoUs: startMonoUs == null && nullToAbsent
          ? const Value.absent()
          : Value(startMonoUs),
      status: Value(status),
      distanceM: Value(distanceM),
      movingMs: Value(movingMs),
      stoppedMs: Value(stoppedMs),
      avgSpeedKmh: Value(avgSpeedKmh),
      movingAvgSpeedKmh: Value(movingAvgSpeedKmh),
      maxGpsSpeedKmh: Value(maxGpsSpeedKmh),
      maxObdSpeedKmh: Value(maxObdSpeedKmh),
      gapCount: Value(gapCount),
      locationCount: Value(locationCount),
      motionBatchCount: Value(motionBatchCount),
      obdSampleCount: Value(obdSampleCount),
      hasGps: Value(hasGps),
      hasImu: Value(hasImu),
      hasObd: Value(hasObd),
      demo: Value(demo),
      error: error == null && nullToAbsent
          ? const Value.absent()
          : Value(error),
      updatedAtUtcMs: Value(updatedAtUtcMs),
    );
  }

  factory Trip.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Trip(
      id: serializer.fromJson<int>(json['id']),
      vehicleId: serializer.fromJson<int>(json['vehicleId']),
      startedAtUtcMs: serializer.fromJson<int>(json['startedAtUtcMs']),
      endedAtUtcMs: serializer.fromJson<int?>(json['endedAtUtcMs']),
      startMonoUs: serializer.fromJson<int?>(json['startMonoUs']),
      status: serializer.fromJson<String>(json['status']),
      distanceM: serializer.fromJson<double>(json['distanceM']),
      movingMs: serializer.fromJson<int>(json['movingMs']),
      stoppedMs: serializer.fromJson<int>(json['stoppedMs']),
      avgSpeedKmh: serializer.fromJson<double>(json['avgSpeedKmh']),
      movingAvgSpeedKmh: serializer.fromJson<double>(json['movingAvgSpeedKmh']),
      maxGpsSpeedKmh: serializer.fromJson<double>(json['maxGpsSpeedKmh']),
      maxObdSpeedKmh: serializer.fromJson<double>(json['maxObdSpeedKmh']),
      gapCount: serializer.fromJson<int>(json['gapCount']),
      locationCount: serializer.fromJson<int>(json['locationCount']),
      motionBatchCount: serializer.fromJson<int>(json['motionBatchCount']),
      obdSampleCount: serializer.fromJson<int>(json['obdSampleCount']),
      hasGps: serializer.fromJson<bool>(json['hasGps']),
      hasImu: serializer.fromJson<bool>(json['hasImu']),
      hasObd: serializer.fromJson<bool>(json['hasObd']),
      demo: serializer.fromJson<bool>(json['demo']),
      error: serializer.fromJson<String?>(json['error']),
      updatedAtUtcMs: serializer.fromJson<int>(json['updatedAtUtcMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'vehicleId': serializer.toJson<int>(vehicleId),
      'startedAtUtcMs': serializer.toJson<int>(startedAtUtcMs),
      'endedAtUtcMs': serializer.toJson<int?>(endedAtUtcMs),
      'startMonoUs': serializer.toJson<int?>(startMonoUs),
      'status': serializer.toJson<String>(status),
      'distanceM': serializer.toJson<double>(distanceM),
      'movingMs': serializer.toJson<int>(movingMs),
      'stoppedMs': serializer.toJson<int>(stoppedMs),
      'avgSpeedKmh': serializer.toJson<double>(avgSpeedKmh),
      'movingAvgSpeedKmh': serializer.toJson<double>(movingAvgSpeedKmh),
      'maxGpsSpeedKmh': serializer.toJson<double>(maxGpsSpeedKmh),
      'maxObdSpeedKmh': serializer.toJson<double>(maxObdSpeedKmh),
      'gapCount': serializer.toJson<int>(gapCount),
      'locationCount': serializer.toJson<int>(locationCount),
      'motionBatchCount': serializer.toJson<int>(motionBatchCount),
      'obdSampleCount': serializer.toJson<int>(obdSampleCount),
      'hasGps': serializer.toJson<bool>(hasGps),
      'hasImu': serializer.toJson<bool>(hasImu),
      'hasObd': serializer.toJson<bool>(hasObd),
      'demo': serializer.toJson<bool>(demo),
      'error': serializer.toJson<String?>(error),
      'updatedAtUtcMs': serializer.toJson<int>(updatedAtUtcMs),
    };
  }

  Trip copyWith({
    int? id,
    int? vehicleId,
    int? startedAtUtcMs,
    Value<int?> endedAtUtcMs = const Value.absent(),
    Value<int?> startMonoUs = const Value.absent(),
    String? status,
    double? distanceM,
    int? movingMs,
    int? stoppedMs,
    double? avgSpeedKmh,
    double? movingAvgSpeedKmh,
    double? maxGpsSpeedKmh,
    double? maxObdSpeedKmh,
    int? gapCount,
    int? locationCount,
    int? motionBatchCount,
    int? obdSampleCount,
    bool? hasGps,
    bool? hasImu,
    bool? hasObd,
    bool? demo,
    Value<String?> error = const Value.absent(),
    int? updatedAtUtcMs,
  }) => Trip(
    id: id ?? this.id,
    vehicleId: vehicleId ?? this.vehicleId,
    startedAtUtcMs: startedAtUtcMs ?? this.startedAtUtcMs,
    endedAtUtcMs: endedAtUtcMs.present ? endedAtUtcMs.value : this.endedAtUtcMs,
    startMonoUs: startMonoUs.present ? startMonoUs.value : this.startMonoUs,
    status: status ?? this.status,
    distanceM: distanceM ?? this.distanceM,
    movingMs: movingMs ?? this.movingMs,
    stoppedMs: stoppedMs ?? this.stoppedMs,
    avgSpeedKmh: avgSpeedKmh ?? this.avgSpeedKmh,
    movingAvgSpeedKmh: movingAvgSpeedKmh ?? this.movingAvgSpeedKmh,
    maxGpsSpeedKmh: maxGpsSpeedKmh ?? this.maxGpsSpeedKmh,
    maxObdSpeedKmh: maxObdSpeedKmh ?? this.maxObdSpeedKmh,
    gapCount: gapCount ?? this.gapCount,
    locationCount: locationCount ?? this.locationCount,
    motionBatchCount: motionBatchCount ?? this.motionBatchCount,
    obdSampleCount: obdSampleCount ?? this.obdSampleCount,
    hasGps: hasGps ?? this.hasGps,
    hasImu: hasImu ?? this.hasImu,
    hasObd: hasObd ?? this.hasObd,
    demo: demo ?? this.demo,
    error: error.present ? error.value : this.error,
    updatedAtUtcMs: updatedAtUtcMs ?? this.updatedAtUtcMs,
  );
  Trip copyWithCompanion(TripsCompanion data) {
    return Trip(
      id: data.id.present ? data.id.value : this.id,
      vehicleId: data.vehicleId.present ? data.vehicleId.value : this.vehicleId,
      startedAtUtcMs: data.startedAtUtcMs.present
          ? data.startedAtUtcMs.value
          : this.startedAtUtcMs,
      endedAtUtcMs: data.endedAtUtcMs.present
          ? data.endedAtUtcMs.value
          : this.endedAtUtcMs,
      startMonoUs: data.startMonoUs.present
          ? data.startMonoUs.value
          : this.startMonoUs,
      status: data.status.present ? data.status.value : this.status,
      distanceM: data.distanceM.present ? data.distanceM.value : this.distanceM,
      movingMs: data.movingMs.present ? data.movingMs.value : this.movingMs,
      stoppedMs: data.stoppedMs.present ? data.stoppedMs.value : this.stoppedMs,
      avgSpeedKmh: data.avgSpeedKmh.present
          ? data.avgSpeedKmh.value
          : this.avgSpeedKmh,
      movingAvgSpeedKmh: data.movingAvgSpeedKmh.present
          ? data.movingAvgSpeedKmh.value
          : this.movingAvgSpeedKmh,
      maxGpsSpeedKmh: data.maxGpsSpeedKmh.present
          ? data.maxGpsSpeedKmh.value
          : this.maxGpsSpeedKmh,
      maxObdSpeedKmh: data.maxObdSpeedKmh.present
          ? data.maxObdSpeedKmh.value
          : this.maxObdSpeedKmh,
      gapCount: data.gapCount.present ? data.gapCount.value : this.gapCount,
      locationCount: data.locationCount.present
          ? data.locationCount.value
          : this.locationCount,
      motionBatchCount: data.motionBatchCount.present
          ? data.motionBatchCount.value
          : this.motionBatchCount,
      obdSampleCount: data.obdSampleCount.present
          ? data.obdSampleCount.value
          : this.obdSampleCount,
      hasGps: data.hasGps.present ? data.hasGps.value : this.hasGps,
      hasImu: data.hasImu.present ? data.hasImu.value : this.hasImu,
      hasObd: data.hasObd.present ? data.hasObd.value : this.hasObd,
      demo: data.demo.present ? data.demo.value : this.demo,
      error: data.error.present ? data.error.value : this.error,
      updatedAtUtcMs: data.updatedAtUtcMs.present
          ? data.updatedAtUtcMs.value
          : this.updatedAtUtcMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Trip(')
          ..write('id: $id, ')
          ..write('vehicleId: $vehicleId, ')
          ..write('startedAtUtcMs: $startedAtUtcMs, ')
          ..write('endedAtUtcMs: $endedAtUtcMs, ')
          ..write('startMonoUs: $startMonoUs, ')
          ..write('status: $status, ')
          ..write('distanceM: $distanceM, ')
          ..write('movingMs: $movingMs, ')
          ..write('stoppedMs: $stoppedMs, ')
          ..write('avgSpeedKmh: $avgSpeedKmh, ')
          ..write('movingAvgSpeedKmh: $movingAvgSpeedKmh, ')
          ..write('maxGpsSpeedKmh: $maxGpsSpeedKmh, ')
          ..write('maxObdSpeedKmh: $maxObdSpeedKmh, ')
          ..write('gapCount: $gapCount, ')
          ..write('locationCount: $locationCount, ')
          ..write('motionBatchCount: $motionBatchCount, ')
          ..write('obdSampleCount: $obdSampleCount, ')
          ..write('hasGps: $hasGps, ')
          ..write('hasImu: $hasImu, ')
          ..write('hasObd: $hasObd, ')
          ..write('demo: $demo, ')
          ..write('error: $error, ')
          ..write('updatedAtUtcMs: $updatedAtUtcMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    vehicleId,
    startedAtUtcMs,
    endedAtUtcMs,
    startMonoUs,
    status,
    distanceM,
    movingMs,
    stoppedMs,
    avgSpeedKmh,
    movingAvgSpeedKmh,
    maxGpsSpeedKmh,
    maxObdSpeedKmh,
    gapCount,
    locationCount,
    motionBatchCount,
    obdSampleCount,
    hasGps,
    hasImu,
    hasObd,
    demo,
    error,
    updatedAtUtcMs,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Trip &&
          other.id == this.id &&
          other.vehicleId == this.vehicleId &&
          other.startedAtUtcMs == this.startedAtUtcMs &&
          other.endedAtUtcMs == this.endedAtUtcMs &&
          other.startMonoUs == this.startMonoUs &&
          other.status == this.status &&
          other.distanceM == this.distanceM &&
          other.movingMs == this.movingMs &&
          other.stoppedMs == this.stoppedMs &&
          other.avgSpeedKmh == this.avgSpeedKmh &&
          other.movingAvgSpeedKmh == this.movingAvgSpeedKmh &&
          other.maxGpsSpeedKmh == this.maxGpsSpeedKmh &&
          other.maxObdSpeedKmh == this.maxObdSpeedKmh &&
          other.gapCount == this.gapCount &&
          other.locationCount == this.locationCount &&
          other.motionBatchCount == this.motionBatchCount &&
          other.obdSampleCount == this.obdSampleCount &&
          other.hasGps == this.hasGps &&
          other.hasImu == this.hasImu &&
          other.hasObd == this.hasObd &&
          other.demo == this.demo &&
          other.error == this.error &&
          other.updatedAtUtcMs == this.updatedAtUtcMs);
}

class TripsCompanion extends UpdateCompanion<Trip> {
  final Value<int> id;
  final Value<int> vehicleId;
  final Value<int> startedAtUtcMs;
  final Value<int?> endedAtUtcMs;
  final Value<int?> startMonoUs;
  final Value<String> status;
  final Value<double> distanceM;
  final Value<int> movingMs;
  final Value<int> stoppedMs;
  final Value<double> avgSpeedKmh;
  final Value<double> movingAvgSpeedKmh;
  final Value<double> maxGpsSpeedKmh;
  final Value<double> maxObdSpeedKmh;
  final Value<int> gapCount;
  final Value<int> locationCount;
  final Value<int> motionBatchCount;
  final Value<int> obdSampleCount;
  final Value<bool> hasGps;
  final Value<bool> hasImu;
  final Value<bool> hasObd;
  final Value<bool> demo;
  final Value<String?> error;
  final Value<int> updatedAtUtcMs;
  const TripsCompanion({
    this.id = const Value.absent(),
    this.vehicleId = const Value.absent(),
    this.startedAtUtcMs = const Value.absent(),
    this.endedAtUtcMs = const Value.absent(),
    this.startMonoUs = const Value.absent(),
    this.status = const Value.absent(),
    this.distanceM = const Value.absent(),
    this.movingMs = const Value.absent(),
    this.stoppedMs = const Value.absent(),
    this.avgSpeedKmh = const Value.absent(),
    this.movingAvgSpeedKmh = const Value.absent(),
    this.maxGpsSpeedKmh = const Value.absent(),
    this.maxObdSpeedKmh = const Value.absent(),
    this.gapCount = const Value.absent(),
    this.locationCount = const Value.absent(),
    this.motionBatchCount = const Value.absent(),
    this.obdSampleCount = const Value.absent(),
    this.hasGps = const Value.absent(),
    this.hasImu = const Value.absent(),
    this.hasObd = const Value.absent(),
    this.demo = const Value.absent(),
    this.error = const Value.absent(),
    this.updatedAtUtcMs = const Value.absent(),
  });
  TripsCompanion.insert({
    this.id = const Value.absent(),
    required int vehicleId,
    required int startedAtUtcMs,
    this.endedAtUtcMs = const Value.absent(),
    this.startMonoUs = const Value.absent(),
    required String status,
    this.distanceM = const Value.absent(),
    this.movingMs = const Value.absent(),
    this.stoppedMs = const Value.absent(),
    this.avgSpeedKmh = const Value.absent(),
    this.movingAvgSpeedKmh = const Value.absent(),
    this.maxGpsSpeedKmh = const Value.absent(),
    this.maxObdSpeedKmh = const Value.absent(),
    this.gapCount = const Value.absent(),
    this.locationCount = const Value.absent(),
    this.motionBatchCount = const Value.absent(),
    this.obdSampleCount = const Value.absent(),
    this.hasGps = const Value.absent(),
    this.hasImu = const Value.absent(),
    this.hasObd = const Value.absent(),
    this.demo = const Value.absent(),
    this.error = const Value.absent(),
    required int updatedAtUtcMs,
  }) : vehicleId = Value(vehicleId),
       startedAtUtcMs = Value(startedAtUtcMs),
       status = Value(status),
       updatedAtUtcMs = Value(updatedAtUtcMs);
  static Insertable<Trip> custom({
    Expression<int>? id,
    Expression<int>? vehicleId,
    Expression<int>? startedAtUtcMs,
    Expression<int>? endedAtUtcMs,
    Expression<int>? startMonoUs,
    Expression<String>? status,
    Expression<double>? distanceM,
    Expression<int>? movingMs,
    Expression<int>? stoppedMs,
    Expression<double>? avgSpeedKmh,
    Expression<double>? movingAvgSpeedKmh,
    Expression<double>? maxGpsSpeedKmh,
    Expression<double>? maxObdSpeedKmh,
    Expression<int>? gapCount,
    Expression<int>? locationCount,
    Expression<int>? motionBatchCount,
    Expression<int>? obdSampleCount,
    Expression<bool>? hasGps,
    Expression<bool>? hasImu,
    Expression<bool>? hasObd,
    Expression<bool>? demo,
    Expression<String>? error,
    Expression<int>? updatedAtUtcMs,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (vehicleId != null) 'vehicle_id': vehicleId,
      if (startedAtUtcMs != null) 'started_at_utc_ms': startedAtUtcMs,
      if (endedAtUtcMs != null) 'ended_at_utc_ms': endedAtUtcMs,
      if (startMonoUs != null) 'start_mono_us': startMonoUs,
      if (status != null) 'status': status,
      if (distanceM != null) 'distance_m': distanceM,
      if (movingMs != null) 'moving_ms': movingMs,
      if (stoppedMs != null) 'stopped_ms': stoppedMs,
      if (avgSpeedKmh != null) 'avg_speed_kmh': avgSpeedKmh,
      if (movingAvgSpeedKmh != null) 'moving_avg_speed_kmh': movingAvgSpeedKmh,
      if (maxGpsSpeedKmh != null) 'max_gps_speed_kmh': maxGpsSpeedKmh,
      if (maxObdSpeedKmh != null) 'max_obd_speed_kmh': maxObdSpeedKmh,
      if (gapCount != null) 'gap_count': gapCount,
      if (locationCount != null) 'location_count': locationCount,
      if (motionBatchCount != null) 'motion_batch_count': motionBatchCount,
      if (obdSampleCount != null) 'obd_sample_count': obdSampleCount,
      if (hasGps != null) 'has_gps': hasGps,
      if (hasImu != null) 'has_imu': hasImu,
      if (hasObd != null) 'has_obd': hasObd,
      if (demo != null) 'demo': demo,
      if (error != null) 'error': error,
      if (updatedAtUtcMs != null) 'updated_at_utc_ms': updatedAtUtcMs,
    });
  }

  TripsCompanion copyWith({
    Value<int>? id,
    Value<int>? vehicleId,
    Value<int>? startedAtUtcMs,
    Value<int?>? endedAtUtcMs,
    Value<int?>? startMonoUs,
    Value<String>? status,
    Value<double>? distanceM,
    Value<int>? movingMs,
    Value<int>? stoppedMs,
    Value<double>? avgSpeedKmh,
    Value<double>? movingAvgSpeedKmh,
    Value<double>? maxGpsSpeedKmh,
    Value<double>? maxObdSpeedKmh,
    Value<int>? gapCount,
    Value<int>? locationCount,
    Value<int>? motionBatchCount,
    Value<int>? obdSampleCount,
    Value<bool>? hasGps,
    Value<bool>? hasImu,
    Value<bool>? hasObd,
    Value<bool>? demo,
    Value<String?>? error,
    Value<int>? updatedAtUtcMs,
  }) {
    return TripsCompanion(
      id: id ?? this.id,
      vehicleId: vehicleId ?? this.vehicleId,
      startedAtUtcMs: startedAtUtcMs ?? this.startedAtUtcMs,
      endedAtUtcMs: endedAtUtcMs ?? this.endedAtUtcMs,
      startMonoUs: startMonoUs ?? this.startMonoUs,
      status: status ?? this.status,
      distanceM: distanceM ?? this.distanceM,
      movingMs: movingMs ?? this.movingMs,
      stoppedMs: stoppedMs ?? this.stoppedMs,
      avgSpeedKmh: avgSpeedKmh ?? this.avgSpeedKmh,
      movingAvgSpeedKmh: movingAvgSpeedKmh ?? this.movingAvgSpeedKmh,
      maxGpsSpeedKmh: maxGpsSpeedKmh ?? this.maxGpsSpeedKmh,
      maxObdSpeedKmh: maxObdSpeedKmh ?? this.maxObdSpeedKmh,
      gapCount: gapCount ?? this.gapCount,
      locationCount: locationCount ?? this.locationCount,
      motionBatchCount: motionBatchCount ?? this.motionBatchCount,
      obdSampleCount: obdSampleCount ?? this.obdSampleCount,
      hasGps: hasGps ?? this.hasGps,
      hasImu: hasImu ?? this.hasImu,
      hasObd: hasObd ?? this.hasObd,
      demo: demo ?? this.demo,
      error: error ?? this.error,
      updatedAtUtcMs: updatedAtUtcMs ?? this.updatedAtUtcMs,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (vehicleId.present) {
      map['vehicle_id'] = Variable<int>(vehicleId.value);
    }
    if (startedAtUtcMs.present) {
      map['started_at_utc_ms'] = Variable<int>(startedAtUtcMs.value);
    }
    if (endedAtUtcMs.present) {
      map['ended_at_utc_ms'] = Variable<int>(endedAtUtcMs.value);
    }
    if (startMonoUs.present) {
      map['start_mono_us'] = Variable<int>(startMonoUs.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (distanceM.present) {
      map['distance_m'] = Variable<double>(distanceM.value);
    }
    if (movingMs.present) {
      map['moving_ms'] = Variable<int>(movingMs.value);
    }
    if (stoppedMs.present) {
      map['stopped_ms'] = Variable<int>(stoppedMs.value);
    }
    if (avgSpeedKmh.present) {
      map['avg_speed_kmh'] = Variable<double>(avgSpeedKmh.value);
    }
    if (movingAvgSpeedKmh.present) {
      map['moving_avg_speed_kmh'] = Variable<double>(movingAvgSpeedKmh.value);
    }
    if (maxGpsSpeedKmh.present) {
      map['max_gps_speed_kmh'] = Variable<double>(maxGpsSpeedKmh.value);
    }
    if (maxObdSpeedKmh.present) {
      map['max_obd_speed_kmh'] = Variable<double>(maxObdSpeedKmh.value);
    }
    if (gapCount.present) {
      map['gap_count'] = Variable<int>(gapCount.value);
    }
    if (locationCount.present) {
      map['location_count'] = Variable<int>(locationCount.value);
    }
    if (motionBatchCount.present) {
      map['motion_batch_count'] = Variable<int>(motionBatchCount.value);
    }
    if (obdSampleCount.present) {
      map['obd_sample_count'] = Variable<int>(obdSampleCount.value);
    }
    if (hasGps.present) {
      map['has_gps'] = Variable<bool>(hasGps.value);
    }
    if (hasImu.present) {
      map['has_imu'] = Variable<bool>(hasImu.value);
    }
    if (hasObd.present) {
      map['has_obd'] = Variable<bool>(hasObd.value);
    }
    if (demo.present) {
      map['demo'] = Variable<bool>(demo.value);
    }
    if (error.present) {
      map['error'] = Variable<String>(error.value);
    }
    if (updatedAtUtcMs.present) {
      map['updated_at_utc_ms'] = Variable<int>(updatedAtUtcMs.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TripsCompanion(')
          ..write('id: $id, ')
          ..write('vehicleId: $vehicleId, ')
          ..write('startedAtUtcMs: $startedAtUtcMs, ')
          ..write('endedAtUtcMs: $endedAtUtcMs, ')
          ..write('startMonoUs: $startMonoUs, ')
          ..write('status: $status, ')
          ..write('distanceM: $distanceM, ')
          ..write('movingMs: $movingMs, ')
          ..write('stoppedMs: $stoppedMs, ')
          ..write('avgSpeedKmh: $avgSpeedKmh, ')
          ..write('movingAvgSpeedKmh: $movingAvgSpeedKmh, ')
          ..write('maxGpsSpeedKmh: $maxGpsSpeedKmh, ')
          ..write('maxObdSpeedKmh: $maxObdSpeedKmh, ')
          ..write('gapCount: $gapCount, ')
          ..write('locationCount: $locationCount, ')
          ..write('motionBatchCount: $motionBatchCount, ')
          ..write('obdSampleCount: $obdSampleCount, ')
          ..write('hasGps: $hasGps, ')
          ..write('hasImu: $hasImu, ')
          ..write('hasObd: $hasObd, ')
          ..write('demo: $demo, ')
          ..write('error: $error, ')
          ..write('updatedAtUtcMs: $updatedAtUtcMs')
          ..write(')'))
        .toString();
  }
}

class $LocationSamplesTable extends LocationSamples
    with TableInfo<$LocationSamplesTable, LocationSample> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocationSamplesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _tripIdMeta = const VerificationMeta('tripId');
  @override
  late final GeneratedColumn<int> tripId = GeneratedColumn<int>(
    'trip_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES trips (id)',
    ),
  );
  static const VerificationMeta _tsUtcMsMeta = const VerificationMeta(
    'tsUtcMs',
  );
  @override
  late final GeneratedColumn<int> tsUtcMs = GeneratedColumn<int>(
    'ts_utc_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _monoUsMeta = const VerificationMeta('monoUs');
  @override
  late final GeneratedColumn<int> monoUs = GeneratedColumn<int>(
    'mono_us',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _latMeta = const VerificationMeta('lat');
  @override
  late final GeneratedColumn<double> lat = GeneratedColumn<double>(
    'lat',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lonMeta = const VerificationMeta('lon');
  @override
  late final GeneratedColumn<double> lon = GeneratedColumn<double>(
    'lon',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _accuracyMMeta = const VerificationMeta(
    'accuracyM',
  );
  @override
  late final GeneratedColumn<double> accuracyM = GeneratedColumn<double>(
    'accuracy_m',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _altitudeMMeta = const VerificationMeta(
    'altitudeM',
  );
  @override
  late final GeneratedColumn<double> altitudeM = GeneratedColumn<double>(
    'altitude_m',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _altitudeAccuracyMMeta = const VerificationMeta(
    'altitudeAccuracyM',
  );
  @override
  late final GeneratedColumn<double> altitudeAccuracyM =
      GeneratedColumn<double>(
        'altitude_accuracy_m',
        aliasedName,
        true,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _speedMpsMeta = const VerificationMeta(
    'speedMps',
  );
  @override
  late final GeneratedColumn<double> speedMps = GeneratedColumn<double>(
    'speed_mps',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _speedAccuracyMpsMeta = const VerificationMeta(
    'speedAccuracyMps',
  );
  @override
  late final GeneratedColumn<double> speedAccuracyMps = GeneratedColumn<double>(
    'speed_accuracy_mps',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _speedFromGpsMeta = const VerificationMeta(
    'speedFromGps',
  );
  @override
  late final GeneratedColumn<bool> speedFromGps = GeneratedColumn<bool>(
    'speed_from_gps',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("speed_from_gps" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _headingDegMeta = const VerificationMeta(
    'headingDeg',
  );
  @override
  late final GeneratedColumn<double> headingDeg = GeneratedColumn<double>(
    'heading_deg',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _acceptedMeta = const VerificationMeta(
    'accepted',
  );
  @override
  late final GeneratedColumn<bool> accepted = GeneratedColumn<bool>(
    'accepted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("accepted" IN (0, 1))',
    ),
  );
  static const VerificationMeta _rejectReasonMeta = const VerificationMeta(
    'rejectReason',
  );
  @override
  late final GeneratedColumn<String> rejectReason = GeneratedColumn<String>(
    'reject_reason',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _distanceDeltaMMeta = const VerificationMeta(
    'distanceDeltaM',
  );
  @override
  late final GeneratedColumn<double> distanceDeltaM = GeneratedColumn<double>(
    'distance_delta_m',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _segmentMeta = const VerificationMeta(
    'segment',
  );
  @override
  late final GeneratedColumn<int> segment = GeneratedColumn<int>(
    'segment',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _demoMeta = const VerificationMeta('demo');
  @override
  late final GeneratedColumn<bool> demo = GeneratedColumn<bool>(
    'demo',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("demo" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    tripId,
    tsUtcMs,
    monoUs,
    lat,
    lon,
    accuracyM,
    altitudeM,
    altitudeAccuracyM,
    speedMps,
    speedAccuracyMps,
    speedFromGps,
    headingDeg,
    accepted,
    rejectReason,
    distanceDeltaM,
    segment,
    source,
    demo,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'location_samples';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocationSample> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('trip_id')) {
      context.handle(
        _tripIdMeta,
        tripId.isAcceptableOrUnknown(data['trip_id']!, _tripIdMeta),
      );
    } else if (isInserting) {
      context.missing(_tripIdMeta);
    }
    if (data.containsKey('ts_utc_ms')) {
      context.handle(
        _tsUtcMsMeta,
        tsUtcMs.isAcceptableOrUnknown(data['ts_utc_ms']!, _tsUtcMsMeta),
      );
    } else if (isInserting) {
      context.missing(_tsUtcMsMeta);
    }
    if (data.containsKey('mono_us')) {
      context.handle(
        _monoUsMeta,
        monoUs.isAcceptableOrUnknown(data['mono_us']!, _monoUsMeta),
      );
    } else if (isInserting) {
      context.missing(_monoUsMeta);
    }
    if (data.containsKey('lat')) {
      context.handle(
        _latMeta,
        lat.isAcceptableOrUnknown(data['lat']!, _latMeta),
      );
    } else if (isInserting) {
      context.missing(_latMeta);
    }
    if (data.containsKey('lon')) {
      context.handle(
        _lonMeta,
        lon.isAcceptableOrUnknown(data['lon']!, _lonMeta),
      );
    } else if (isInserting) {
      context.missing(_lonMeta);
    }
    if (data.containsKey('accuracy_m')) {
      context.handle(
        _accuracyMMeta,
        accuracyM.isAcceptableOrUnknown(data['accuracy_m']!, _accuracyMMeta),
      );
    } else if (isInserting) {
      context.missing(_accuracyMMeta);
    }
    if (data.containsKey('altitude_m')) {
      context.handle(
        _altitudeMMeta,
        altitudeM.isAcceptableOrUnknown(data['altitude_m']!, _altitudeMMeta),
      );
    }
    if (data.containsKey('altitude_accuracy_m')) {
      context.handle(
        _altitudeAccuracyMMeta,
        altitudeAccuracyM.isAcceptableOrUnknown(
          data['altitude_accuracy_m']!,
          _altitudeAccuracyMMeta,
        ),
      );
    }
    if (data.containsKey('speed_mps')) {
      context.handle(
        _speedMpsMeta,
        speedMps.isAcceptableOrUnknown(data['speed_mps']!, _speedMpsMeta),
      );
    }
    if (data.containsKey('speed_accuracy_mps')) {
      context.handle(
        _speedAccuracyMpsMeta,
        speedAccuracyMps.isAcceptableOrUnknown(
          data['speed_accuracy_mps']!,
          _speedAccuracyMpsMeta,
        ),
      );
    }
    if (data.containsKey('speed_from_gps')) {
      context.handle(
        _speedFromGpsMeta,
        speedFromGps.isAcceptableOrUnknown(
          data['speed_from_gps']!,
          _speedFromGpsMeta,
        ),
      );
    }
    if (data.containsKey('heading_deg')) {
      context.handle(
        _headingDegMeta,
        headingDeg.isAcceptableOrUnknown(data['heading_deg']!, _headingDegMeta),
      );
    }
    if (data.containsKey('accepted')) {
      context.handle(
        _acceptedMeta,
        accepted.isAcceptableOrUnknown(data['accepted']!, _acceptedMeta),
      );
    } else if (isInserting) {
      context.missing(_acceptedMeta);
    }
    if (data.containsKey('reject_reason')) {
      context.handle(
        _rejectReasonMeta,
        rejectReason.isAcceptableOrUnknown(
          data['reject_reason']!,
          _rejectReasonMeta,
        ),
      );
    }
    if (data.containsKey('distance_delta_m')) {
      context.handle(
        _distanceDeltaMMeta,
        distanceDeltaM.isAcceptableOrUnknown(
          data['distance_delta_m']!,
          _distanceDeltaMMeta,
        ),
      );
    }
    if (data.containsKey('segment')) {
      context.handle(
        _segmentMeta,
        segment.isAcceptableOrUnknown(data['segment']!, _segmentMeta),
      );
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    if (data.containsKey('demo')) {
      context.handle(
        _demoMeta,
        demo.isAcceptableOrUnknown(data['demo']!, _demoMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocationSample map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocationSample(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      tripId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}trip_id'],
      )!,
      tsUtcMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ts_utc_ms'],
      )!,
      monoUs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}mono_us'],
      )!,
      lat: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}lat'],
      )!,
      lon: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}lon'],
      )!,
      accuracyM: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}accuracy_m'],
      )!,
      altitudeM: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}altitude_m'],
      ),
      altitudeAccuracyM: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}altitude_accuracy_m'],
      ),
      speedMps: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}speed_mps'],
      ),
      speedAccuracyMps: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}speed_accuracy_mps'],
      ),
      speedFromGps: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}speed_from_gps'],
      )!,
      headingDeg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}heading_deg'],
      ),
      accepted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}accepted'],
      )!,
      rejectReason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reject_reason'],
      ),
      distanceDeltaM: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}distance_delta_m'],
      )!,
      segment: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}segment'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      demo: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}demo'],
      )!,
    );
  }

  @override
  $LocationSamplesTable createAlias(String alias) {
    return $LocationSamplesTable(attachedDatabase, alias);
  }
}

class LocationSample extends DataClass implements Insertable<LocationSample> {
  final int id;
  final int tripId;
  final int tsUtcMs;
  final int monoUs;
  final double lat;
  final double lon;
  final double accuracyM;
  final double? altitudeM;
  final double? altitudeAccuracyM;
  final double? speedMps;
  final double? speedAccuracyMps;
  final bool speedFromGps;
  final double? headingDeg;
  final bool accepted;
  final String? rejectReason;
  final double distanceDeltaM;
  final int segment;
  final String source;
  final bool demo;
  const LocationSample({
    required this.id,
    required this.tripId,
    required this.tsUtcMs,
    required this.monoUs,
    required this.lat,
    required this.lon,
    required this.accuracyM,
    this.altitudeM,
    this.altitudeAccuracyM,
    this.speedMps,
    this.speedAccuracyMps,
    required this.speedFromGps,
    this.headingDeg,
    required this.accepted,
    this.rejectReason,
    required this.distanceDeltaM,
    required this.segment,
    required this.source,
    required this.demo,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['trip_id'] = Variable<int>(tripId);
    map['ts_utc_ms'] = Variable<int>(tsUtcMs);
    map['mono_us'] = Variable<int>(monoUs);
    map['lat'] = Variable<double>(lat);
    map['lon'] = Variable<double>(lon);
    map['accuracy_m'] = Variable<double>(accuracyM);
    if (!nullToAbsent || altitudeM != null) {
      map['altitude_m'] = Variable<double>(altitudeM);
    }
    if (!nullToAbsent || altitudeAccuracyM != null) {
      map['altitude_accuracy_m'] = Variable<double>(altitudeAccuracyM);
    }
    if (!nullToAbsent || speedMps != null) {
      map['speed_mps'] = Variable<double>(speedMps);
    }
    if (!nullToAbsent || speedAccuracyMps != null) {
      map['speed_accuracy_mps'] = Variable<double>(speedAccuracyMps);
    }
    map['speed_from_gps'] = Variable<bool>(speedFromGps);
    if (!nullToAbsent || headingDeg != null) {
      map['heading_deg'] = Variable<double>(headingDeg);
    }
    map['accepted'] = Variable<bool>(accepted);
    if (!nullToAbsent || rejectReason != null) {
      map['reject_reason'] = Variable<String>(rejectReason);
    }
    map['distance_delta_m'] = Variable<double>(distanceDeltaM);
    map['segment'] = Variable<int>(segment);
    map['source'] = Variable<String>(source);
    map['demo'] = Variable<bool>(demo);
    return map;
  }

  LocationSamplesCompanion toCompanion(bool nullToAbsent) {
    return LocationSamplesCompanion(
      id: Value(id),
      tripId: Value(tripId),
      tsUtcMs: Value(tsUtcMs),
      monoUs: Value(monoUs),
      lat: Value(lat),
      lon: Value(lon),
      accuracyM: Value(accuracyM),
      altitudeM: altitudeM == null && nullToAbsent
          ? const Value.absent()
          : Value(altitudeM),
      altitudeAccuracyM: altitudeAccuracyM == null && nullToAbsent
          ? const Value.absent()
          : Value(altitudeAccuracyM),
      speedMps: speedMps == null && nullToAbsent
          ? const Value.absent()
          : Value(speedMps),
      speedAccuracyMps: speedAccuracyMps == null && nullToAbsent
          ? const Value.absent()
          : Value(speedAccuracyMps),
      speedFromGps: Value(speedFromGps),
      headingDeg: headingDeg == null && nullToAbsent
          ? const Value.absent()
          : Value(headingDeg),
      accepted: Value(accepted),
      rejectReason: rejectReason == null && nullToAbsent
          ? const Value.absent()
          : Value(rejectReason),
      distanceDeltaM: Value(distanceDeltaM),
      segment: Value(segment),
      source: Value(source),
      demo: Value(demo),
    );
  }

  factory LocationSample.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocationSample(
      id: serializer.fromJson<int>(json['id']),
      tripId: serializer.fromJson<int>(json['tripId']),
      tsUtcMs: serializer.fromJson<int>(json['tsUtcMs']),
      monoUs: serializer.fromJson<int>(json['monoUs']),
      lat: serializer.fromJson<double>(json['lat']),
      lon: serializer.fromJson<double>(json['lon']),
      accuracyM: serializer.fromJson<double>(json['accuracyM']),
      altitudeM: serializer.fromJson<double?>(json['altitudeM']),
      altitudeAccuracyM: serializer.fromJson<double?>(
        json['altitudeAccuracyM'],
      ),
      speedMps: serializer.fromJson<double?>(json['speedMps']),
      speedAccuracyMps: serializer.fromJson<double?>(json['speedAccuracyMps']),
      speedFromGps: serializer.fromJson<bool>(json['speedFromGps']),
      headingDeg: serializer.fromJson<double?>(json['headingDeg']),
      accepted: serializer.fromJson<bool>(json['accepted']),
      rejectReason: serializer.fromJson<String?>(json['rejectReason']),
      distanceDeltaM: serializer.fromJson<double>(json['distanceDeltaM']),
      segment: serializer.fromJson<int>(json['segment']),
      source: serializer.fromJson<String>(json['source']),
      demo: serializer.fromJson<bool>(json['demo']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'tripId': serializer.toJson<int>(tripId),
      'tsUtcMs': serializer.toJson<int>(tsUtcMs),
      'monoUs': serializer.toJson<int>(monoUs),
      'lat': serializer.toJson<double>(lat),
      'lon': serializer.toJson<double>(lon),
      'accuracyM': serializer.toJson<double>(accuracyM),
      'altitudeM': serializer.toJson<double?>(altitudeM),
      'altitudeAccuracyM': serializer.toJson<double?>(altitudeAccuracyM),
      'speedMps': serializer.toJson<double?>(speedMps),
      'speedAccuracyMps': serializer.toJson<double?>(speedAccuracyMps),
      'speedFromGps': serializer.toJson<bool>(speedFromGps),
      'headingDeg': serializer.toJson<double?>(headingDeg),
      'accepted': serializer.toJson<bool>(accepted),
      'rejectReason': serializer.toJson<String?>(rejectReason),
      'distanceDeltaM': serializer.toJson<double>(distanceDeltaM),
      'segment': serializer.toJson<int>(segment),
      'source': serializer.toJson<String>(source),
      'demo': serializer.toJson<bool>(demo),
    };
  }

  LocationSample copyWith({
    int? id,
    int? tripId,
    int? tsUtcMs,
    int? monoUs,
    double? lat,
    double? lon,
    double? accuracyM,
    Value<double?> altitudeM = const Value.absent(),
    Value<double?> altitudeAccuracyM = const Value.absent(),
    Value<double?> speedMps = const Value.absent(),
    Value<double?> speedAccuracyMps = const Value.absent(),
    bool? speedFromGps,
    Value<double?> headingDeg = const Value.absent(),
    bool? accepted,
    Value<String?> rejectReason = const Value.absent(),
    double? distanceDeltaM,
    int? segment,
    String? source,
    bool? demo,
  }) => LocationSample(
    id: id ?? this.id,
    tripId: tripId ?? this.tripId,
    tsUtcMs: tsUtcMs ?? this.tsUtcMs,
    monoUs: monoUs ?? this.monoUs,
    lat: lat ?? this.lat,
    lon: lon ?? this.lon,
    accuracyM: accuracyM ?? this.accuracyM,
    altitudeM: altitudeM.present ? altitudeM.value : this.altitudeM,
    altitudeAccuracyM: altitudeAccuracyM.present
        ? altitudeAccuracyM.value
        : this.altitudeAccuracyM,
    speedMps: speedMps.present ? speedMps.value : this.speedMps,
    speedAccuracyMps: speedAccuracyMps.present
        ? speedAccuracyMps.value
        : this.speedAccuracyMps,
    speedFromGps: speedFromGps ?? this.speedFromGps,
    headingDeg: headingDeg.present ? headingDeg.value : this.headingDeg,
    accepted: accepted ?? this.accepted,
    rejectReason: rejectReason.present ? rejectReason.value : this.rejectReason,
    distanceDeltaM: distanceDeltaM ?? this.distanceDeltaM,
    segment: segment ?? this.segment,
    source: source ?? this.source,
    demo: demo ?? this.demo,
  );
  LocationSample copyWithCompanion(LocationSamplesCompanion data) {
    return LocationSample(
      id: data.id.present ? data.id.value : this.id,
      tripId: data.tripId.present ? data.tripId.value : this.tripId,
      tsUtcMs: data.tsUtcMs.present ? data.tsUtcMs.value : this.tsUtcMs,
      monoUs: data.monoUs.present ? data.monoUs.value : this.monoUs,
      lat: data.lat.present ? data.lat.value : this.lat,
      lon: data.lon.present ? data.lon.value : this.lon,
      accuracyM: data.accuracyM.present ? data.accuracyM.value : this.accuracyM,
      altitudeM: data.altitudeM.present ? data.altitudeM.value : this.altitudeM,
      altitudeAccuracyM: data.altitudeAccuracyM.present
          ? data.altitudeAccuracyM.value
          : this.altitudeAccuracyM,
      speedMps: data.speedMps.present ? data.speedMps.value : this.speedMps,
      speedAccuracyMps: data.speedAccuracyMps.present
          ? data.speedAccuracyMps.value
          : this.speedAccuracyMps,
      speedFromGps: data.speedFromGps.present
          ? data.speedFromGps.value
          : this.speedFromGps,
      headingDeg: data.headingDeg.present
          ? data.headingDeg.value
          : this.headingDeg,
      accepted: data.accepted.present ? data.accepted.value : this.accepted,
      rejectReason: data.rejectReason.present
          ? data.rejectReason.value
          : this.rejectReason,
      distanceDeltaM: data.distanceDeltaM.present
          ? data.distanceDeltaM.value
          : this.distanceDeltaM,
      segment: data.segment.present ? data.segment.value : this.segment,
      source: data.source.present ? data.source.value : this.source,
      demo: data.demo.present ? data.demo.value : this.demo,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocationSample(')
          ..write('id: $id, ')
          ..write('tripId: $tripId, ')
          ..write('tsUtcMs: $tsUtcMs, ')
          ..write('monoUs: $monoUs, ')
          ..write('lat: $lat, ')
          ..write('lon: $lon, ')
          ..write('accuracyM: $accuracyM, ')
          ..write('altitudeM: $altitudeM, ')
          ..write('altitudeAccuracyM: $altitudeAccuracyM, ')
          ..write('speedMps: $speedMps, ')
          ..write('speedAccuracyMps: $speedAccuracyMps, ')
          ..write('speedFromGps: $speedFromGps, ')
          ..write('headingDeg: $headingDeg, ')
          ..write('accepted: $accepted, ')
          ..write('rejectReason: $rejectReason, ')
          ..write('distanceDeltaM: $distanceDeltaM, ')
          ..write('segment: $segment, ')
          ..write('source: $source, ')
          ..write('demo: $demo')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    tripId,
    tsUtcMs,
    monoUs,
    lat,
    lon,
    accuracyM,
    altitudeM,
    altitudeAccuracyM,
    speedMps,
    speedAccuracyMps,
    speedFromGps,
    headingDeg,
    accepted,
    rejectReason,
    distanceDeltaM,
    segment,
    source,
    demo,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocationSample &&
          other.id == this.id &&
          other.tripId == this.tripId &&
          other.tsUtcMs == this.tsUtcMs &&
          other.monoUs == this.monoUs &&
          other.lat == this.lat &&
          other.lon == this.lon &&
          other.accuracyM == this.accuracyM &&
          other.altitudeM == this.altitudeM &&
          other.altitudeAccuracyM == this.altitudeAccuracyM &&
          other.speedMps == this.speedMps &&
          other.speedAccuracyMps == this.speedAccuracyMps &&
          other.speedFromGps == this.speedFromGps &&
          other.headingDeg == this.headingDeg &&
          other.accepted == this.accepted &&
          other.rejectReason == this.rejectReason &&
          other.distanceDeltaM == this.distanceDeltaM &&
          other.segment == this.segment &&
          other.source == this.source &&
          other.demo == this.demo);
}

class LocationSamplesCompanion extends UpdateCompanion<LocationSample> {
  final Value<int> id;
  final Value<int> tripId;
  final Value<int> tsUtcMs;
  final Value<int> monoUs;
  final Value<double> lat;
  final Value<double> lon;
  final Value<double> accuracyM;
  final Value<double?> altitudeM;
  final Value<double?> altitudeAccuracyM;
  final Value<double?> speedMps;
  final Value<double?> speedAccuracyMps;
  final Value<bool> speedFromGps;
  final Value<double?> headingDeg;
  final Value<bool> accepted;
  final Value<String?> rejectReason;
  final Value<double> distanceDeltaM;
  final Value<int> segment;
  final Value<String> source;
  final Value<bool> demo;
  const LocationSamplesCompanion({
    this.id = const Value.absent(),
    this.tripId = const Value.absent(),
    this.tsUtcMs = const Value.absent(),
    this.monoUs = const Value.absent(),
    this.lat = const Value.absent(),
    this.lon = const Value.absent(),
    this.accuracyM = const Value.absent(),
    this.altitudeM = const Value.absent(),
    this.altitudeAccuracyM = const Value.absent(),
    this.speedMps = const Value.absent(),
    this.speedAccuracyMps = const Value.absent(),
    this.speedFromGps = const Value.absent(),
    this.headingDeg = const Value.absent(),
    this.accepted = const Value.absent(),
    this.rejectReason = const Value.absent(),
    this.distanceDeltaM = const Value.absent(),
    this.segment = const Value.absent(),
    this.source = const Value.absent(),
    this.demo = const Value.absent(),
  });
  LocationSamplesCompanion.insert({
    this.id = const Value.absent(),
    required int tripId,
    required int tsUtcMs,
    required int monoUs,
    required double lat,
    required double lon,
    required double accuracyM,
    this.altitudeM = const Value.absent(),
    this.altitudeAccuracyM = const Value.absent(),
    this.speedMps = const Value.absent(),
    this.speedAccuracyMps = const Value.absent(),
    this.speedFromGps = const Value.absent(),
    this.headingDeg = const Value.absent(),
    required bool accepted,
    this.rejectReason = const Value.absent(),
    this.distanceDeltaM = const Value.absent(),
    this.segment = const Value.absent(),
    required String source,
    this.demo = const Value.absent(),
  }) : tripId = Value(tripId),
       tsUtcMs = Value(tsUtcMs),
       monoUs = Value(monoUs),
       lat = Value(lat),
       lon = Value(lon),
       accuracyM = Value(accuracyM),
       accepted = Value(accepted),
       source = Value(source);
  static Insertable<LocationSample> custom({
    Expression<int>? id,
    Expression<int>? tripId,
    Expression<int>? tsUtcMs,
    Expression<int>? monoUs,
    Expression<double>? lat,
    Expression<double>? lon,
    Expression<double>? accuracyM,
    Expression<double>? altitudeM,
    Expression<double>? altitudeAccuracyM,
    Expression<double>? speedMps,
    Expression<double>? speedAccuracyMps,
    Expression<bool>? speedFromGps,
    Expression<double>? headingDeg,
    Expression<bool>? accepted,
    Expression<String>? rejectReason,
    Expression<double>? distanceDeltaM,
    Expression<int>? segment,
    Expression<String>? source,
    Expression<bool>? demo,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (tripId != null) 'trip_id': tripId,
      if (tsUtcMs != null) 'ts_utc_ms': tsUtcMs,
      if (monoUs != null) 'mono_us': monoUs,
      if (lat != null) 'lat': lat,
      if (lon != null) 'lon': lon,
      if (accuracyM != null) 'accuracy_m': accuracyM,
      if (altitudeM != null) 'altitude_m': altitudeM,
      if (altitudeAccuracyM != null) 'altitude_accuracy_m': altitudeAccuracyM,
      if (speedMps != null) 'speed_mps': speedMps,
      if (speedAccuracyMps != null) 'speed_accuracy_mps': speedAccuracyMps,
      if (speedFromGps != null) 'speed_from_gps': speedFromGps,
      if (headingDeg != null) 'heading_deg': headingDeg,
      if (accepted != null) 'accepted': accepted,
      if (rejectReason != null) 'reject_reason': rejectReason,
      if (distanceDeltaM != null) 'distance_delta_m': distanceDeltaM,
      if (segment != null) 'segment': segment,
      if (source != null) 'source': source,
      if (demo != null) 'demo': demo,
    });
  }

  LocationSamplesCompanion copyWith({
    Value<int>? id,
    Value<int>? tripId,
    Value<int>? tsUtcMs,
    Value<int>? monoUs,
    Value<double>? lat,
    Value<double>? lon,
    Value<double>? accuracyM,
    Value<double?>? altitudeM,
    Value<double?>? altitudeAccuracyM,
    Value<double?>? speedMps,
    Value<double?>? speedAccuracyMps,
    Value<bool>? speedFromGps,
    Value<double?>? headingDeg,
    Value<bool>? accepted,
    Value<String?>? rejectReason,
    Value<double>? distanceDeltaM,
    Value<int>? segment,
    Value<String>? source,
    Value<bool>? demo,
  }) {
    return LocationSamplesCompanion(
      id: id ?? this.id,
      tripId: tripId ?? this.tripId,
      tsUtcMs: tsUtcMs ?? this.tsUtcMs,
      monoUs: monoUs ?? this.monoUs,
      lat: lat ?? this.lat,
      lon: lon ?? this.lon,
      accuracyM: accuracyM ?? this.accuracyM,
      altitudeM: altitudeM ?? this.altitudeM,
      altitudeAccuracyM: altitudeAccuracyM ?? this.altitudeAccuracyM,
      speedMps: speedMps ?? this.speedMps,
      speedAccuracyMps: speedAccuracyMps ?? this.speedAccuracyMps,
      speedFromGps: speedFromGps ?? this.speedFromGps,
      headingDeg: headingDeg ?? this.headingDeg,
      accepted: accepted ?? this.accepted,
      rejectReason: rejectReason ?? this.rejectReason,
      distanceDeltaM: distanceDeltaM ?? this.distanceDeltaM,
      segment: segment ?? this.segment,
      source: source ?? this.source,
      demo: demo ?? this.demo,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (tripId.present) {
      map['trip_id'] = Variable<int>(tripId.value);
    }
    if (tsUtcMs.present) {
      map['ts_utc_ms'] = Variable<int>(tsUtcMs.value);
    }
    if (monoUs.present) {
      map['mono_us'] = Variable<int>(monoUs.value);
    }
    if (lat.present) {
      map['lat'] = Variable<double>(lat.value);
    }
    if (lon.present) {
      map['lon'] = Variable<double>(lon.value);
    }
    if (accuracyM.present) {
      map['accuracy_m'] = Variable<double>(accuracyM.value);
    }
    if (altitudeM.present) {
      map['altitude_m'] = Variable<double>(altitudeM.value);
    }
    if (altitudeAccuracyM.present) {
      map['altitude_accuracy_m'] = Variable<double>(altitudeAccuracyM.value);
    }
    if (speedMps.present) {
      map['speed_mps'] = Variable<double>(speedMps.value);
    }
    if (speedAccuracyMps.present) {
      map['speed_accuracy_mps'] = Variable<double>(speedAccuracyMps.value);
    }
    if (speedFromGps.present) {
      map['speed_from_gps'] = Variable<bool>(speedFromGps.value);
    }
    if (headingDeg.present) {
      map['heading_deg'] = Variable<double>(headingDeg.value);
    }
    if (accepted.present) {
      map['accepted'] = Variable<bool>(accepted.value);
    }
    if (rejectReason.present) {
      map['reject_reason'] = Variable<String>(rejectReason.value);
    }
    if (distanceDeltaM.present) {
      map['distance_delta_m'] = Variable<double>(distanceDeltaM.value);
    }
    if (segment.present) {
      map['segment'] = Variable<int>(segment.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (demo.present) {
      map['demo'] = Variable<bool>(demo.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocationSamplesCompanion(')
          ..write('id: $id, ')
          ..write('tripId: $tripId, ')
          ..write('tsUtcMs: $tsUtcMs, ')
          ..write('monoUs: $monoUs, ')
          ..write('lat: $lat, ')
          ..write('lon: $lon, ')
          ..write('accuracyM: $accuracyM, ')
          ..write('altitudeM: $altitudeM, ')
          ..write('altitudeAccuracyM: $altitudeAccuracyM, ')
          ..write('speedMps: $speedMps, ')
          ..write('speedAccuracyMps: $speedAccuracyMps, ')
          ..write('speedFromGps: $speedFromGps, ')
          ..write('headingDeg: $headingDeg, ')
          ..write('accepted: $accepted, ')
          ..write('rejectReason: $rejectReason, ')
          ..write('distanceDeltaM: $distanceDeltaM, ')
          ..write('segment: $segment, ')
          ..write('source: $source, ')
          ..write('demo: $demo')
          ..write(')'))
        .toString();
  }
}

class $MotionBatchesTable extends MotionBatches
    with TableInfo<$MotionBatchesTable, MotionBatche> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MotionBatchesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _tripIdMeta = const VerificationMeta('tripId');
  @override
  late final GeneratedColumn<int> tripId = GeneratedColumn<int>(
    'trip_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES trips (id)',
    ),
  );
  static const VerificationMeta _startUtcMsMeta = const VerificationMeta(
    'startUtcMs',
  );
  @override
  late final GeneratedColumn<int> startUtcMs = GeneratedColumn<int>(
    'start_utc_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startMonoUsMeta = const VerificationMeta(
    'startMonoUs',
  );
  @override
  late final GeneratedColumn<int> startMonoUs = GeneratedColumn<int>(
    'start_mono_us',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _durationMsMeta = const VerificationMeta(
    'durationMs',
  );
  @override
  late final GeneratedColumn<int> durationMs = GeneratedColumn<int>(
    'duration_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _frameCountMeta = const VerificationMeta(
    'frameCount',
  );
  @override
  late final GeneratedColumn<int> frameCount = GeneratedColumn<int>(
    'frame_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nominalHzMeta = const VerificationMeta(
    'nominalHz',
  );
  @override
  late final GeneratedColumn<int> nominalHz = GeneratedColumn<int>(
    'nominal_hz',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _packedDataMeta = const VerificationMeta(
    'packedData',
  );
  @override
  late final GeneratedColumn<Uint8List> packedData = GeneratedColumn<Uint8List>(
    'packed_data',
    aliasedName,
    false,
    type: DriftSqlType.blob,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _hasAccelMeta = const VerificationMeta(
    'hasAccel',
  );
  @override
  late final GeneratedColumn<bool> hasAccel = GeneratedColumn<bool>(
    'has_accel',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("has_accel" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _hasLinearMeta = const VerificationMeta(
    'hasLinear',
  );
  @override
  late final GeneratedColumn<bool> hasLinear = GeneratedColumn<bool>(
    'has_linear',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("has_linear" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _hasGyroMeta = const VerificationMeta(
    'hasGyro',
  );
  @override
  late final GeneratedColumn<bool> hasGyro = GeneratedColumn<bool>(
    'has_gyro',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("has_gyro" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _hasPressureMeta = const VerificationMeta(
    'hasPressure',
  );
  @override
  late final GeneratedColumn<bool> hasPressure = GeneratedColumn<bool>(
    'has_pressure',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("has_pressure" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _calibratedMeta = const VerificationMeta(
    'calibrated',
  );
  @override
  late final GeneratedColumn<bool> calibrated = GeneratedColumn<bool>(
    'calibrated',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("calibrated" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _calibrationQualityMeta =
      const VerificationMeta('calibrationQuality');
  @override
  late final GeneratedColumn<double> calibrationQuality =
      GeneratedColumn<double>(
        'calibration_quality',
        aliasedName,
        true,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _maxLongitudinalGMeta = const VerificationMeta(
    'maxLongitudinalG',
  );
  @override
  late final GeneratedColumn<double> maxLongitudinalG = GeneratedColumn<double>(
    'max_longitudinal_g',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _minLongitudinalGMeta = const VerificationMeta(
    'minLongitudinalG',
  );
  @override
  late final GeneratedColumn<double> minLongitudinalG = GeneratedColumn<double>(
    'min_longitudinal_g',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _maxLateralAbsGMeta = const VerificationMeta(
    'maxLateralAbsG',
  );
  @override
  late final GeneratedColumn<double> maxLateralAbsG = GeneratedColumn<double>(
    'max_lateral_abs_g',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _maxMagnitudeGMeta = const VerificationMeta(
    'maxMagnitudeG',
  );
  @override
  late final GeneratedColumn<double> maxMagnitudeG = GeneratedColumn<double>(
    'max_magnitude_g',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _demoMeta = const VerificationMeta('demo');
  @override
  late final GeneratedColumn<bool> demo = GeneratedColumn<bool>(
    'demo',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("demo" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    tripId,
    startUtcMs,
    startMonoUs,
    durationMs,
    frameCount,
    nominalHz,
    packedData,
    hasAccel,
    hasLinear,
    hasGyro,
    hasPressure,
    calibrated,
    calibrationQuality,
    maxLongitudinalG,
    minLongitudinalG,
    maxLateralAbsG,
    maxMagnitudeG,
    source,
    demo,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'motion_batches';
  @override
  VerificationContext validateIntegrity(
    Insertable<MotionBatche> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('trip_id')) {
      context.handle(
        _tripIdMeta,
        tripId.isAcceptableOrUnknown(data['trip_id']!, _tripIdMeta),
      );
    } else if (isInserting) {
      context.missing(_tripIdMeta);
    }
    if (data.containsKey('start_utc_ms')) {
      context.handle(
        _startUtcMsMeta,
        startUtcMs.isAcceptableOrUnknown(
          data['start_utc_ms']!,
          _startUtcMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_startUtcMsMeta);
    }
    if (data.containsKey('start_mono_us')) {
      context.handle(
        _startMonoUsMeta,
        startMonoUs.isAcceptableOrUnknown(
          data['start_mono_us']!,
          _startMonoUsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_startMonoUsMeta);
    }
    if (data.containsKey('duration_ms')) {
      context.handle(
        _durationMsMeta,
        durationMs.isAcceptableOrUnknown(data['duration_ms']!, _durationMsMeta),
      );
    } else if (isInserting) {
      context.missing(_durationMsMeta);
    }
    if (data.containsKey('frame_count')) {
      context.handle(
        _frameCountMeta,
        frameCount.isAcceptableOrUnknown(data['frame_count']!, _frameCountMeta),
      );
    } else if (isInserting) {
      context.missing(_frameCountMeta);
    }
    if (data.containsKey('nominal_hz')) {
      context.handle(
        _nominalHzMeta,
        nominalHz.isAcceptableOrUnknown(data['nominal_hz']!, _nominalHzMeta),
      );
    } else if (isInserting) {
      context.missing(_nominalHzMeta);
    }
    if (data.containsKey('packed_data')) {
      context.handle(
        _packedDataMeta,
        packedData.isAcceptableOrUnknown(data['packed_data']!, _packedDataMeta),
      );
    } else if (isInserting) {
      context.missing(_packedDataMeta);
    }
    if (data.containsKey('has_accel')) {
      context.handle(
        _hasAccelMeta,
        hasAccel.isAcceptableOrUnknown(data['has_accel']!, _hasAccelMeta),
      );
    }
    if (data.containsKey('has_linear')) {
      context.handle(
        _hasLinearMeta,
        hasLinear.isAcceptableOrUnknown(data['has_linear']!, _hasLinearMeta),
      );
    }
    if (data.containsKey('has_gyro')) {
      context.handle(
        _hasGyroMeta,
        hasGyro.isAcceptableOrUnknown(data['has_gyro']!, _hasGyroMeta),
      );
    }
    if (data.containsKey('has_pressure')) {
      context.handle(
        _hasPressureMeta,
        hasPressure.isAcceptableOrUnknown(
          data['has_pressure']!,
          _hasPressureMeta,
        ),
      );
    }
    if (data.containsKey('calibrated')) {
      context.handle(
        _calibratedMeta,
        calibrated.isAcceptableOrUnknown(data['calibrated']!, _calibratedMeta),
      );
    }
    if (data.containsKey('calibration_quality')) {
      context.handle(
        _calibrationQualityMeta,
        calibrationQuality.isAcceptableOrUnknown(
          data['calibration_quality']!,
          _calibrationQualityMeta,
        ),
      );
    }
    if (data.containsKey('max_longitudinal_g')) {
      context.handle(
        _maxLongitudinalGMeta,
        maxLongitudinalG.isAcceptableOrUnknown(
          data['max_longitudinal_g']!,
          _maxLongitudinalGMeta,
        ),
      );
    }
    if (data.containsKey('min_longitudinal_g')) {
      context.handle(
        _minLongitudinalGMeta,
        minLongitudinalG.isAcceptableOrUnknown(
          data['min_longitudinal_g']!,
          _minLongitudinalGMeta,
        ),
      );
    }
    if (data.containsKey('max_lateral_abs_g')) {
      context.handle(
        _maxLateralAbsGMeta,
        maxLateralAbsG.isAcceptableOrUnknown(
          data['max_lateral_abs_g']!,
          _maxLateralAbsGMeta,
        ),
      );
    }
    if (data.containsKey('max_magnitude_g')) {
      context.handle(
        _maxMagnitudeGMeta,
        maxMagnitudeG.isAcceptableOrUnknown(
          data['max_magnitude_g']!,
          _maxMagnitudeGMeta,
        ),
      );
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    if (data.containsKey('demo')) {
      context.handle(
        _demoMeta,
        demo.isAcceptableOrUnknown(data['demo']!, _demoMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MotionBatche map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MotionBatche(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      tripId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}trip_id'],
      )!,
      startUtcMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}start_utc_ms'],
      )!,
      startMonoUs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}start_mono_us'],
      )!,
      durationMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_ms'],
      )!,
      frameCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}frame_count'],
      )!,
      nominalHz: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}nominal_hz'],
      )!,
      packedData: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}packed_data'],
      )!,
      hasAccel: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}has_accel'],
      )!,
      hasLinear: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}has_linear'],
      )!,
      hasGyro: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}has_gyro'],
      )!,
      hasPressure: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}has_pressure'],
      )!,
      calibrated: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}calibrated'],
      )!,
      calibrationQuality: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}calibration_quality'],
      ),
      maxLongitudinalG: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}max_longitudinal_g'],
      ),
      minLongitudinalG: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}min_longitudinal_g'],
      ),
      maxLateralAbsG: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}max_lateral_abs_g'],
      ),
      maxMagnitudeG: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}max_magnitude_g'],
      ),
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      demo: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}demo'],
      )!,
    );
  }

  @override
  $MotionBatchesTable createAlias(String alias) {
    return $MotionBatchesTable(attachedDatabase, alias);
  }
}

class MotionBatche extends DataClass implements Insertable<MotionBatche> {
  final int id;
  final int tripId;
  final int startUtcMs;
  final int startMonoUs;
  final int durationMs;
  final int frameCount;
  final int nominalHz;
  final Uint8List packedData;
  final bool hasAccel;
  final bool hasLinear;
  final bool hasGyro;
  final bool hasPressure;
  final bool calibrated;
  final double? calibrationQuality;
  final double? maxLongitudinalG;
  final double? minLongitudinalG;
  final double? maxLateralAbsG;
  final double? maxMagnitudeG;
  final String source;
  final bool demo;
  const MotionBatche({
    required this.id,
    required this.tripId,
    required this.startUtcMs,
    required this.startMonoUs,
    required this.durationMs,
    required this.frameCount,
    required this.nominalHz,
    required this.packedData,
    required this.hasAccel,
    required this.hasLinear,
    required this.hasGyro,
    required this.hasPressure,
    required this.calibrated,
    this.calibrationQuality,
    this.maxLongitudinalG,
    this.minLongitudinalG,
    this.maxLateralAbsG,
    this.maxMagnitudeG,
    required this.source,
    required this.demo,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['trip_id'] = Variable<int>(tripId);
    map['start_utc_ms'] = Variable<int>(startUtcMs);
    map['start_mono_us'] = Variable<int>(startMonoUs);
    map['duration_ms'] = Variable<int>(durationMs);
    map['frame_count'] = Variable<int>(frameCount);
    map['nominal_hz'] = Variable<int>(nominalHz);
    map['packed_data'] = Variable<Uint8List>(packedData);
    map['has_accel'] = Variable<bool>(hasAccel);
    map['has_linear'] = Variable<bool>(hasLinear);
    map['has_gyro'] = Variable<bool>(hasGyro);
    map['has_pressure'] = Variable<bool>(hasPressure);
    map['calibrated'] = Variable<bool>(calibrated);
    if (!nullToAbsent || calibrationQuality != null) {
      map['calibration_quality'] = Variable<double>(calibrationQuality);
    }
    if (!nullToAbsent || maxLongitudinalG != null) {
      map['max_longitudinal_g'] = Variable<double>(maxLongitudinalG);
    }
    if (!nullToAbsent || minLongitudinalG != null) {
      map['min_longitudinal_g'] = Variable<double>(minLongitudinalG);
    }
    if (!nullToAbsent || maxLateralAbsG != null) {
      map['max_lateral_abs_g'] = Variable<double>(maxLateralAbsG);
    }
    if (!nullToAbsent || maxMagnitudeG != null) {
      map['max_magnitude_g'] = Variable<double>(maxMagnitudeG);
    }
    map['source'] = Variable<String>(source);
    map['demo'] = Variable<bool>(demo);
    return map;
  }

  MotionBatchesCompanion toCompanion(bool nullToAbsent) {
    return MotionBatchesCompanion(
      id: Value(id),
      tripId: Value(tripId),
      startUtcMs: Value(startUtcMs),
      startMonoUs: Value(startMonoUs),
      durationMs: Value(durationMs),
      frameCount: Value(frameCount),
      nominalHz: Value(nominalHz),
      packedData: Value(packedData),
      hasAccel: Value(hasAccel),
      hasLinear: Value(hasLinear),
      hasGyro: Value(hasGyro),
      hasPressure: Value(hasPressure),
      calibrated: Value(calibrated),
      calibrationQuality: calibrationQuality == null && nullToAbsent
          ? const Value.absent()
          : Value(calibrationQuality),
      maxLongitudinalG: maxLongitudinalG == null && nullToAbsent
          ? const Value.absent()
          : Value(maxLongitudinalG),
      minLongitudinalG: minLongitudinalG == null && nullToAbsent
          ? const Value.absent()
          : Value(minLongitudinalG),
      maxLateralAbsG: maxLateralAbsG == null && nullToAbsent
          ? const Value.absent()
          : Value(maxLateralAbsG),
      maxMagnitudeG: maxMagnitudeG == null && nullToAbsent
          ? const Value.absent()
          : Value(maxMagnitudeG),
      source: Value(source),
      demo: Value(demo),
    );
  }

  factory MotionBatche.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MotionBatche(
      id: serializer.fromJson<int>(json['id']),
      tripId: serializer.fromJson<int>(json['tripId']),
      startUtcMs: serializer.fromJson<int>(json['startUtcMs']),
      startMonoUs: serializer.fromJson<int>(json['startMonoUs']),
      durationMs: serializer.fromJson<int>(json['durationMs']),
      frameCount: serializer.fromJson<int>(json['frameCount']),
      nominalHz: serializer.fromJson<int>(json['nominalHz']),
      packedData: serializer.fromJson<Uint8List>(json['packedData']),
      hasAccel: serializer.fromJson<bool>(json['hasAccel']),
      hasLinear: serializer.fromJson<bool>(json['hasLinear']),
      hasGyro: serializer.fromJson<bool>(json['hasGyro']),
      hasPressure: serializer.fromJson<bool>(json['hasPressure']),
      calibrated: serializer.fromJson<bool>(json['calibrated']),
      calibrationQuality: serializer.fromJson<double?>(
        json['calibrationQuality'],
      ),
      maxLongitudinalG: serializer.fromJson<double?>(json['maxLongitudinalG']),
      minLongitudinalG: serializer.fromJson<double?>(json['minLongitudinalG']),
      maxLateralAbsG: serializer.fromJson<double?>(json['maxLateralAbsG']),
      maxMagnitudeG: serializer.fromJson<double?>(json['maxMagnitudeG']),
      source: serializer.fromJson<String>(json['source']),
      demo: serializer.fromJson<bool>(json['demo']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'tripId': serializer.toJson<int>(tripId),
      'startUtcMs': serializer.toJson<int>(startUtcMs),
      'startMonoUs': serializer.toJson<int>(startMonoUs),
      'durationMs': serializer.toJson<int>(durationMs),
      'frameCount': serializer.toJson<int>(frameCount),
      'nominalHz': serializer.toJson<int>(nominalHz),
      'packedData': serializer.toJson<Uint8List>(packedData),
      'hasAccel': serializer.toJson<bool>(hasAccel),
      'hasLinear': serializer.toJson<bool>(hasLinear),
      'hasGyro': serializer.toJson<bool>(hasGyro),
      'hasPressure': serializer.toJson<bool>(hasPressure),
      'calibrated': serializer.toJson<bool>(calibrated),
      'calibrationQuality': serializer.toJson<double?>(calibrationQuality),
      'maxLongitudinalG': serializer.toJson<double?>(maxLongitudinalG),
      'minLongitudinalG': serializer.toJson<double?>(minLongitudinalG),
      'maxLateralAbsG': serializer.toJson<double?>(maxLateralAbsG),
      'maxMagnitudeG': serializer.toJson<double?>(maxMagnitudeG),
      'source': serializer.toJson<String>(source),
      'demo': serializer.toJson<bool>(demo),
    };
  }

  MotionBatche copyWith({
    int? id,
    int? tripId,
    int? startUtcMs,
    int? startMonoUs,
    int? durationMs,
    int? frameCount,
    int? nominalHz,
    Uint8List? packedData,
    bool? hasAccel,
    bool? hasLinear,
    bool? hasGyro,
    bool? hasPressure,
    bool? calibrated,
    Value<double?> calibrationQuality = const Value.absent(),
    Value<double?> maxLongitudinalG = const Value.absent(),
    Value<double?> minLongitudinalG = const Value.absent(),
    Value<double?> maxLateralAbsG = const Value.absent(),
    Value<double?> maxMagnitudeG = const Value.absent(),
    String? source,
    bool? demo,
  }) => MotionBatche(
    id: id ?? this.id,
    tripId: tripId ?? this.tripId,
    startUtcMs: startUtcMs ?? this.startUtcMs,
    startMonoUs: startMonoUs ?? this.startMonoUs,
    durationMs: durationMs ?? this.durationMs,
    frameCount: frameCount ?? this.frameCount,
    nominalHz: nominalHz ?? this.nominalHz,
    packedData: packedData ?? this.packedData,
    hasAccel: hasAccel ?? this.hasAccel,
    hasLinear: hasLinear ?? this.hasLinear,
    hasGyro: hasGyro ?? this.hasGyro,
    hasPressure: hasPressure ?? this.hasPressure,
    calibrated: calibrated ?? this.calibrated,
    calibrationQuality: calibrationQuality.present
        ? calibrationQuality.value
        : this.calibrationQuality,
    maxLongitudinalG: maxLongitudinalG.present
        ? maxLongitudinalG.value
        : this.maxLongitudinalG,
    minLongitudinalG: minLongitudinalG.present
        ? minLongitudinalG.value
        : this.minLongitudinalG,
    maxLateralAbsG: maxLateralAbsG.present
        ? maxLateralAbsG.value
        : this.maxLateralAbsG,
    maxMagnitudeG: maxMagnitudeG.present
        ? maxMagnitudeG.value
        : this.maxMagnitudeG,
    source: source ?? this.source,
    demo: demo ?? this.demo,
  );
  MotionBatche copyWithCompanion(MotionBatchesCompanion data) {
    return MotionBatche(
      id: data.id.present ? data.id.value : this.id,
      tripId: data.tripId.present ? data.tripId.value : this.tripId,
      startUtcMs: data.startUtcMs.present
          ? data.startUtcMs.value
          : this.startUtcMs,
      startMonoUs: data.startMonoUs.present
          ? data.startMonoUs.value
          : this.startMonoUs,
      durationMs: data.durationMs.present
          ? data.durationMs.value
          : this.durationMs,
      frameCount: data.frameCount.present
          ? data.frameCount.value
          : this.frameCount,
      nominalHz: data.nominalHz.present ? data.nominalHz.value : this.nominalHz,
      packedData: data.packedData.present
          ? data.packedData.value
          : this.packedData,
      hasAccel: data.hasAccel.present ? data.hasAccel.value : this.hasAccel,
      hasLinear: data.hasLinear.present ? data.hasLinear.value : this.hasLinear,
      hasGyro: data.hasGyro.present ? data.hasGyro.value : this.hasGyro,
      hasPressure: data.hasPressure.present
          ? data.hasPressure.value
          : this.hasPressure,
      calibrated: data.calibrated.present
          ? data.calibrated.value
          : this.calibrated,
      calibrationQuality: data.calibrationQuality.present
          ? data.calibrationQuality.value
          : this.calibrationQuality,
      maxLongitudinalG: data.maxLongitudinalG.present
          ? data.maxLongitudinalG.value
          : this.maxLongitudinalG,
      minLongitudinalG: data.minLongitudinalG.present
          ? data.minLongitudinalG.value
          : this.minLongitudinalG,
      maxLateralAbsG: data.maxLateralAbsG.present
          ? data.maxLateralAbsG.value
          : this.maxLateralAbsG,
      maxMagnitudeG: data.maxMagnitudeG.present
          ? data.maxMagnitudeG.value
          : this.maxMagnitudeG,
      source: data.source.present ? data.source.value : this.source,
      demo: data.demo.present ? data.demo.value : this.demo,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MotionBatche(')
          ..write('id: $id, ')
          ..write('tripId: $tripId, ')
          ..write('startUtcMs: $startUtcMs, ')
          ..write('startMonoUs: $startMonoUs, ')
          ..write('durationMs: $durationMs, ')
          ..write('frameCount: $frameCount, ')
          ..write('nominalHz: $nominalHz, ')
          ..write('packedData: $packedData, ')
          ..write('hasAccel: $hasAccel, ')
          ..write('hasLinear: $hasLinear, ')
          ..write('hasGyro: $hasGyro, ')
          ..write('hasPressure: $hasPressure, ')
          ..write('calibrated: $calibrated, ')
          ..write('calibrationQuality: $calibrationQuality, ')
          ..write('maxLongitudinalG: $maxLongitudinalG, ')
          ..write('minLongitudinalG: $minLongitudinalG, ')
          ..write('maxLateralAbsG: $maxLateralAbsG, ')
          ..write('maxMagnitudeG: $maxMagnitudeG, ')
          ..write('source: $source, ')
          ..write('demo: $demo')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    tripId,
    startUtcMs,
    startMonoUs,
    durationMs,
    frameCount,
    nominalHz,
    $driftBlobEquality.hash(packedData),
    hasAccel,
    hasLinear,
    hasGyro,
    hasPressure,
    calibrated,
    calibrationQuality,
    maxLongitudinalG,
    minLongitudinalG,
    maxLateralAbsG,
    maxMagnitudeG,
    source,
    demo,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MotionBatche &&
          other.id == this.id &&
          other.tripId == this.tripId &&
          other.startUtcMs == this.startUtcMs &&
          other.startMonoUs == this.startMonoUs &&
          other.durationMs == this.durationMs &&
          other.frameCount == this.frameCount &&
          other.nominalHz == this.nominalHz &&
          $driftBlobEquality.equals(other.packedData, this.packedData) &&
          other.hasAccel == this.hasAccel &&
          other.hasLinear == this.hasLinear &&
          other.hasGyro == this.hasGyro &&
          other.hasPressure == this.hasPressure &&
          other.calibrated == this.calibrated &&
          other.calibrationQuality == this.calibrationQuality &&
          other.maxLongitudinalG == this.maxLongitudinalG &&
          other.minLongitudinalG == this.minLongitudinalG &&
          other.maxLateralAbsG == this.maxLateralAbsG &&
          other.maxMagnitudeG == this.maxMagnitudeG &&
          other.source == this.source &&
          other.demo == this.demo);
}

class MotionBatchesCompanion extends UpdateCompanion<MotionBatche> {
  final Value<int> id;
  final Value<int> tripId;
  final Value<int> startUtcMs;
  final Value<int> startMonoUs;
  final Value<int> durationMs;
  final Value<int> frameCount;
  final Value<int> nominalHz;
  final Value<Uint8List> packedData;
  final Value<bool> hasAccel;
  final Value<bool> hasLinear;
  final Value<bool> hasGyro;
  final Value<bool> hasPressure;
  final Value<bool> calibrated;
  final Value<double?> calibrationQuality;
  final Value<double?> maxLongitudinalG;
  final Value<double?> minLongitudinalG;
  final Value<double?> maxLateralAbsG;
  final Value<double?> maxMagnitudeG;
  final Value<String> source;
  final Value<bool> demo;
  const MotionBatchesCompanion({
    this.id = const Value.absent(),
    this.tripId = const Value.absent(),
    this.startUtcMs = const Value.absent(),
    this.startMonoUs = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.frameCount = const Value.absent(),
    this.nominalHz = const Value.absent(),
    this.packedData = const Value.absent(),
    this.hasAccel = const Value.absent(),
    this.hasLinear = const Value.absent(),
    this.hasGyro = const Value.absent(),
    this.hasPressure = const Value.absent(),
    this.calibrated = const Value.absent(),
    this.calibrationQuality = const Value.absent(),
    this.maxLongitudinalG = const Value.absent(),
    this.minLongitudinalG = const Value.absent(),
    this.maxLateralAbsG = const Value.absent(),
    this.maxMagnitudeG = const Value.absent(),
    this.source = const Value.absent(),
    this.demo = const Value.absent(),
  });
  MotionBatchesCompanion.insert({
    this.id = const Value.absent(),
    required int tripId,
    required int startUtcMs,
    required int startMonoUs,
    required int durationMs,
    required int frameCount,
    required int nominalHz,
    required Uint8List packedData,
    this.hasAccel = const Value.absent(),
    this.hasLinear = const Value.absent(),
    this.hasGyro = const Value.absent(),
    this.hasPressure = const Value.absent(),
    this.calibrated = const Value.absent(),
    this.calibrationQuality = const Value.absent(),
    this.maxLongitudinalG = const Value.absent(),
    this.minLongitudinalG = const Value.absent(),
    this.maxLateralAbsG = const Value.absent(),
    this.maxMagnitudeG = const Value.absent(),
    required String source,
    this.demo = const Value.absent(),
  }) : tripId = Value(tripId),
       startUtcMs = Value(startUtcMs),
       startMonoUs = Value(startMonoUs),
       durationMs = Value(durationMs),
       frameCount = Value(frameCount),
       nominalHz = Value(nominalHz),
       packedData = Value(packedData),
       source = Value(source);
  static Insertable<MotionBatche> custom({
    Expression<int>? id,
    Expression<int>? tripId,
    Expression<int>? startUtcMs,
    Expression<int>? startMonoUs,
    Expression<int>? durationMs,
    Expression<int>? frameCount,
    Expression<int>? nominalHz,
    Expression<Uint8List>? packedData,
    Expression<bool>? hasAccel,
    Expression<bool>? hasLinear,
    Expression<bool>? hasGyro,
    Expression<bool>? hasPressure,
    Expression<bool>? calibrated,
    Expression<double>? calibrationQuality,
    Expression<double>? maxLongitudinalG,
    Expression<double>? minLongitudinalG,
    Expression<double>? maxLateralAbsG,
    Expression<double>? maxMagnitudeG,
    Expression<String>? source,
    Expression<bool>? demo,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (tripId != null) 'trip_id': tripId,
      if (startUtcMs != null) 'start_utc_ms': startUtcMs,
      if (startMonoUs != null) 'start_mono_us': startMonoUs,
      if (durationMs != null) 'duration_ms': durationMs,
      if (frameCount != null) 'frame_count': frameCount,
      if (nominalHz != null) 'nominal_hz': nominalHz,
      if (packedData != null) 'packed_data': packedData,
      if (hasAccel != null) 'has_accel': hasAccel,
      if (hasLinear != null) 'has_linear': hasLinear,
      if (hasGyro != null) 'has_gyro': hasGyro,
      if (hasPressure != null) 'has_pressure': hasPressure,
      if (calibrated != null) 'calibrated': calibrated,
      if (calibrationQuality != null) 'calibration_quality': calibrationQuality,
      if (maxLongitudinalG != null) 'max_longitudinal_g': maxLongitudinalG,
      if (minLongitudinalG != null) 'min_longitudinal_g': minLongitudinalG,
      if (maxLateralAbsG != null) 'max_lateral_abs_g': maxLateralAbsG,
      if (maxMagnitudeG != null) 'max_magnitude_g': maxMagnitudeG,
      if (source != null) 'source': source,
      if (demo != null) 'demo': demo,
    });
  }

  MotionBatchesCompanion copyWith({
    Value<int>? id,
    Value<int>? tripId,
    Value<int>? startUtcMs,
    Value<int>? startMonoUs,
    Value<int>? durationMs,
    Value<int>? frameCount,
    Value<int>? nominalHz,
    Value<Uint8List>? packedData,
    Value<bool>? hasAccel,
    Value<bool>? hasLinear,
    Value<bool>? hasGyro,
    Value<bool>? hasPressure,
    Value<bool>? calibrated,
    Value<double?>? calibrationQuality,
    Value<double?>? maxLongitudinalG,
    Value<double?>? minLongitudinalG,
    Value<double?>? maxLateralAbsG,
    Value<double?>? maxMagnitudeG,
    Value<String>? source,
    Value<bool>? demo,
  }) {
    return MotionBatchesCompanion(
      id: id ?? this.id,
      tripId: tripId ?? this.tripId,
      startUtcMs: startUtcMs ?? this.startUtcMs,
      startMonoUs: startMonoUs ?? this.startMonoUs,
      durationMs: durationMs ?? this.durationMs,
      frameCount: frameCount ?? this.frameCount,
      nominalHz: nominalHz ?? this.nominalHz,
      packedData: packedData ?? this.packedData,
      hasAccel: hasAccel ?? this.hasAccel,
      hasLinear: hasLinear ?? this.hasLinear,
      hasGyro: hasGyro ?? this.hasGyro,
      hasPressure: hasPressure ?? this.hasPressure,
      calibrated: calibrated ?? this.calibrated,
      calibrationQuality: calibrationQuality ?? this.calibrationQuality,
      maxLongitudinalG: maxLongitudinalG ?? this.maxLongitudinalG,
      minLongitudinalG: minLongitudinalG ?? this.minLongitudinalG,
      maxLateralAbsG: maxLateralAbsG ?? this.maxLateralAbsG,
      maxMagnitudeG: maxMagnitudeG ?? this.maxMagnitudeG,
      source: source ?? this.source,
      demo: demo ?? this.demo,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (tripId.present) {
      map['trip_id'] = Variable<int>(tripId.value);
    }
    if (startUtcMs.present) {
      map['start_utc_ms'] = Variable<int>(startUtcMs.value);
    }
    if (startMonoUs.present) {
      map['start_mono_us'] = Variable<int>(startMonoUs.value);
    }
    if (durationMs.present) {
      map['duration_ms'] = Variable<int>(durationMs.value);
    }
    if (frameCount.present) {
      map['frame_count'] = Variable<int>(frameCount.value);
    }
    if (nominalHz.present) {
      map['nominal_hz'] = Variable<int>(nominalHz.value);
    }
    if (packedData.present) {
      map['packed_data'] = Variable<Uint8List>(packedData.value);
    }
    if (hasAccel.present) {
      map['has_accel'] = Variable<bool>(hasAccel.value);
    }
    if (hasLinear.present) {
      map['has_linear'] = Variable<bool>(hasLinear.value);
    }
    if (hasGyro.present) {
      map['has_gyro'] = Variable<bool>(hasGyro.value);
    }
    if (hasPressure.present) {
      map['has_pressure'] = Variable<bool>(hasPressure.value);
    }
    if (calibrated.present) {
      map['calibrated'] = Variable<bool>(calibrated.value);
    }
    if (calibrationQuality.present) {
      map['calibration_quality'] = Variable<double>(calibrationQuality.value);
    }
    if (maxLongitudinalG.present) {
      map['max_longitudinal_g'] = Variable<double>(maxLongitudinalG.value);
    }
    if (minLongitudinalG.present) {
      map['min_longitudinal_g'] = Variable<double>(minLongitudinalG.value);
    }
    if (maxLateralAbsG.present) {
      map['max_lateral_abs_g'] = Variable<double>(maxLateralAbsG.value);
    }
    if (maxMagnitudeG.present) {
      map['max_magnitude_g'] = Variable<double>(maxMagnitudeG.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (demo.present) {
      map['demo'] = Variable<bool>(demo.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MotionBatchesCompanion(')
          ..write('id: $id, ')
          ..write('tripId: $tripId, ')
          ..write('startUtcMs: $startUtcMs, ')
          ..write('startMonoUs: $startMonoUs, ')
          ..write('durationMs: $durationMs, ')
          ..write('frameCount: $frameCount, ')
          ..write('nominalHz: $nominalHz, ')
          ..write('packedData: $packedData, ')
          ..write('hasAccel: $hasAccel, ')
          ..write('hasLinear: $hasLinear, ')
          ..write('hasGyro: $hasGyro, ')
          ..write('hasPressure: $hasPressure, ')
          ..write('calibrated: $calibrated, ')
          ..write('calibrationQuality: $calibrationQuality, ')
          ..write('maxLongitudinalG: $maxLongitudinalG, ')
          ..write('minLongitudinalG: $minLongitudinalG, ')
          ..write('maxLateralAbsG: $maxLateralAbsG, ')
          ..write('maxMagnitudeG: $maxMagnitudeG, ')
          ..write('source: $source, ')
          ..write('demo: $demo')
          ..write(')'))
        .toString();
  }
}

class $ObdSamplesTable extends ObdSamples
    with TableInfo<$ObdSamplesTable, ObdSample> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ObdSamplesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _tripIdMeta = const VerificationMeta('tripId');
  @override
  late final GeneratedColumn<int> tripId = GeneratedColumn<int>(
    'trip_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES trips (id)',
    ),
  );
  static const VerificationMeta _tsUtcMsMeta = const VerificationMeta(
    'tsUtcMs',
  );
  @override
  late final GeneratedColumn<int> tsUtcMs = GeneratedColumn<int>(
    'ts_utc_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _monoUsMeta = const VerificationMeta('monoUs');
  @override
  late final GeneratedColumn<int> monoUs = GeneratedColumn<int>(
    'mono_us',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pidMeta = const VerificationMeta('pid');
  @override
  late final GeneratedColumn<String> pid = GeneratedColumn<String>(
    'pid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<double> value = GeneratedColumn<double>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unitMeta = const VerificationMeta('unit');
  @override
  late final GeneratedColumn<String> unit = GeneratedColumn<String>(
    'unit',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _qualityMeta = const VerificationMeta(
    'quality',
  );
  @override
  late final GeneratedColumn<String> quality = GeneratedColumn<String>(
    'quality',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rawHexMeta = const VerificationMeta('rawHex');
  @override
  late final GeneratedColumn<String> rawHex = GeneratedColumn<String>(
    'raw_hex',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _demoMeta = const VerificationMeta('demo');
  @override
  late final GeneratedColumn<bool> demo = GeneratedColumn<bool>(
    'demo',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("demo" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    tripId,
    tsUtcMs,
    monoUs,
    pid,
    name,
    value,
    unit,
    quality,
    source,
    rawHex,
    demo,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'obd_samples';
  @override
  VerificationContext validateIntegrity(
    Insertable<ObdSample> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('trip_id')) {
      context.handle(
        _tripIdMeta,
        tripId.isAcceptableOrUnknown(data['trip_id']!, _tripIdMeta),
      );
    } else if (isInserting) {
      context.missing(_tripIdMeta);
    }
    if (data.containsKey('ts_utc_ms')) {
      context.handle(
        _tsUtcMsMeta,
        tsUtcMs.isAcceptableOrUnknown(data['ts_utc_ms']!, _tsUtcMsMeta),
      );
    } else if (isInserting) {
      context.missing(_tsUtcMsMeta);
    }
    if (data.containsKey('mono_us')) {
      context.handle(
        _monoUsMeta,
        monoUs.isAcceptableOrUnknown(data['mono_us']!, _monoUsMeta),
      );
    } else if (isInserting) {
      context.missing(_monoUsMeta);
    }
    if (data.containsKey('pid')) {
      context.handle(
        _pidMeta,
        pid.isAcceptableOrUnknown(data['pid']!, _pidMeta),
      );
    } else if (isInserting) {
      context.missing(_pidMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    if (data.containsKey('unit')) {
      context.handle(
        _unitMeta,
        unit.isAcceptableOrUnknown(data['unit']!, _unitMeta),
      );
    } else if (isInserting) {
      context.missing(_unitMeta);
    }
    if (data.containsKey('quality')) {
      context.handle(
        _qualityMeta,
        quality.isAcceptableOrUnknown(data['quality']!, _qualityMeta),
      );
    } else if (isInserting) {
      context.missing(_qualityMeta);
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    if (data.containsKey('raw_hex')) {
      context.handle(
        _rawHexMeta,
        rawHex.isAcceptableOrUnknown(data['raw_hex']!, _rawHexMeta),
      );
    }
    if (data.containsKey('demo')) {
      context.handle(
        _demoMeta,
        demo.isAcceptableOrUnknown(data['demo']!, _demoMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ObdSample map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ObdSample(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      tripId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}trip_id'],
      )!,
      tsUtcMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ts_utc_ms'],
      )!,
      monoUs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}mono_us'],
      )!,
      pid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pid'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}value'],
      )!,
      unit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit'],
      )!,
      quality: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}quality'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      rawHex: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}raw_hex'],
      ),
      demo: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}demo'],
      )!,
    );
  }

  @override
  $ObdSamplesTable createAlias(String alias) {
    return $ObdSamplesTable(attachedDatabase, alias);
  }
}

class ObdSample extends DataClass implements Insertable<ObdSample> {
  final int id;
  final int tripId;
  final int tsUtcMs;
  final int monoUs;
  final String pid;
  final String name;
  final double value;
  final String unit;
  final String quality;
  final String source;
  final String? rawHex;
  final bool demo;
  const ObdSample({
    required this.id,
    required this.tripId,
    required this.tsUtcMs,
    required this.monoUs,
    required this.pid,
    required this.name,
    required this.value,
    required this.unit,
    required this.quality,
    required this.source,
    this.rawHex,
    required this.demo,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['trip_id'] = Variable<int>(tripId);
    map['ts_utc_ms'] = Variable<int>(tsUtcMs);
    map['mono_us'] = Variable<int>(monoUs);
    map['pid'] = Variable<String>(pid);
    map['name'] = Variable<String>(name);
    map['value'] = Variable<double>(value);
    map['unit'] = Variable<String>(unit);
    map['quality'] = Variable<String>(quality);
    map['source'] = Variable<String>(source);
    if (!nullToAbsent || rawHex != null) {
      map['raw_hex'] = Variable<String>(rawHex);
    }
    map['demo'] = Variable<bool>(demo);
    return map;
  }

  ObdSamplesCompanion toCompanion(bool nullToAbsent) {
    return ObdSamplesCompanion(
      id: Value(id),
      tripId: Value(tripId),
      tsUtcMs: Value(tsUtcMs),
      monoUs: Value(monoUs),
      pid: Value(pid),
      name: Value(name),
      value: Value(value),
      unit: Value(unit),
      quality: Value(quality),
      source: Value(source),
      rawHex: rawHex == null && nullToAbsent
          ? const Value.absent()
          : Value(rawHex),
      demo: Value(demo),
    );
  }

  factory ObdSample.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ObdSample(
      id: serializer.fromJson<int>(json['id']),
      tripId: serializer.fromJson<int>(json['tripId']),
      tsUtcMs: serializer.fromJson<int>(json['tsUtcMs']),
      monoUs: serializer.fromJson<int>(json['monoUs']),
      pid: serializer.fromJson<String>(json['pid']),
      name: serializer.fromJson<String>(json['name']),
      value: serializer.fromJson<double>(json['value']),
      unit: serializer.fromJson<String>(json['unit']),
      quality: serializer.fromJson<String>(json['quality']),
      source: serializer.fromJson<String>(json['source']),
      rawHex: serializer.fromJson<String?>(json['rawHex']),
      demo: serializer.fromJson<bool>(json['demo']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'tripId': serializer.toJson<int>(tripId),
      'tsUtcMs': serializer.toJson<int>(tsUtcMs),
      'monoUs': serializer.toJson<int>(monoUs),
      'pid': serializer.toJson<String>(pid),
      'name': serializer.toJson<String>(name),
      'value': serializer.toJson<double>(value),
      'unit': serializer.toJson<String>(unit),
      'quality': serializer.toJson<String>(quality),
      'source': serializer.toJson<String>(source),
      'rawHex': serializer.toJson<String?>(rawHex),
      'demo': serializer.toJson<bool>(demo),
    };
  }

  ObdSample copyWith({
    int? id,
    int? tripId,
    int? tsUtcMs,
    int? monoUs,
    String? pid,
    String? name,
    double? value,
    String? unit,
    String? quality,
    String? source,
    Value<String?> rawHex = const Value.absent(),
    bool? demo,
  }) => ObdSample(
    id: id ?? this.id,
    tripId: tripId ?? this.tripId,
    tsUtcMs: tsUtcMs ?? this.tsUtcMs,
    monoUs: monoUs ?? this.monoUs,
    pid: pid ?? this.pid,
    name: name ?? this.name,
    value: value ?? this.value,
    unit: unit ?? this.unit,
    quality: quality ?? this.quality,
    source: source ?? this.source,
    rawHex: rawHex.present ? rawHex.value : this.rawHex,
    demo: demo ?? this.demo,
  );
  ObdSample copyWithCompanion(ObdSamplesCompanion data) {
    return ObdSample(
      id: data.id.present ? data.id.value : this.id,
      tripId: data.tripId.present ? data.tripId.value : this.tripId,
      tsUtcMs: data.tsUtcMs.present ? data.tsUtcMs.value : this.tsUtcMs,
      monoUs: data.monoUs.present ? data.monoUs.value : this.monoUs,
      pid: data.pid.present ? data.pid.value : this.pid,
      name: data.name.present ? data.name.value : this.name,
      value: data.value.present ? data.value.value : this.value,
      unit: data.unit.present ? data.unit.value : this.unit,
      quality: data.quality.present ? data.quality.value : this.quality,
      source: data.source.present ? data.source.value : this.source,
      rawHex: data.rawHex.present ? data.rawHex.value : this.rawHex,
      demo: data.demo.present ? data.demo.value : this.demo,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ObdSample(')
          ..write('id: $id, ')
          ..write('tripId: $tripId, ')
          ..write('tsUtcMs: $tsUtcMs, ')
          ..write('monoUs: $monoUs, ')
          ..write('pid: $pid, ')
          ..write('name: $name, ')
          ..write('value: $value, ')
          ..write('unit: $unit, ')
          ..write('quality: $quality, ')
          ..write('source: $source, ')
          ..write('rawHex: $rawHex, ')
          ..write('demo: $demo')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    tripId,
    tsUtcMs,
    monoUs,
    pid,
    name,
    value,
    unit,
    quality,
    source,
    rawHex,
    demo,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ObdSample &&
          other.id == this.id &&
          other.tripId == this.tripId &&
          other.tsUtcMs == this.tsUtcMs &&
          other.monoUs == this.monoUs &&
          other.pid == this.pid &&
          other.name == this.name &&
          other.value == this.value &&
          other.unit == this.unit &&
          other.quality == this.quality &&
          other.source == this.source &&
          other.rawHex == this.rawHex &&
          other.demo == this.demo);
}

class ObdSamplesCompanion extends UpdateCompanion<ObdSample> {
  final Value<int> id;
  final Value<int> tripId;
  final Value<int> tsUtcMs;
  final Value<int> monoUs;
  final Value<String> pid;
  final Value<String> name;
  final Value<double> value;
  final Value<String> unit;
  final Value<String> quality;
  final Value<String> source;
  final Value<String?> rawHex;
  final Value<bool> demo;
  const ObdSamplesCompanion({
    this.id = const Value.absent(),
    this.tripId = const Value.absent(),
    this.tsUtcMs = const Value.absent(),
    this.monoUs = const Value.absent(),
    this.pid = const Value.absent(),
    this.name = const Value.absent(),
    this.value = const Value.absent(),
    this.unit = const Value.absent(),
    this.quality = const Value.absent(),
    this.source = const Value.absent(),
    this.rawHex = const Value.absent(),
    this.demo = const Value.absent(),
  });
  ObdSamplesCompanion.insert({
    this.id = const Value.absent(),
    required int tripId,
    required int tsUtcMs,
    required int monoUs,
    required String pid,
    required String name,
    required double value,
    required String unit,
    required String quality,
    required String source,
    this.rawHex = const Value.absent(),
    this.demo = const Value.absent(),
  }) : tripId = Value(tripId),
       tsUtcMs = Value(tsUtcMs),
       monoUs = Value(monoUs),
       pid = Value(pid),
       name = Value(name),
       value = Value(value),
       unit = Value(unit),
       quality = Value(quality),
       source = Value(source);
  static Insertable<ObdSample> custom({
    Expression<int>? id,
    Expression<int>? tripId,
    Expression<int>? tsUtcMs,
    Expression<int>? monoUs,
    Expression<String>? pid,
    Expression<String>? name,
    Expression<double>? value,
    Expression<String>? unit,
    Expression<String>? quality,
    Expression<String>? source,
    Expression<String>? rawHex,
    Expression<bool>? demo,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (tripId != null) 'trip_id': tripId,
      if (tsUtcMs != null) 'ts_utc_ms': tsUtcMs,
      if (monoUs != null) 'mono_us': monoUs,
      if (pid != null) 'pid': pid,
      if (name != null) 'name': name,
      if (value != null) 'value': value,
      if (unit != null) 'unit': unit,
      if (quality != null) 'quality': quality,
      if (source != null) 'source': source,
      if (rawHex != null) 'raw_hex': rawHex,
      if (demo != null) 'demo': demo,
    });
  }

  ObdSamplesCompanion copyWith({
    Value<int>? id,
    Value<int>? tripId,
    Value<int>? tsUtcMs,
    Value<int>? monoUs,
    Value<String>? pid,
    Value<String>? name,
    Value<double>? value,
    Value<String>? unit,
    Value<String>? quality,
    Value<String>? source,
    Value<String?>? rawHex,
    Value<bool>? demo,
  }) {
    return ObdSamplesCompanion(
      id: id ?? this.id,
      tripId: tripId ?? this.tripId,
      tsUtcMs: tsUtcMs ?? this.tsUtcMs,
      monoUs: monoUs ?? this.monoUs,
      pid: pid ?? this.pid,
      name: name ?? this.name,
      value: value ?? this.value,
      unit: unit ?? this.unit,
      quality: quality ?? this.quality,
      source: source ?? this.source,
      rawHex: rawHex ?? this.rawHex,
      demo: demo ?? this.demo,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (tripId.present) {
      map['trip_id'] = Variable<int>(tripId.value);
    }
    if (tsUtcMs.present) {
      map['ts_utc_ms'] = Variable<int>(tsUtcMs.value);
    }
    if (monoUs.present) {
      map['mono_us'] = Variable<int>(monoUs.value);
    }
    if (pid.present) {
      map['pid'] = Variable<String>(pid.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (value.present) {
      map['value'] = Variable<double>(value.value);
    }
    if (unit.present) {
      map['unit'] = Variable<String>(unit.value);
    }
    if (quality.present) {
      map['quality'] = Variable<String>(quality.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (rawHex.present) {
      map['raw_hex'] = Variable<String>(rawHex.value);
    }
    if (demo.present) {
      map['demo'] = Variable<bool>(demo.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ObdSamplesCompanion(')
          ..write('id: $id, ')
          ..write('tripId: $tripId, ')
          ..write('tsUtcMs: $tsUtcMs, ')
          ..write('monoUs: $monoUs, ')
          ..write('pid: $pid, ')
          ..write('name: $name, ')
          ..write('value: $value, ')
          ..write('unit: $unit, ')
          ..write('quality: $quality, ')
          ..write('source: $source, ')
          ..write('rawHex: $rawHex, ')
          ..write('demo: $demo')
          ..write(')'))
        .toString();
  }
}

class $DiagnosticEventsTable extends DiagnosticEvents
    with TableInfo<$DiagnosticEventsTable, DiagnosticEvent> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DiagnosticEventsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _vehicleIdMeta = const VerificationMeta(
    'vehicleId',
  );
  @override
  late final GeneratedColumn<int> vehicleId = GeneratedColumn<int>(
    'vehicle_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES vehicles (id)',
    ),
  );
  static const VerificationMeta _tripIdMeta = const VerificationMeta('tripId');
  @override
  late final GeneratedColumn<int> tripId = GeneratedColumn<int>(
    'trip_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _severityMeta = const VerificationMeta(
    'severity',
  );
  @override
  late final GeneratedColumn<String> severity = GeneratedColumn<String>(
    'severity',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  @override
  late final GeneratedColumn<String> code = GeneratedColumn<String>(
    'code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _snapshotJsonMeta = const VerificationMeta(
    'snapshotJson',
  );
  @override
  late final GeneratedColumn<String> snapshotJson = GeneratedColumn<String>(
    'snapshot_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _demoMeta = const VerificationMeta('demo');
  @override
  late final GeneratedColumn<bool> demo = GeneratedColumn<bool>(
    'demo',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("demo" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _tsUtcMsMeta = const VerificationMeta(
    'tsUtcMs',
  );
  @override
  late final GeneratedColumn<int> tsUtcMs = GeneratedColumn<int>(
    'ts_utc_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    vehicleId,
    tripId,
    kind,
    title,
    description,
    severity,
    code,
    source,
    snapshotJson,
    demo,
    tsUtcMs,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'diagnostic_events';
  @override
  VerificationContext validateIntegrity(
    Insertable<DiagnosticEvent> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('vehicle_id')) {
      context.handle(
        _vehicleIdMeta,
        vehicleId.isAcceptableOrUnknown(data['vehicle_id']!, _vehicleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_vehicleIdMeta);
    }
    if (data.containsKey('trip_id')) {
      context.handle(
        _tripIdMeta,
        tripId.isAcceptableOrUnknown(data['trip_id']!, _tripIdMeta),
      );
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('severity')) {
      context.handle(
        _severityMeta,
        severity.isAcceptableOrUnknown(data['severity']!, _severityMeta),
      );
    } else if (isInserting) {
      context.missing(_severityMeta);
    }
    if (data.containsKey('code')) {
      context.handle(
        _codeMeta,
        code.isAcceptableOrUnknown(data['code']!, _codeMeta),
      );
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    if (data.containsKey('snapshot_json')) {
      context.handle(
        _snapshotJsonMeta,
        snapshotJson.isAcceptableOrUnknown(
          data['snapshot_json']!,
          _snapshotJsonMeta,
        ),
      );
    }
    if (data.containsKey('demo')) {
      context.handle(
        _demoMeta,
        demo.isAcceptableOrUnknown(data['demo']!, _demoMeta),
      );
    }
    if (data.containsKey('ts_utc_ms')) {
      context.handle(
        _tsUtcMsMeta,
        tsUtcMs.isAcceptableOrUnknown(data['ts_utc_ms']!, _tsUtcMsMeta),
      );
    } else if (isInserting) {
      context.missing(_tsUtcMsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DiagnosticEvent map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DiagnosticEvent(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      vehicleId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}vehicle_id'],
      )!,
      tripId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}trip_id'],
      ),
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      severity: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}severity'],
      )!,
      code: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}code'],
      ),
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      snapshotJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}snapshot_json'],
      ),
      demo: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}demo'],
      )!,
      tsUtcMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ts_utc_ms'],
      )!,
    );
  }

  @override
  $DiagnosticEventsTable createAlias(String alias) {
    return $DiagnosticEventsTable(attachedDatabase, alias);
  }
}

class DiagnosticEvent extends DataClass implements Insertable<DiagnosticEvent> {
  final int id;
  final int vehicleId;
  final int? tripId;
  final String kind;
  final String title;
  final String? description;
  final String severity;
  final String? code;
  final String source;
  final String? snapshotJson;
  final bool demo;
  final int tsUtcMs;
  const DiagnosticEvent({
    required this.id,
    required this.vehicleId,
    this.tripId,
    required this.kind,
    required this.title,
    this.description,
    required this.severity,
    this.code,
    required this.source,
    this.snapshotJson,
    required this.demo,
    required this.tsUtcMs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['vehicle_id'] = Variable<int>(vehicleId);
    if (!nullToAbsent || tripId != null) {
      map['trip_id'] = Variable<int>(tripId);
    }
    map['kind'] = Variable<String>(kind);
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    map['severity'] = Variable<String>(severity);
    if (!nullToAbsent || code != null) {
      map['code'] = Variable<String>(code);
    }
    map['source'] = Variable<String>(source);
    if (!nullToAbsent || snapshotJson != null) {
      map['snapshot_json'] = Variable<String>(snapshotJson);
    }
    map['demo'] = Variable<bool>(demo);
    map['ts_utc_ms'] = Variable<int>(tsUtcMs);
    return map;
  }

  DiagnosticEventsCompanion toCompanion(bool nullToAbsent) {
    return DiagnosticEventsCompanion(
      id: Value(id),
      vehicleId: Value(vehicleId),
      tripId: tripId == null && nullToAbsent
          ? const Value.absent()
          : Value(tripId),
      kind: Value(kind),
      title: Value(title),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      severity: Value(severity),
      code: code == null && nullToAbsent ? const Value.absent() : Value(code),
      source: Value(source),
      snapshotJson: snapshotJson == null && nullToAbsent
          ? const Value.absent()
          : Value(snapshotJson),
      demo: Value(demo),
      tsUtcMs: Value(tsUtcMs),
    );
  }

  factory DiagnosticEvent.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DiagnosticEvent(
      id: serializer.fromJson<int>(json['id']),
      vehicleId: serializer.fromJson<int>(json['vehicleId']),
      tripId: serializer.fromJson<int?>(json['tripId']),
      kind: serializer.fromJson<String>(json['kind']),
      title: serializer.fromJson<String>(json['title']),
      description: serializer.fromJson<String?>(json['description']),
      severity: serializer.fromJson<String>(json['severity']),
      code: serializer.fromJson<String?>(json['code']),
      source: serializer.fromJson<String>(json['source']),
      snapshotJson: serializer.fromJson<String?>(json['snapshotJson']),
      demo: serializer.fromJson<bool>(json['demo']),
      tsUtcMs: serializer.fromJson<int>(json['tsUtcMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'vehicleId': serializer.toJson<int>(vehicleId),
      'tripId': serializer.toJson<int?>(tripId),
      'kind': serializer.toJson<String>(kind),
      'title': serializer.toJson<String>(title),
      'description': serializer.toJson<String?>(description),
      'severity': serializer.toJson<String>(severity),
      'code': serializer.toJson<String?>(code),
      'source': serializer.toJson<String>(source),
      'snapshotJson': serializer.toJson<String?>(snapshotJson),
      'demo': serializer.toJson<bool>(demo),
      'tsUtcMs': serializer.toJson<int>(tsUtcMs),
    };
  }

  DiagnosticEvent copyWith({
    int? id,
    int? vehicleId,
    Value<int?> tripId = const Value.absent(),
    String? kind,
    String? title,
    Value<String?> description = const Value.absent(),
    String? severity,
    Value<String?> code = const Value.absent(),
    String? source,
    Value<String?> snapshotJson = const Value.absent(),
    bool? demo,
    int? tsUtcMs,
  }) => DiagnosticEvent(
    id: id ?? this.id,
    vehicleId: vehicleId ?? this.vehicleId,
    tripId: tripId.present ? tripId.value : this.tripId,
    kind: kind ?? this.kind,
    title: title ?? this.title,
    description: description.present ? description.value : this.description,
    severity: severity ?? this.severity,
    code: code.present ? code.value : this.code,
    source: source ?? this.source,
    snapshotJson: snapshotJson.present ? snapshotJson.value : this.snapshotJson,
    demo: demo ?? this.demo,
    tsUtcMs: tsUtcMs ?? this.tsUtcMs,
  );
  DiagnosticEvent copyWithCompanion(DiagnosticEventsCompanion data) {
    return DiagnosticEvent(
      id: data.id.present ? data.id.value : this.id,
      vehicleId: data.vehicleId.present ? data.vehicleId.value : this.vehicleId,
      tripId: data.tripId.present ? data.tripId.value : this.tripId,
      kind: data.kind.present ? data.kind.value : this.kind,
      title: data.title.present ? data.title.value : this.title,
      description: data.description.present
          ? data.description.value
          : this.description,
      severity: data.severity.present ? data.severity.value : this.severity,
      code: data.code.present ? data.code.value : this.code,
      source: data.source.present ? data.source.value : this.source,
      snapshotJson: data.snapshotJson.present
          ? data.snapshotJson.value
          : this.snapshotJson,
      demo: data.demo.present ? data.demo.value : this.demo,
      tsUtcMs: data.tsUtcMs.present ? data.tsUtcMs.value : this.tsUtcMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DiagnosticEvent(')
          ..write('id: $id, ')
          ..write('vehicleId: $vehicleId, ')
          ..write('tripId: $tripId, ')
          ..write('kind: $kind, ')
          ..write('title: $title, ')
          ..write('description: $description, ')
          ..write('severity: $severity, ')
          ..write('code: $code, ')
          ..write('source: $source, ')
          ..write('snapshotJson: $snapshotJson, ')
          ..write('demo: $demo, ')
          ..write('tsUtcMs: $tsUtcMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    vehicleId,
    tripId,
    kind,
    title,
    description,
    severity,
    code,
    source,
    snapshotJson,
    demo,
    tsUtcMs,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DiagnosticEvent &&
          other.id == this.id &&
          other.vehicleId == this.vehicleId &&
          other.tripId == this.tripId &&
          other.kind == this.kind &&
          other.title == this.title &&
          other.description == this.description &&
          other.severity == this.severity &&
          other.code == this.code &&
          other.source == this.source &&
          other.snapshotJson == this.snapshotJson &&
          other.demo == this.demo &&
          other.tsUtcMs == this.tsUtcMs);
}

class DiagnosticEventsCompanion extends UpdateCompanion<DiagnosticEvent> {
  final Value<int> id;
  final Value<int> vehicleId;
  final Value<int?> tripId;
  final Value<String> kind;
  final Value<String> title;
  final Value<String?> description;
  final Value<String> severity;
  final Value<String?> code;
  final Value<String> source;
  final Value<String?> snapshotJson;
  final Value<bool> demo;
  final Value<int> tsUtcMs;
  const DiagnosticEventsCompanion({
    this.id = const Value.absent(),
    this.vehicleId = const Value.absent(),
    this.tripId = const Value.absent(),
    this.kind = const Value.absent(),
    this.title = const Value.absent(),
    this.description = const Value.absent(),
    this.severity = const Value.absent(),
    this.code = const Value.absent(),
    this.source = const Value.absent(),
    this.snapshotJson = const Value.absent(),
    this.demo = const Value.absent(),
    this.tsUtcMs = const Value.absent(),
  });
  DiagnosticEventsCompanion.insert({
    this.id = const Value.absent(),
    required int vehicleId,
    this.tripId = const Value.absent(),
    required String kind,
    required String title,
    this.description = const Value.absent(),
    required String severity,
    this.code = const Value.absent(),
    required String source,
    this.snapshotJson = const Value.absent(),
    this.demo = const Value.absent(),
    required int tsUtcMs,
  }) : vehicleId = Value(vehicleId),
       kind = Value(kind),
       title = Value(title),
       severity = Value(severity),
       source = Value(source),
       tsUtcMs = Value(tsUtcMs);
  static Insertable<DiagnosticEvent> custom({
    Expression<int>? id,
    Expression<int>? vehicleId,
    Expression<int>? tripId,
    Expression<String>? kind,
    Expression<String>? title,
    Expression<String>? description,
    Expression<String>? severity,
    Expression<String>? code,
    Expression<String>? source,
    Expression<String>? snapshotJson,
    Expression<bool>? demo,
    Expression<int>? tsUtcMs,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (vehicleId != null) 'vehicle_id': vehicleId,
      if (tripId != null) 'trip_id': tripId,
      if (kind != null) 'kind': kind,
      if (title != null) 'title': title,
      if (description != null) 'description': description,
      if (severity != null) 'severity': severity,
      if (code != null) 'code': code,
      if (source != null) 'source': source,
      if (snapshotJson != null) 'snapshot_json': snapshotJson,
      if (demo != null) 'demo': demo,
      if (tsUtcMs != null) 'ts_utc_ms': tsUtcMs,
    });
  }

  DiagnosticEventsCompanion copyWith({
    Value<int>? id,
    Value<int>? vehicleId,
    Value<int?>? tripId,
    Value<String>? kind,
    Value<String>? title,
    Value<String?>? description,
    Value<String>? severity,
    Value<String?>? code,
    Value<String>? source,
    Value<String?>? snapshotJson,
    Value<bool>? demo,
    Value<int>? tsUtcMs,
  }) {
    return DiagnosticEventsCompanion(
      id: id ?? this.id,
      vehicleId: vehicleId ?? this.vehicleId,
      tripId: tripId ?? this.tripId,
      kind: kind ?? this.kind,
      title: title ?? this.title,
      description: description ?? this.description,
      severity: severity ?? this.severity,
      code: code ?? this.code,
      source: source ?? this.source,
      snapshotJson: snapshotJson ?? this.snapshotJson,
      demo: demo ?? this.demo,
      tsUtcMs: tsUtcMs ?? this.tsUtcMs,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (vehicleId.present) {
      map['vehicle_id'] = Variable<int>(vehicleId.value);
    }
    if (tripId.present) {
      map['trip_id'] = Variable<int>(tripId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (severity.present) {
      map['severity'] = Variable<String>(severity.value);
    }
    if (code.present) {
      map['code'] = Variable<String>(code.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (snapshotJson.present) {
      map['snapshot_json'] = Variable<String>(snapshotJson.value);
    }
    if (demo.present) {
      map['demo'] = Variable<bool>(demo.value);
    }
    if (tsUtcMs.present) {
      map['ts_utc_ms'] = Variable<int>(tsUtcMs.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DiagnosticEventsCompanion(')
          ..write('id: $id, ')
          ..write('vehicleId: $vehicleId, ')
          ..write('tripId: $tripId, ')
          ..write('kind: $kind, ')
          ..write('title: $title, ')
          ..write('description: $description, ')
          ..write('severity: $severity, ')
          ..write('code: $code, ')
          ..write('source: $source, ')
          ..write('snapshotJson: $snapshotJson, ')
          ..write('demo: $demo, ')
          ..write('tsUtcMs: $tsUtcMs')
          ..write(')'))
        .toString();
  }
}

class $ParkingLocationsTable extends ParkingLocations
    with TableInfo<$ParkingLocationsTable, ParkingLocation> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ParkingLocationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _vehicleIdMeta = const VerificationMeta(
    'vehicleId',
  );
  @override
  late final GeneratedColumn<int> vehicleId = GeneratedColumn<int>(
    'vehicle_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES vehicles (id)',
    ),
  );
  static const VerificationMeta _latMeta = const VerificationMeta('lat');
  @override
  late final GeneratedColumn<double> lat = GeneratedColumn<double>(
    'lat',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lonMeta = const VerificationMeta('lon');
  @override
  late final GeneratedColumn<double> lon = GeneratedColumn<double>(
    'lon',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _accuracyMMeta = const VerificationMeta(
    'accuracyM',
  );
  @override
  late final GeneratedColumn<double> accuracyM = GeneratedColumn<double>(
    'accuracy_m',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _capturedAtUtcMsMeta = const VerificationMeta(
    'capturedAtUtcMs',
  );
  @override
  late final GeneratedColumn<int> capturedAtUtcMs = GeneratedColumn<int>(
    'captured_at_utc_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _demoMeta = const VerificationMeta('demo');
  @override
  late final GeneratedColumn<bool> demo = GeneratedColumn<bool>(
    'demo',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("demo" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdAtUtcMsMeta = const VerificationMeta(
    'createdAtUtcMs',
  );
  @override
  late final GeneratedColumn<int> createdAtUtcMs = GeneratedColumn<int>(
    'created_at_utc_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    vehicleId,
    lat,
    lon,
    accuracyM,
    capturedAtUtcMs,
    source,
    note,
    demo,
    createdAtUtcMs,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'parking_locations';
  @override
  VerificationContext validateIntegrity(
    Insertable<ParkingLocation> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('vehicle_id')) {
      context.handle(
        _vehicleIdMeta,
        vehicleId.isAcceptableOrUnknown(data['vehicle_id']!, _vehicleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_vehicleIdMeta);
    }
    if (data.containsKey('lat')) {
      context.handle(
        _latMeta,
        lat.isAcceptableOrUnknown(data['lat']!, _latMeta),
      );
    } else if (isInserting) {
      context.missing(_latMeta);
    }
    if (data.containsKey('lon')) {
      context.handle(
        _lonMeta,
        lon.isAcceptableOrUnknown(data['lon']!, _lonMeta),
      );
    } else if (isInserting) {
      context.missing(_lonMeta);
    }
    if (data.containsKey('accuracy_m')) {
      context.handle(
        _accuracyMMeta,
        accuracyM.isAcceptableOrUnknown(data['accuracy_m']!, _accuracyMMeta),
      );
    } else if (isInserting) {
      context.missing(_accuracyMMeta);
    }
    if (data.containsKey('captured_at_utc_ms')) {
      context.handle(
        _capturedAtUtcMsMeta,
        capturedAtUtcMs.isAcceptableOrUnknown(
          data['captured_at_utc_ms']!,
          _capturedAtUtcMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_capturedAtUtcMsMeta);
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('demo')) {
      context.handle(
        _demoMeta,
        demo.isAcceptableOrUnknown(data['demo']!, _demoMeta),
      );
    }
    if (data.containsKey('created_at_utc_ms')) {
      context.handle(
        _createdAtUtcMsMeta,
        createdAtUtcMs.isAcceptableOrUnknown(
          data['created_at_utc_ms']!,
          _createdAtUtcMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtUtcMsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ParkingLocation map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ParkingLocation(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      vehicleId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}vehicle_id'],
      )!,
      lat: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}lat'],
      )!,
      lon: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}lon'],
      )!,
      accuracyM: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}accuracy_m'],
      )!,
      capturedAtUtcMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}captured_at_utc_ms'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      demo: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}demo'],
      )!,
      createdAtUtcMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_utc_ms'],
      )!,
    );
  }

  @override
  $ParkingLocationsTable createAlias(String alias) {
    return $ParkingLocationsTable(attachedDatabase, alias);
  }
}

class ParkingLocation extends DataClass implements Insertable<ParkingLocation> {
  final int id;
  final int vehicleId;
  final double lat;
  final double lon;
  final double accuracyM;
  final int capturedAtUtcMs;
  final String source;
  final String? note;
  final bool demo;
  final int createdAtUtcMs;
  const ParkingLocation({
    required this.id,
    required this.vehicleId,
    required this.lat,
    required this.lon,
    required this.accuracyM,
    required this.capturedAtUtcMs,
    required this.source,
    this.note,
    required this.demo,
    required this.createdAtUtcMs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['vehicle_id'] = Variable<int>(vehicleId);
    map['lat'] = Variable<double>(lat);
    map['lon'] = Variable<double>(lon);
    map['accuracy_m'] = Variable<double>(accuracyM);
    map['captured_at_utc_ms'] = Variable<int>(capturedAtUtcMs);
    map['source'] = Variable<String>(source);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['demo'] = Variable<bool>(demo);
    map['created_at_utc_ms'] = Variable<int>(createdAtUtcMs);
    return map;
  }

  ParkingLocationsCompanion toCompanion(bool nullToAbsent) {
    return ParkingLocationsCompanion(
      id: Value(id),
      vehicleId: Value(vehicleId),
      lat: Value(lat),
      lon: Value(lon),
      accuracyM: Value(accuracyM),
      capturedAtUtcMs: Value(capturedAtUtcMs),
      source: Value(source),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      demo: Value(demo),
      createdAtUtcMs: Value(createdAtUtcMs),
    );
  }

  factory ParkingLocation.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ParkingLocation(
      id: serializer.fromJson<int>(json['id']),
      vehicleId: serializer.fromJson<int>(json['vehicleId']),
      lat: serializer.fromJson<double>(json['lat']),
      lon: serializer.fromJson<double>(json['lon']),
      accuracyM: serializer.fromJson<double>(json['accuracyM']),
      capturedAtUtcMs: serializer.fromJson<int>(json['capturedAtUtcMs']),
      source: serializer.fromJson<String>(json['source']),
      note: serializer.fromJson<String?>(json['note']),
      demo: serializer.fromJson<bool>(json['demo']),
      createdAtUtcMs: serializer.fromJson<int>(json['createdAtUtcMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'vehicleId': serializer.toJson<int>(vehicleId),
      'lat': serializer.toJson<double>(lat),
      'lon': serializer.toJson<double>(lon),
      'accuracyM': serializer.toJson<double>(accuracyM),
      'capturedAtUtcMs': serializer.toJson<int>(capturedAtUtcMs),
      'source': serializer.toJson<String>(source),
      'note': serializer.toJson<String?>(note),
      'demo': serializer.toJson<bool>(demo),
      'createdAtUtcMs': serializer.toJson<int>(createdAtUtcMs),
    };
  }

  ParkingLocation copyWith({
    int? id,
    int? vehicleId,
    double? lat,
    double? lon,
    double? accuracyM,
    int? capturedAtUtcMs,
    String? source,
    Value<String?> note = const Value.absent(),
    bool? demo,
    int? createdAtUtcMs,
  }) => ParkingLocation(
    id: id ?? this.id,
    vehicleId: vehicleId ?? this.vehicleId,
    lat: lat ?? this.lat,
    lon: lon ?? this.lon,
    accuracyM: accuracyM ?? this.accuracyM,
    capturedAtUtcMs: capturedAtUtcMs ?? this.capturedAtUtcMs,
    source: source ?? this.source,
    note: note.present ? note.value : this.note,
    demo: demo ?? this.demo,
    createdAtUtcMs: createdAtUtcMs ?? this.createdAtUtcMs,
  );
  ParkingLocation copyWithCompanion(ParkingLocationsCompanion data) {
    return ParkingLocation(
      id: data.id.present ? data.id.value : this.id,
      vehicleId: data.vehicleId.present ? data.vehicleId.value : this.vehicleId,
      lat: data.lat.present ? data.lat.value : this.lat,
      lon: data.lon.present ? data.lon.value : this.lon,
      accuracyM: data.accuracyM.present ? data.accuracyM.value : this.accuracyM,
      capturedAtUtcMs: data.capturedAtUtcMs.present
          ? data.capturedAtUtcMs.value
          : this.capturedAtUtcMs,
      source: data.source.present ? data.source.value : this.source,
      note: data.note.present ? data.note.value : this.note,
      demo: data.demo.present ? data.demo.value : this.demo,
      createdAtUtcMs: data.createdAtUtcMs.present
          ? data.createdAtUtcMs.value
          : this.createdAtUtcMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ParkingLocation(')
          ..write('id: $id, ')
          ..write('vehicleId: $vehicleId, ')
          ..write('lat: $lat, ')
          ..write('lon: $lon, ')
          ..write('accuracyM: $accuracyM, ')
          ..write('capturedAtUtcMs: $capturedAtUtcMs, ')
          ..write('source: $source, ')
          ..write('note: $note, ')
          ..write('demo: $demo, ')
          ..write('createdAtUtcMs: $createdAtUtcMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    vehicleId,
    lat,
    lon,
    accuracyM,
    capturedAtUtcMs,
    source,
    note,
    demo,
    createdAtUtcMs,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ParkingLocation &&
          other.id == this.id &&
          other.vehicleId == this.vehicleId &&
          other.lat == this.lat &&
          other.lon == this.lon &&
          other.accuracyM == this.accuracyM &&
          other.capturedAtUtcMs == this.capturedAtUtcMs &&
          other.source == this.source &&
          other.note == this.note &&
          other.demo == this.demo &&
          other.createdAtUtcMs == this.createdAtUtcMs);
}

class ParkingLocationsCompanion extends UpdateCompanion<ParkingLocation> {
  final Value<int> id;
  final Value<int> vehicleId;
  final Value<double> lat;
  final Value<double> lon;
  final Value<double> accuracyM;
  final Value<int> capturedAtUtcMs;
  final Value<String> source;
  final Value<String?> note;
  final Value<bool> demo;
  final Value<int> createdAtUtcMs;
  const ParkingLocationsCompanion({
    this.id = const Value.absent(),
    this.vehicleId = const Value.absent(),
    this.lat = const Value.absent(),
    this.lon = const Value.absent(),
    this.accuracyM = const Value.absent(),
    this.capturedAtUtcMs = const Value.absent(),
    this.source = const Value.absent(),
    this.note = const Value.absent(),
    this.demo = const Value.absent(),
    this.createdAtUtcMs = const Value.absent(),
  });
  ParkingLocationsCompanion.insert({
    this.id = const Value.absent(),
    required int vehicleId,
    required double lat,
    required double lon,
    required double accuracyM,
    required int capturedAtUtcMs,
    required String source,
    this.note = const Value.absent(),
    this.demo = const Value.absent(),
    required int createdAtUtcMs,
  }) : vehicleId = Value(vehicleId),
       lat = Value(lat),
       lon = Value(lon),
       accuracyM = Value(accuracyM),
       capturedAtUtcMs = Value(capturedAtUtcMs),
       source = Value(source),
       createdAtUtcMs = Value(createdAtUtcMs);
  static Insertable<ParkingLocation> custom({
    Expression<int>? id,
    Expression<int>? vehicleId,
    Expression<double>? lat,
    Expression<double>? lon,
    Expression<double>? accuracyM,
    Expression<int>? capturedAtUtcMs,
    Expression<String>? source,
    Expression<String>? note,
    Expression<bool>? demo,
    Expression<int>? createdAtUtcMs,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (vehicleId != null) 'vehicle_id': vehicleId,
      if (lat != null) 'lat': lat,
      if (lon != null) 'lon': lon,
      if (accuracyM != null) 'accuracy_m': accuracyM,
      if (capturedAtUtcMs != null) 'captured_at_utc_ms': capturedAtUtcMs,
      if (source != null) 'source': source,
      if (note != null) 'note': note,
      if (demo != null) 'demo': demo,
      if (createdAtUtcMs != null) 'created_at_utc_ms': createdAtUtcMs,
    });
  }

  ParkingLocationsCompanion copyWith({
    Value<int>? id,
    Value<int>? vehicleId,
    Value<double>? lat,
    Value<double>? lon,
    Value<double>? accuracyM,
    Value<int>? capturedAtUtcMs,
    Value<String>? source,
    Value<String?>? note,
    Value<bool>? demo,
    Value<int>? createdAtUtcMs,
  }) {
    return ParkingLocationsCompanion(
      id: id ?? this.id,
      vehicleId: vehicleId ?? this.vehicleId,
      lat: lat ?? this.lat,
      lon: lon ?? this.lon,
      accuracyM: accuracyM ?? this.accuracyM,
      capturedAtUtcMs: capturedAtUtcMs ?? this.capturedAtUtcMs,
      source: source ?? this.source,
      note: note ?? this.note,
      demo: demo ?? this.demo,
      createdAtUtcMs: createdAtUtcMs ?? this.createdAtUtcMs,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (vehicleId.present) {
      map['vehicle_id'] = Variable<int>(vehicleId.value);
    }
    if (lat.present) {
      map['lat'] = Variable<double>(lat.value);
    }
    if (lon.present) {
      map['lon'] = Variable<double>(lon.value);
    }
    if (accuracyM.present) {
      map['accuracy_m'] = Variable<double>(accuracyM.value);
    }
    if (capturedAtUtcMs.present) {
      map['captured_at_utc_ms'] = Variable<int>(capturedAtUtcMs.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (demo.present) {
      map['demo'] = Variable<bool>(demo.value);
    }
    if (createdAtUtcMs.present) {
      map['created_at_utc_ms'] = Variable<int>(createdAtUtcMs.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ParkingLocationsCompanion(')
          ..write('id: $id, ')
          ..write('vehicleId: $vehicleId, ')
          ..write('lat: $lat, ')
          ..write('lon: $lon, ')
          ..write('accuracyM: $accuracyM, ')
          ..write('capturedAtUtcMs: $capturedAtUtcMs, ')
          ..write('source: $source, ')
          ..write('note: $note, ')
          ..write('demo: $demo, ')
          ..write('createdAtUtcMs: $createdAtUtcMs')
          ..write(')'))
        .toString();
  }
}

class $AttachmentsTable extends Attachments
    with TableInfo<$AttachmentsTable, Attachment> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AttachmentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _ownerTypeMeta = const VerificationMeta(
    'ownerType',
  );
  @override
  late final GeneratedColumn<String> ownerType = GeneratedColumn<String>(
    'owner_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ownerIdMeta = const VerificationMeta(
    'ownerId',
  );
  @override
  late final GeneratedColumn<int> ownerId = GeneratedColumn<int>(
    'owner_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _filePathMeta = const VerificationMeta(
    'filePath',
  );
  @override
  late final GeneratedColumn<String> filePath = GeneratedColumn<String>(
    'file_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mimeTypeMeta = const VerificationMeta(
    'mimeType',
  );
  @override
  late final GeneratedColumn<String> mimeType = GeneratedColumn<String>(
    'mime_type',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtUtcMsMeta = const VerificationMeta(
    'createdAtUtcMs',
  );
  @override
  late final GeneratedColumn<int> createdAtUtcMs = GeneratedColumn<int>(
    'created_at_utc_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    ownerType,
    ownerId,
    kind,
    filePath,
    mimeType,
    createdAtUtcMs,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'attachments';
  @override
  VerificationContext validateIntegrity(
    Insertable<Attachment> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('owner_type')) {
      context.handle(
        _ownerTypeMeta,
        ownerType.isAcceptableOrUnknown(data['owner_type']!, _ownerTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_ownerTypeMeta);
    }
    if (data.containsKey('owner_id')) {
      context.handle(
        _ownerIdMeta,
        ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_ownerIdMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('file_path')) {
      context.handle(
        _filePathMeta,
        filePath.isAcceptableOrUnknown(data['file_path']!, _filePathMeta),
      );
    } else if (isInserting) {
      context.missing(_filePathMeta);
    }
    if (data.containsKey('mime_type')) {
      context.handle(
        _mimeTypeMeta,
        mimeType.isAcceptableOrUnknown(data['mime_type']!, _mimeTypeMeta),
      );
    }
    if (data.containsKey('created_at_utc_ms')) {
      context.handle(
        _createdAtUtcMsMeta,
        createdAtUtcMs.isAcceptableOrUnknown(
          data['created_at_utc_ms']!,
          _createdAtUtcMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtUtcMsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Attachment map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Attachment(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      ownerType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_type'],
      )!,
      ownerId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}owner_id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      filePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_path'],
      )!,
      mimeType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mime_type'],
      ),
      createdAtUtcMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_utc_ms'],
      )!,
    );
  }

  @override
  $AttachmentsTable createAlias(String alias) {
    return $AttachmentsTable(attachedDatabase, alias);
  }
}

class Attachment extends DataClass implements Insertable<Attachment> {
  final int id;
  final String ownerType;
  final int ownerId;
  final String kind;
  final String filePath;
  final String? mimeType;
  final int createdAtUtcMs;
  const Attachment({
    required this.id,
    required this.ownerType,
    required this.ownerId,
    required this.kind,
    required this.filePath,
    this.mimeType,
    required this.createdAtUtcMs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['owner_type'] = Variable<String>(ownerType);
    map['owner_id'] = Variable<int>(ownerId);
    map['kind'] = Variable<String>(kind);
    map['file_path'] = Variable<String>(filePath);
    if (!nullToAbsent || mimeType != null) {
      map['mime_type'] = Variable<String>(mimeType);
    }
    map['created_at_utc_ms'] = Variable<int>(createdAtUtcMs);
    return map;
  }

  AttachmentsCompanion toCompanion(bool nullToAbsent) {
    return AttachmentsCompanion(
      id: Value(id),
      ownerType: Value(ownerType),
      ownerId: Value(ownerId),
      kind: Value(kind),
      filePath: Value(filePath),
      mimeType: mimeType == null && nullToAbsent
          ? const Value.absent()
          : Value(mimeType),
      createdAtUtcMs: Value(createdAtUtcMs),
    );
  }

  factory Attachment.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Attachment(
      id: serializer.fromJson<int>(json['id']),
      ownerType: serializer.fromJson<String>(json['ownerType']),
      ownerId: serializer.fromJson<int>(json['ownerId']),
      kind: serializer.fromJson<String>(json['kind']),
      filePath: serializer.fromJson<String>(json['filePath']),
      mimeType: serializer.fromJson<String?>(json['mimeType']),
      createdAtUtcMs: serializer.fromJson<int>(json['createdAtUtcMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'ownerType': serializer.toJson<String>(ownerType),
      'ownerId': serializer.toJson<int>(ownerId),
      'kind': serializer.toJson<String>(kind),
      'filePath': serializer.toJson<String>(filePath),
      'mimeType': serializer.toJson<String?>(mimeType),
      'createdAtUtcMs': serializer.toJson<int>(createdAtUtcMs),
    };
  }

  Attachment copyWith({
    int? id,
    String? ownerType,
    int? ownerId,
    String? kind,
    String? filePath,
    Value<String?> mimeType = const Value.absent(),
    int? createdAtUtcMs,
  }) => Attachment(
    id: id ?? this.id,
    ownerType: ownerType ?? this.ownerType,
    ownerId: ownerId ?? this.ownerId,
    kind: kind ?? this.kind,
    filePath: filePath ?? this.filePath,
    mimeType: mimeType.present ? mimeType.value : this.mimeType,
    createdAtUtcMs: createdAtUtcMs ?? this.createdAtUtcMs,
  );
  Attachment copyWithCompanion(AttachmentsCompanion data) {
    return Attachment(
      id: data.id.present ? data.id.value : this.id,
      ownerType: data.ownerType.present ? data.ownerType.value : this.ownerType,
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      kind: data.kind.present ? data.kind.value : this.kind,
      filePath: data.filePath.present ? data.filePath.value : this.filePath,
      mimeType: data.mimeType.present ? data.mimeType.value : this.mimeType,
      createdAtUtcMs: data.createdAtUtcMs.present
          ? data.createdAtUtcMs.value
          : this.createdAtUtcMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Attachment(')
          ..write('id: $id, ')
          ..write('ownerType: $ownerType, ')
          ..write('ownerId: $ownerId, ')
          ..write('kind: $kind, ')
          ..write('filePath: $filePath, ')
          ..write('mimeType: $mimeType, ')
          ..write('createdAtUtcMs: $createdAtUtcMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    ownerType,
    ownerId,
    kind,
    filePath,
    mimeType,
    createdAtUtcMs,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Attachment &&
          other.id == this.id &&
          other.ownerType == this.ownerType &&
          other.ownerId == this.ownerId &&
          other.kind == this.kind &&
          other.filePath == this.filePath &&
          other.mimeType == this.mimeType &&
          other.createdAtUtcMs == this.createdAtUtcMs);
}

class AttachmentsCompanion extends UpdateCompanion<Attachment> {
  final Value<int> id;
  final Value<String> ownerType;
  final Value<int> ownerId;
  final Value<String> kind;
  final Value<String> filePath;
  final Value<String?> mimeType;
  final Value<int> createdAtUtcMs;
  const AttachmentsCompanion({
    this.id = const Value.absent(),
    this.ownerType = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.kind = const Value.absent(),
    this.filePath = const Value.absent(),
    this.mimeType = const Value.absent(),
    this.createdAtUtcMs = const Value.absent(),
  });
  AttachmentsCompanion.insert({
    this.id = const Value.absent(),
    required String ownerType,
    required int ownerId,
    required String kind,
    required String filePath,
    this.mimeType = const Value.absent(),
    required int createdAtUtcMs,
  }) : ownerType = Value(ownerType),
       ownerId = Value(ownerId),
       kind = Value(kind),
       filePath = Value(filePath),
       createdAtUtcMs = Value(createdAtUtcMs);
  static Insertable<Attachment> custom({
    Expression<int>? id,
    Expression<String>? ownerType,
    Expression<int>? ownerId,
    Expression<String>? kind,
    Expression<String>? filePath,
    Expression<String>? mimeType,
    Expression<int>? createdAtUtcMs,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (ownerType != null) 'owner_type': ownerType,
      if (ownerId != null) 'owner_id': ownerId,
      if (kind != null) 'kind': kind,
      if (filePath != null) 'file_path': filePath,
      if (mimeType != null) 'mime_type': mimeType,
      if (createdAtUtcMs != null) 'created_at_utc_ms': createdAtUtcMs,
    });
  }

  AttachmentsCompanion copyWith({
    Value<int>? id,
    Value<String>? ownerType,
    Value<int>? ownerId,
    Value<String>? kind,
    Value<String>? filePath,
    Value<String?>? mimeType,
    Value<int>? createdAtUtcMs,
  }) {
    return AttachmentsCompanion(
      id: id ?? this.id,
      ownerType: ownerType ?? this.ownerType,
      ownerId: ownerId ?? this.ownerId,
      kind: kind ?? this.kind,
      filePath: filePath ?? this.filePath,
      mimeType: mimeType ?? this.mimeType,
      createdAtUtcMs: createdAtUtcMs ?? this.createdAtUtcMs,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (ownerType.present) {
      map['owner_type'] = Variable<String>(ownerType.value);
    }
    if (ownerId.present) {
      map['owner_id'] = Variable<int>(ownerId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (filePath.present) {
      map['file_path'] = Variable<String>(filePath.value);
    }
    if (mimeType.present) {
      map['mime_type'] = Variable<String>(mimeType.value);
    }
    if (createdAtUtcMs.present) {
      map['created_at_utc_ms'] = Variable<int>(createdAtUtcMs.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AttachmentsCompanion(')
          ..write('id: $id, ')
          ..write('ownerType: $ownerType, ')
          ..write('ownerId: $ownerId, ')
          ..write('kind: $kind, ')
          ..write('filePath: $filePath, ')
          ..write('mimeType: $mimeType, ')
          ..write('createdAtUtcMs: $createdAtUtcMs')
          ..write(')'))
        .toString();
  }
}

class $AppSettingsTable extends AppSettings
    with TableInfo<$AppSettingsTable, AppSetting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppSettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppSetting> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  AppSetting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppSetting(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $AppSettingsTable createAlias(String alias) {
    return $AppSettingsTable(attachedDatabase, alias);
  }
}

class AppSetting extends DataClass implements Insertable<AppSetting> {
  final String key;
  final String value;
  const AppSetting({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  AppSettingsCompanion toCompanion(bool nullToAbsent) {
    return AppSettingsCompanion(key: Value(key), value: Value(value));
  }

  factory AppSetting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppSetting(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  AppSetting copyWith({String? key, String? value}) =>
      AppSetting(key: key ?? this.key, value: value ?? this.value);
  AppSetting copyWithCompanion(AppSettingsCompanion data) {
    return AppSetting(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppSetting(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppSetting &&
          other.key == this.key &&
          other.value == this.value);
}

class AppSettingsCompanion extends UpdateCompanion<AppSetting> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const AppSettingsCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AppSettingsCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<AppSetting> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AppSettingsCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return AppSettingsCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $VehiclesTable vehicles = $VehiclesTable(this);
  late final $VehicleComponentsTable vehicleComponents =
      $VehicleComponentsTable(this);
  late final $OdometerRecordsTable odometerRecords = $OdometerRecordsTable(
    this,
  );
  late final $AdapterProfilesTable adapterProfiles = $AdapterProfilesTable(
    this,
  );
  late final $ConnectionSessionsTable connectionSessions =
      $ConnectionSessionsTable(this);
  late final $TripsTable trips = $TripsTable(this);
  late final $LocationSamplesTable locationSamples = $LocationSamplesTable(
    this,
  );
  late final $MotionBatchesTable motionBatches = $MotionBatchesTable(this);
  late final $ObdSamplesTable obdSamples = $ObdSamplesTable(this);
  late final $DiagnosticEventsTable diagnosticEvents = $DiagnosticEventsTable(
    this,
  );
  late final $ParkingLocationsTable parkingLocations = $ParkingLocationsTable(
    this,
  );
  late final $AttachmentsTable attachments = $AttachmentsTable(this);
  late final $AppSettingsTable appSettings = $AppSettingsTable(this);
  late final Index idxTripsVehicle = Index(
    'idx_trips_vehicle',
    'CREATE INDEX idx_trips_vehicle ON vehicles ()',
  );
  late final Index idxTripStarted = Index(
    'idx_trip_started',
    'CREATE INDEX idx_trip_started ON trips (vehicle_id, started_at_utc_ms)',
  );
  late final Index idxLocationTripTs = Index(
    'idx_location_trip_ts',
    'CREATE INDEX idx_location_trip_ts ON location_samples (trip_id, ts_utc_ms)',
  );
  late final Index idxMotionTripTs = Index(
    'idx_motion_trip_ts',
    'CREATE INDEX idx_motion_trip_ts ON motion_batches (trip_id, start_utc_ms)',
  );
  late final Index idxObdTripTs = Index(
    'idx_obd_trip_ts',
    'CREATE INDEX idx_obd_trip_ts ON obd_samples (trip_id, ts_utc_ms)',
  );
  late final Index idxDiagnosticVehicleTs = Index(
    'idx_diagnostic_vehicle_ts',
    'CREATE INDEX idx_diagnostic_vehicle_ts ON diagnostic_events (vehicle_id, ts_utc_ms)',
  );
  late final Index idxParkingVehicleTs = Index(
    'idx_parking_vehicle_ts',
    'CREATE INDEX idx_parking_vehicle_ts ON parking_locations (vehicle_id, captured_at_utc_ms)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    vehicles,
    vehicleComponents,
    odometerRecords,
    adapterProfiles,
    connectionSessions,
    trips,
    locationSamples,
    motionBatches,
    obdSamples,
    diagnosticEvents,
    parkingLocations,
    attachments,
    appSettings,
    idxTripsVehicle,
    idxTripStarted,
    idxLocationTripTs,
    idxMotionTripTs,
    idxObdTripTs,
    idxDiagnosticVehicleTs,
    idxParkingVehicleTs,
  ];
}

typedef $$VehiclesTableCreateCompanionBuilder = VehiclesCompanion Function({
  Value<int> id,
  required String name,
  required String make,
  required String model,
  required int year,
  Value<String?> vin,
  required String engine,
  required String transmission,
  required String drivetrain,
  Value<String?> notes,
  required int createdAtUtcMs,
});
typedef $$VehiclesTableUpdateCompanionBuilder = VehiclesCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<String> make,
  Value<String> model,
  Value<int> year,
  Value<String?> vin,
  Value<String> engine,
  Value<String> transmission,
  Value<String> drivetrain,
  Value<String?> notes,
  Value<int> createdAtUtcMs,
});

final class $$VehiclesTableReferences
    extends BaseReferences<_$AppDatabase, $VehiclesTable, Vehicle> {
  $$VehiclesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$VehicleComponentsTable, List<VehicleComponent>>
  _vehicleComponentsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.vehicleComponents,
        aliasName: 'vehicles__id__vehicle_components__vehicle_id',
      );

  $$VehicleComponentsTableProcessedTableManager get vehicleComponentsRefs {
    final manager = $$VehicleComponentsTableTableManager(
      $_db,
      $_db.vehicleComponents,
    ).filter((f) => f.vehicleId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _vehicleComponentsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$OdometerRecordsTable, List<OdometerRecord>>
  _odometerRecordsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.odometerRecords,
    aliasName: 'vehicles__id__odometer_records__vehicle_id',
  );

  $$OdometerRecordsTableProcessedTableManager get odometerRecordsRefs {
    final manager = $$OdometerRecordsTableTableManager(
      $_db,
      $_db.odometerRecords,
    ).filter((f) => f.vehicleId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _odometerRecordsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$AdapterProfilesTable, List<AdapterProfile>>
  _adapterProfilesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.adapterProfiles,
    aliasName: 'vehicles__id__adapter_profiles__vehicle_id',
  );

  $$AdapterProfilesTableProcessedTableManager get adapterProfilesRefs {
    final manager = $$AdapterProfilesTableTableManager(
      $_db,
      $_db.adapterProfiles,
    ).filter((f) => f.vehicleId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _adapterProfilesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ConnectionSessionsTable, List<ConnectionSession>>
  _connectionSessionsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.connectionSessions,
        aliasName: 'vehicles__id__connection_sessions__vehicle_id',
      );

  $$ConnectionSessionsTableProcessedTableManager get connectionSessionsRefs {
    final manager = $$ConnectionSessionsTableTableManager(
      $_db,
      $_db.connectionSessions,
    ).filter((f) => f.vehicleId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _connectionSessionsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$TripsTable, List<Trip>> _tripsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.trips,
    aliasName: 'vehicles__id__trips__vehicle_id',
  );

  $$TripsTableProcessedTableManager get tripsRefs {
    final manager = $$TripsTableTableManager(
      $_db,
      $_db.trips,
    ).filter((f) => f.vehicleId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_tripsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$DiagnosticEventsTable, List<DiagnosticEvent>>
  _diagnosticEventsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.diagnosticEvents,
    aliasName: 'vehicles__id__diagnostic_events__vehicle_id',
  );

  $$DiagnosticEventsTableProcessedTableManager get diagnosticEventsRefs {
    final manager = $$DiagnosticEventsTableTableManager(
      $_db,
      $_db.diagnosticEvents,
    ).filter((f) => f.vehicleId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _diagnosticEventsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ParkingLocationsTable, List<ParkingLocation>>
  _parkingLocationsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.parkingLocations,
    aliasName: 'vehicles__id__parking_locations__vehicle_id',
  );

  $$ParkingLocationsTableProcessedTableManager get parkingLocationsRefs {
    final manager = $$ParkingLocationsTableTableManager(
      $_db,
      $_db.parkingLocations,
    ).filter((f) => f.vehicleId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _parkingLocationsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$VehiclesTableFilterComposer
    extends Composer<_$AppDatabase, $VehiclesTable> {
  $$VehiclesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get make => $composableBuilder(
    column: $table.make,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get model => $composableBuilder(
    column: $table.model,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get year => $composableBuilder(
    column: $table.year,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get vin => $composableBuilder(
    column: $table.vin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get engine => $composableBuilder(
    column: $table.engine,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get transmission => $composableBuilder(
    column: $table.transmission,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get drivetrain => $composableBuilder(
    column: $table.drivetrain,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtUtcMs => $composableBuilder(
    column: $table.createdAtUtcMs,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> vehicleComponentsRefs(
    Expression<bool> Function($$VehicleComponentsTableFilterComposer f) f,
  ) {
    final $$VehicleComponentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.vehicleComponents,
      getReferencedColumn: (t) => t.vehicleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VehicleComponentsTableFilterComposer(
            $db: $db,
            $table: $db.vehicleComponents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> odometerRecordsRefs(
    Expression<bool> Function($$OdometerRecordsTableFilterComposer f) f,
  ) {
    final $$OdometerRecordsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.odometerRecords,
      getReferencedColumn: (t) => t.vehicleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OdometerRecordsTableFilterComposer(
            $db: $db,
            $table: $db.odometerRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> adapterProfilesRefs(
    Expression<bool> Function($$AdapterProfilesTableFilterComposer f) f,
  ) {
    final $$AdapterProfilesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.adapterProfiles,
      getReferencedColumn: (t) => t.vehicleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AdapterProfilesTableFilterComposer(
            $db: $db,
            $table: $db.adapterProfiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> connectionSessionsRefs(
    Expression<bool> Function($$ConnectionSessionsTableFilterComposer f) f,
  ) {
    final $$ConnectionSessionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.connectionSessions,
      getReferencedColumn: (t) => t.vehicleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ConnectionSessionsTableFilterComposer(
            $db: $db,
            $table: $db.connectionSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> tripsRefs(
    Expression<bool> Function($$TripsTableFilterComposer f) f,
  ) {
    final $$TripsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.trips,
      getReferencedColumn: (t) => t.vehicleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TripsTableFilterComposer(
            $db: $db,
            $table: $db.trips,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> diagnosticEventsRefs(
    Expression<bool> Function($$DiagnosticEventsTableFilterComposer f) f,
  ) {
    final $$DiagnosticEventsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.diagnosticEvents,
      getReferencedColumn: (t) => t.vehicleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DiagnosticEventsTableFilterComposer(
            $db: $db,
            $table: $db.diagnosticEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> parkingLocationsRefs(
    Expression<bool> Function($$ParkingLocationsTableFilterComposer f) f,
  ) {
    final $$ParkingLocationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.parkingLocations,
      getReferencedColumn: (t) => t.vehicleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ParkingLocationsTableFilterComposer(
            $db: $db,
            $table: $db.parkingLocations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$VehiclesTableOrderingComposer
    extends Composer<_$AppDatabase, $VehiclesTable> {
  $$VehiclesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get make => $composableBuilder(
    column: $table.make,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get model => $composableBuilder(
    column: $table.model,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get year => $composableBuilder(
    column: $table.year,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get vin => $composableBuilder(
    column: $table.vin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get engine => $composableBuilder(
    column: $table.engine,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get transmission => $composableBuilder(
    column: $table.transmission,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get drivetrain => $composableBuilder(
    column: $table.drivetrain,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtUtcMs => $composableBuilder(
    column: $table.createdAtUtcMs,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$VehiclesTableAnnotationComposer
    extends Composer<_$AppDatabase, $VehiclesTable> {
  $$VehiclesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get make =>
      $composableBuilder(column: $table.make, builder: (column) => column);

  GeneratedColumn<String> get model =>
      $composableBuilder(column: $table.model, builder: (column) => column);

  GeneratedColumn<int> get year =>
      $composableBuilder(column: $table.year, builder: (column) => column);

  GeneratedColumn<String> get vin =>
      $composableBuilder(column: $table.vin, builder: (column) => column);

  GeneratedColumn<String> get engine =>
      $composableBuilder(column: $table.engine, builder: (column) => column);

  GeneratedColumn<String> get transmission => $composableBuilder(
    column: $table.transmission,
    builder: (column) => column,
  );

  GeneratedColumn<String> get drivetrain => $composableBuilder(
    column: $table.drivetrain,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<int> get createdAtUtcMs => $composableBuilder(
    column: $table.createdAtUtcMs,
    builder: (column) => column,
  );

  Expression<T> vehicleComponentsRefs<T extends Object>(
    Expression<T> Function($$VehicleComponentsTableAnnotationComposer a) f,
  ) {
    final $$VehicleComponentsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.vehicleComponents,
          getReferencedColumn: (t) => t.vehicleId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$VehicleComponentsTableAnnotationComposer(
                $db: $db,
                $table: $db.vehicleComponents,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> odometerRecordsRefs<T extends Object>(
    Expression<T> Function($$OdometerRecordsTableAnnotationComposer a) f,
  ) {
    final $$OdometerRecordsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.odometerRecords,
      getReferencedColumn: (t) => t.vehicleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OdometerRecordsTableAnnotationComposer(
            $db: $db,
            $table: $db.odometerRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> adapterProfilesRefs<T extends Object>(
    Expression<T> Function($$AdapterProfilesTableAnnotationComposer a) f,
  ) {
    final $$AdapterProfilesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.adapterProfiles,
      getReferencedColumn: (t) => t.vehicleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AdapterProfilesTableAnnotationComposer(
            $db: $db,
            $table: $db.adapterProfiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> connectionSessionsRefs<T extends Object>(
    Expression<T> Function($$ConnectionSessionsTableAnnotationComposer a) f,
  ) {
    final $$ConnectionSessionsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.connectionSessions,
          getReferencedColumn: (t) => t.vehicleId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ConnectionSessionsTableAnnotationComposer(
                $db: $db,
                $table: $db.connectionSessions,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> tripsRefs<T extends Object>(
    Expression<T> Function($$TripsTableAnnotationComposer a) f,
  ) {
    final $$TripsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.trips,
      getReferencedColumn: (t) => t.vehicleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TripsTableAnnotationComposer(
            $db: $db,
            $table: $db.trips,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> diagnosticEventsRefs<T extends Object>(
    Expression<T> Function($$DiagnosticEventsTableAnnotationComposer a) f,
  ) {
    final $$DiagnosticEventsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.diagnosticEvents,
      getReferencedColumn: (t) => t.vehicleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DiagnosticEventsTableAnnotationComposer(
            $db: $db,
            $table: $db.diagnosticEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> parkingLocationsRefs<T extends Object>(
    Expression<T> Function($$ParkingLocationsTableAnnotationComposer a) f,
  ) {
    final $$ParkingLocationsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.parkingLocations,
      getReferencedColumn: (t) => t.vehicleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ParkingLocationsTableAnnotationComposer(
            $db: $db,
            $table: $db.parkingLocations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$VehiclesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $VehiclesTable,
          Vehicle,
          $$VehiclesTableFilterComposer,
          $$VehiclesTableOrderingComposer,
          $$VehiclesTableAnnotationComposer,
          $$VehiclesTableCreateCompanionBuilder,
          $$VehiclesTableUpdateCompanionBuilder,
          (Vehicle, $$VehiclesTableReferences),
          Vehicle,
          PrefetchHooks Function({
            bool vehicleComponentsRefs,
            bool odometerRecordsRefs,
            bool adapterProfilesRefs,
            bool connectionSessionsRefs,
            bool tripsRefs,
            bool diagnosticEventsRefs,
            bool parkingLocationsRefs,
          })
        > {
  $$VehiclesTableTableManager(_$AppDatabase db, $VehiclesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$VehiclesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$VehiclesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$VehiclesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> make = const Value.absent(),
                Value<String> model = const Value.absent(),
                Value<int> year = const Value.absent(),
                Value<String?> vin = const Value.absent(),
                Value<String> engine = const Value.absent(),
                Value<String> transmission = const Value.absent(),
                Value<String> drivetrain = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<int> createdAtUtcMs = const Value.absent(),
              }) => VehiclesCompanion(
                id: id,
                name: name,
                make: make,
                model: model,
                year: year,
                vin: vin,
                engine: engine,
                transmission: transmission,
                drivetrain: drivetrain,
                notes: notes,
                createdAtUtcMs: createdAtUtcMs,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required String make,
                required String model,
                required int year,
                Value<String?> vin = const Value.absent(),
                required String engine,
                required String transmission,
                required String drivetrain,
                Value<String?> notes = const Value.absent(),
                required int createdAtUtcMs,
              }) => VehiclesCompanion.insert(
                id: id,
                name: name,
                make: make,
                model: model,
                year: year,
                vin: vin,
                engine: engine,
                transmission: transmission,
                drivetrain: drivetrain,
                notes: notes,
                createdAtUtcMs: createdAtUtcMs,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$VehiclesTable, Vehicle>(table),
                  $$VehiclesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                vehicleComponentsRefs = false,
                odometerRecordsRefs = false,
                adapterProfilesRefs = false,
                connectionSessionsRefs = false,
                tripsRefs = false,
                diagnosticEventsRefs = false,
                parkingLocationsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (vehicleComponentsRefs) db.vehicleComponents,
                    if (odometerRecordsRefs) db.odometerRecords,
                    if (adapterProfilesRefs) db.adapterProfiles,
                    if (connectionSessionsRefs) db.connectionSessions,
                    if (tripsRefs) db.trips,
                    if (diagnosticEventsRefs) db.diagnosticEvents,
                    if (parkingLocationsRefs) db.parkingLocations,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (vehicleComponentsRefs)
                        await $_getPrefetchedDataByColumns<
                          Vehicle,
                          $VehiclesTable,
                          VehicleComponent,
                          $VehicleComponentsTable
                        >(
                          currentTable: table,
                          referencedTable: $$VehiclesTableReferences
                              ._vehicleComponentsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$VehiclesTableReferences(
                                db,
                                table,
                                p0,
                              ).vehicleComponentsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'vehicle_id',
                          typedResults: items,
                        ),
                      if (odometerRecordsRefs)
                        await $_getPrefetchedDataByColumns<
                          Vehicle,
                          $VehiclesTable,
                          OdometerRecord,
                          $OdometerRecordsTable
                        >(
                          currentTable: table,
                          referencedTable: $$VehiclesTableReferences
                              ._odometerRecordsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$VehiclesTableReferences(
                                db,
                                table,
                                p0,
                              ).odometerRecordsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'vehicle_id',
                          typedResults: items,
                        ),
                      if (adapterProfilesRefs)
                        await $_getPrefetchedDataByColumns<
                          Vehicle,
                          $VehiclesTable,
                          AdapterProfile,
                          $AdapterProfilesTable
                        >(
                          currentTable: table,
                          referencedTable: $$VehiclesTableReferences
                              ._adapterProfilesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$VehiclesTableReferences(
                                db,
                                table,
                                p0,
                              ).adapterProfilesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'vehicle_id',
                          typedResults: items,
                        ),
                      if (connectionSessionsRefs)
                        await $_getPrefetchedDataByColumns<
                          Vehicle,
                          $VehiclesTable,
                          ConnectionSession,
                          $ConnectionSessionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$VehiclesTableReferences
                              ._connectionSessionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$VehiclesTableReferences(
                                db,
                                table,
                                p0,
                              ).connectionSessionsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'vehicle_id',
                          typedResults: items,
                        ),
                      if (tripsRefs)
                        await $_getPrefetchedDataByColumns<
                          Vehicle,
                          $VehiclesTable,
                          Trip,
                          $TripsTable
                        >(
                          currentTable: table,
                          referencedTable: $$VehiclesTableReferences
                              ._tripsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$VehiclesTableReferences(
                                db,
                                table,
                                p0,
                              ).tripsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'vehicle_id',
                          typedResults: items,
                        ),
                      if (diagnosticEventsRefs)
                        await $_getPrefetchedDataByColumns<
                          Vehicle,
                          $VehiclesTable,
                          DiagnosticEvent,
                          $DiagnosticEventsTable
                        >(
                          currentTable: table,
                          referencedTable: $$VehiclesTableReferences
                              ._diagnosticEventsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$VehiclesTableReferences(
                                db,
                                table,
                                p0,
                              ).diagnosticEventsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'vehicle_id',
                          typedResults: items,
                        ),
                      if (parkingLocationsRefs)
                        await $_getPrefetchedDataByColumns<
                          Vehicle,
                          $VehiclesTable,
                          ParkingLocation,
                          $ParkingLocationsTable
                        >(
                          currentTable: table,
                          referencedTable: $$VehiclesTableReferences
                              ._parkingLocationsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$VehiclesTableReferences(
                                db,
                                table,
                                p0,
                              ).parkingLocationsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'vehicle_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$VehiclesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $VehiclesTable,
      Vehicle,
      $$VehiclesTableFilterComposer,
      $$VehiclesTableOrderingComposer,
      $$VehiclesTableAnnotationComposer,
      $$VehiclesTableCreateCompanionBuilder,
      $$VehiclesTableUpdateCompanionBuilder,
      (Vehicle, $$VehiclesTableReferences),
      Vehicle,
      PrefetchHooks Function({
        bool vehicleComponentsRefs,
        bool odometerRecordsRefs,
        bool adapterProfilesRefs,
        bool connectionSessionsRefs,
        bool tripsRefs,
        bool diagnosticEventsRefs,
        bool parkingLocationsRefs,
      })
    >;
typedef $$VehicleComponentsTableCreateCompanionBuilder =
    VehicleComponentsCompanion Function({
      Value<int> id,
      required int vehicleId,
      required String kind,
      required String name,
      Value<String?> details,
      Value<int?> installedAtUtcMs,
      Value<int?> installedOdometerKm,
      Value<int?> costMinor,
      Value<String?> note,
      required int createdAtUtcMs,
    });
typedef $$VehicleComponentsTableUpdateCompanionBuilder =
    VehicleComponentsCompanion Function({
      Value<int> id,
      Value<int> vehicleId,
      Value<String> kind,
      Value<String> name,
      Value<String?> details,
      Value<int?> installedAtUtcMs,
      Value<int?> installedOdometerKm,
      Value<int?> costMinor,
      Value<String?> note,
      Value<int> createdAtUtcMs,
    });

final class $$VehicleComponentsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $VehicleComponentsTable,
          VehicleComponent
        > {
  $$VehicleComponentsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $VehiclesTable _vehicleIdTable(_$AppDatabase db) =>
      db.vehicles.createAlias('vehicle_components__vehicle_id__vehicles__id');

  $$VehiclesTableProcessedTableManager get vehicleId {
    final $_column = $_itemColumn<int>('vehicle_id')!;

    final manager = $$VehiclesTableTableManager(
      $_db,
      $_db.vehicles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_vehicleIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$VehicleComponentsTableFilterComposer
    extends Composer<_$AppDatabase, $VehicleComponentsTable> {
  $$VehicleComponentsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get details => $composableBuilder(
    column: $table.details,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get installedAtUtcMs => $composableBuilder(
    column: $table.installedAtUtcMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get installedOdometerKm => $composableBuilder(
    column: $table.installedOdometerKm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get costMinor => $composableBuilder(
    column: $table.costMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtUtcMs => $composableBuilder(
    column: $table.createdAtUtcMs,
    builder: (column) => ColumnFilters(column),
  );

  $$VehiclesTableFilterComposer get vehicleId {
    final $$VehiclesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.vehicleId,
      referencedTable: $db.vehicles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VehiclesTableFilterComposer(
            $db: $db,
            $table: $db.vehicles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$VehicleComponentsTableOrderingComposer
    extends Composer<_$AppDatabase, $VehicleComponentsTable> {
  $$VehicleComponentsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get details => $composableBuilder(
    column: $table.details,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get installedAtUtcMs => $composableBuilder(
    column: $table.installedAtUtcMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get installedOdometerKm => $composableBuilder(
    column: $table.installedOdometerKm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get costMinor => $composableBuilder(
    column: $table.costMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtUtcMs => $composableBuilder(
    column: $table.createdAtUtcMs,
    builder: (column) => ColumnOrderings(column),
  );

  $$VehiclesTableOrderingComposer get vehicleId {
    final $$VehiclesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.vehicleId,
      referencedTable: $db.vehicles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VehiclesTableOrderingComposer(
            $db: $db,
            $table: $db.vehicles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$VehicleComponentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $VehicleComponentsTable> {
  $$VehicleComponentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get details =>
      $composableBuilder(column: $table.details, builder: (column) => column);

  GeneratedColumn<int> get installedAtUtcMs => $composableBuilder(
    column: $table.installedAtUtcMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get installedOdometerKm => $composableBuilder(
    column: $table.installedOdometerKm,
    builder: (column) => column,
  );

  GeneratedColumn<int> get costMinor =>
      $composableBuilder(column: $table.costMinor, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<int> get createdAtUtcMs => $composableBuilder(
    column: $table.createdAtUtcMs,
    builder: (column) => column,
  );

  $$VehiclesTableAnnotationComposer get vehicleId {
    final $$VehiclesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.vehicleId,
      referencedTable: $db.vehicles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VehiclesTableAnnotationComposer(
            $db: $db,
            $table: $db.vehicles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$VehicleComponentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $VehicleComponentsTable,
          VehicleComponent,
          $$VehicleComponentsTableFilterComposer,
          $$VehicleComponentsTableOrderingComposer,
          $$VehicleComponentsTableAnnotationComposer,
          $$VehicleComponentsTableCreateCompanionBuilder,
          $$VehicleComponentsTableUpdateCompanionBuilder,
          (VehicleComponent, $$VehicleComponentsTableReferences),
          VehicleComponent,
          PrefetchHooks Function({bool vehicleId})
        > {
  $$VehicleComponentsTableTableManager(
    _$AppDatabase db,
    $VehicleComponentsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$VehicleComponentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$VehicleComponentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$VehicleComponentsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> vehicleId = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> details = const Value.absent(),
                Value<int?> installedAtUtcMs = const Value.absent(),
                Value<int?> installedOdometerKm = const Value.absent(),
                Value<int?> costMinor = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<int> createdAtUtcMs = const Value.absent(),
              }) => VehicleComponentsCompanion(
                id: id,
                vehicleId: vehicleId,
                kind: kind,
                name: name,
                details: details,
                installedAtUtcMs: installedAtUtcMs,
                installedOdometerKm: installedOdometerKm,
                costMinor: costMinor,
                note: note,
                createdAtUtcMs: createdAtUtcMs,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int vehicleId,
                required String kind,
                required String name,
                Value<String?> details = const Value.absent(),
                Value<int?> installedAtUtcMs = const Value.absent(),
                Value<int?> installedOdometerKm = const Value.absent(),
                Value<int?> costMinor = const Value.absent(),
                Value<String?> note = const Value.absent(),
                required int createdAtUtcMs,
              }) => VehicleComponentsCompanion.insert(
                id: id,
                vehicleId: vehicleId,
                kind: kind,
                name: name,
                details: details,
                installedAtUtcMs: installedAtUtcMs,
                installedOdometerKm: installedOdometerKm,
                costMinor: costMinor,
                note: note,
                createdAtUtcMs: createdAtUtcMs,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$VehicleComponentsTable, VehicleComponent>(table),
                  $$VehicleComponentsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({vehicleId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (vehicleId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.vehicleId,
                        referencedTable: $$VehicleComponentsTableReferences
                            ._vehicleIdTable(db),
                        referencedColumn: $$VehicleComponentsTableReferences
                            ._vehicleIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$VehicleComponentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $VehicleComponentsTable,
      VehicleComponent,
      $$VehicleComponentsTableFilterComposer,
      $$VehicleComponentsTableOrderingComposer,
      $$VehicleComponentsTableAnnotationComposer,
      $$VehicleComponentsTableCreateCompanionBuilder,
      $$VehicleComponentsTableUpdateCompanionBuilder,
      (VehicleComponent, $$VehicleComponentsTableReferences),
      VehicleComponent,
      PrefetchHooks Function({bool vehicleId})
    >;
typedef $$OdometerRecordsTableCreateCompanionBuilder =
    OdometerRecordsCompanion Function({
      Value<int> id,
      required int vehicleId,
      required int odometerKm,
      required int recordedAtUtcMs,
      required String source,
      Value<String?> note,
    });
typedef $$OdometerRecordsTableUpdateCompanionBuilder =
    OdometerRecordsCompanion Function({
      Value<int> id,
      Value<int> vehicleId,
      Value<int> odometerKm,
      Value<int> recordedAtUtcMs,
      Value<String> source,
      Value<String?> note,
    });

final class $$OdometerRecordsTableReferences
    extends
        BaseReferences<_$AppDatabase, $OdometerRecordsTable, OdometerRecord> {
  $$OdometerRecordsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $VehiclesTable _vehicleIdTable(_$AppDatabase db) =>
      db.vehicles.createAlias('odometer_records__vehicle_id__vehicles__id');

  $$VehiclesTableProcessedTableManager get vehicleId {
    final $_column = $_itemColumn<int>('vehicle_id')!;

    final manager = $$VehiclesTableTableManager(
      $_db,
      $_db.vehicles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_vehicleIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$OdometerRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $OdometerRecordsTable> {
  $$OdometerRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get odometerKm => $composableBuilder(
    column: $table.odometerKm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get recordedAtUtcMs => $composableBuilder(
    column: $table.recordedAtUtcMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  $$VehiclesTableFilterComposer get vehicleId {
    final $$VehiclesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.vehicleId,
      referencedTable: $db.vehicles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VehiclesTableFilterComposer(
            $db: $db,
            $table: $db.vehicles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$OdometerRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $OdometerRecordsTable> {
  $$OdometerRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get odometerKm => $composableBuilder(
    column: $table.odometerKm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get recordedAtUtcMs => $composableBuilder(
    column: $table.recordedAtUtcMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  $$VehiclesTableOrderingComposer get vehicleId {
    final $$VehiclesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.vehicleId,
      referencedTable: $db.vehicles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VehiclesTableOrderingComposer(
            $db: $db,
            $table: $db.vehicles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$OdometerRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $OdometerRecordsTable> {
  $$OdometerRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get odometerKm => $composableBuilder(
    column: $table.odometerKm,
    builder: (column) => column,
  );

  GeneratedColumn<int> get recordedAtUtcMs => $composableBuilder(
    column: $table.recordedAtUtcMs,
    builder: (column) => column,
  );

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  $$VehiclesTableAnnotationComposer get vehicleId {
    final $$VehiclesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.vehicleId,
      referencedTable: $db.vehicles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VehiclesTableAnnotationComposer(
            $db: $db,
            $table: $db.vehicles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$OdometerRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $OdometerRecordsTable,
          OdometerRecord,
          $$OdometerRecordsTableFilterComposer,
          $$OdometerRecordsTableOrderingComposer,
          $$OdometerRecordsTableAnnotationComposer,
          $$OdometerRecordsTableCreateCompanionBuilder,
          $$OdometerRecordsTableUpdateCompanionBuilder,
          (OdometerRecord, $$OdometerRecordsTableReferences),
          OdometerRecord,
          PrefetchHooks Function({bool vehicleId})
        > {
  $$OdometerRecordsTableTableManager(
    _$AppDatabase db,
    $OdometerRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OdometerRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OdometerRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OdometerRecordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> vehicleId = const Value.absent(),
                Value<int> odometerKm = const Value.absent(),
                Value<int> recordedAtUtcMs = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<String?> note = const Value.absent(),
              }) => OdometerRecordsCompanion(
                id: id,
                vehicleId: vehicleId,
                odometerKm: odometerKm,
                recordedAtUtcMs: recordedAtUtcMs,
                source: source,
                note: note,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int vehicleId,
                required int odometerKm,
                required int recordedAtUtcMs,
                required String source,
                Value<String?> note = const Value.absent(),
              }) => OdometerRecordsCompanion.insert(
                id: id,
                vehicleId: vehicleId,
                odometerKm: odometerKm,
                recordedAtUtcMs: recordedAtUtcMs,
                source: source,
                note: note,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$OdometerRecordsTable, OdometerRecord>(table),
                  $$OdometerRecordsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({vehicleId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (vehicleId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.vehicleId,
                        referencedTable: $$OdometerRecordsTableReferences
                            ._vehicleIdTable(db),
                        referencedColumn: $$OdometerRecordsTableReferences
                            ._vehicleIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$OdometerRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $OdometerRecordsTable,
      OdometerRecord,
      $$OdometerRecordsTableFilterComposer,
      $$OdometerRecordsTableOrderingComposer,
      $$OdometerRecordsTableAnnotationComposer,
      $$OdometerRecordsTableCreateCompanionBuilder,
      $$OdometerRecordsTableUpdateCompanionBuilder,
      (OdometerRecord, $$OdometerRecordsTableReferences),
      OdometerRecord,
      PrefetchHooks Function({bool vehicleId})
    >;
typedef $$AdapterProfilesTableCreateCompanionBuilder =
    AdapterProfilesCompanion Function({
      Value<int> id,
      required int vehicleId,
      required String name,
      required String address,
      Value<String?> protocolHint,
      required int createdAtUtcMs,
    });
typedef $$AdapterProfilesTableUpdateCompanionBuilder =
    AdapterProfilesCompanion Function({
      Value<int> id,
      Value<int> vehicleId,
      Value<String> name,
      Value<String> address,
      Value<String?> protocolHint,
      Value<int> createdAtUtcMs,
    });

final class $$AdapterProfilesTableReferences
    extends
        BaseReferences<_$AppDatabase, $AdapterProfilesTable, AdapterProfile> {
  $$AdapterProfilesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $VehiclesTable _vehicleIdTable(_$AppDatabase db) =>
      db.vehicles.createAlias('adapter_profiles__vehicle_id__vehicles__id');

  $$VehiclesTableProcessedTableManager get vehicleId {
    final $_column = $_itemColumn<int>('vehicle_id')!;

    final manager = $$VehiclesTableTableManager(
      $_db,
      $_db.vehicles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_vehicleIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$AdapterProfilesTableFilterComposer
    extends Composer<_$AppDatabase, $AdapterProfilesTable> {
  $$AdapterProfilesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get address => $composableBuilder(
    column: $table.address,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get protocolHint => $composableBuilder(
    column: $table.protocolHint,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtUtcMs => $composableBuilder(
    column: $table.createdAtUtcMs,
    builder: (column) => ColumnFilters(column),
  );

  $$VehiclesTableFilterComposer get vehicleId {
    final $$VehiclesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.vehicleId,
      referencedTable: $db.vehicles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VehiclesTableFilterComposer(
            $db: $db,
            $table: $db.vehicles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AdapterProfilesTableOrderingComposer
    extends Composer<_$AppDatabase, $AdapterProfilesTable> {
  $$AdapterProfilesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get address => $composableBuilder(
    column: $table.address,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get protocolHint => $composableBuilder(
    column: $table.protocolHint,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtUtcMs => $composableBuilder(
    column: $table.createdAtUtcMs,
    builder: (column) => ColumnOrderings(column),
  );

  $$VehiclesTableOrderingComposer get vehicleId {
    final $$VehiclesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.vehicleId,
      referencedTable: $db.vehicles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VehiclesTableOrderingComposer(
            $db: $db,
            $table: $db.vehicles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AdapterProfilesTableAnnotationComposer
    extends Composer<_$AppDatabase, $AdapterProfilesTable> {
  $$AdapterProfilesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get address =>
      $composableBuilder(column: $table.address, builder: (column) => column);

  GeneratedColumn<String> get protocolHint => $composableBuilder(
    column: $table.protocolHint,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAtUtcMs => $composableBuilder(
    column: $table.createdAtUtcMs,
    builder: (column) => column,
  );

  $$VehiclesTableAnnotationComposer get vehicleId {
    final $$VehiclesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.vehicleId,
      referencedTable: $db.vehicles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VehiclesTableAnnotationComposer(
            $db: $db,
            $table: $db.vehicles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AdapterProfilesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AdapterProfilesTable,
          AdapterProfile,
          $$AdapterProfilesTableFilterComposer,
          $$AdapterProfilesTableOrderingComposer,
          $$AdapterProfilesTableAnnotationComposer,
          $$AdapterProfilesTableCreateCompanionBuilder,
          $$AdapterProfilesTableUpdateCompanionBuilder,
          (AdapterProfile, $$AdapterProfilesTableReferences),
          AdapterProfile,
          PrefetchHooks Function({bool vehicleId})
        > {
  $$AdapterProfilesTableTableManager(
    _$AppDatabase db,
    $AdapterProfilesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AdapterProfilesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AdapterProfilesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AdapterProfilesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> vehicleId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> address = const Value.absent(),
                Value<String?> protocolHint = const Value.absent(),
                Value<int> createdAtUtcMs = const Value.absent(),
              }) => AdapterProfilesCompanion(
                id: id,
                vehicleId: vehicleId,
                name: name,
                address: address,
                protocolHint: protocolHint,
                createdAtUtcMs: createdAtUtcMs,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int vehicleId,
                required String name,
                required String address,
                Value<String?> protocolHint = const Value.absent(),
                required int createdAtUtcMs,
              }) => AdapterProfilesCompanion.insert(
                id: id,
                vehicleId: vehicleId,
                name: name,
                address: address,
                protocolHint: protocolHint,
                createdAtUtcMs: createdAtUtcMs,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AdapterProfilesTable, AdapterProfile>(table),
                  $$AdapterProfilesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({vehicleId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (vehicleId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.vehicleId,
                        referencedTable: $$AdapterProfilesTableReferences
                            ._vehicleIdTable(db),
                        referencedColumn: $$AdapterProfilesTableReferences
                            ._vehicleIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$AdapterProfilesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AdapterProfilesTable,
      AdapterProfile,
      $$AdapterProfilesTableFilterComposer,
      $$AdapterProfilesTableOrderingComposer,
      $$AdapterProfilesTableAnnotationComposer,
      $$AdapterProfilesTableCreateCompanionBuilder,
      $$AdapterProfilesTableUpdateCompanionBuilder,
      (AdapterProfile, $$AdapterProfilesTableReferences),
      AdapterProfile,
      PrefetchHooks Function({bool vehicleId})
    >;
typedef $$ConnectionSessionsTableCreateCompanionBuilder =
    ConnectionSessionsCompanion Function({
      Value<int> id,
      required int vehicleId,
      Value<int?> adapterProfileId,
      required int startedAtUtcMs,
      Value<int?> endedAtUtcMs,
      required String status,
      Value<String?> protocol,
      Value<String?> adapterVersion,
      Value<String?> error,
      Value<bool> demo,
    });
typedef $$ConnectionSessionsTableUpdateCompanionBuilder =
    ConnectionSessionsCompanion Function({
      Value<int> id,
      Value<int> vehicleId,
      Value<int?> adapterProfileId,
      Value<int> startedAtUtcMs,
      Value<int?> endedAtUtcMs,
      Value<String> status,
      Value<String?> protocol,
      Value<String?> adapterVersion,
      Value<String?> error,
      Value<bool> demo,
    });

final class $$ConnectionSessionsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $ConnectionSessionsTable,
          ConnectionSession
        > {
  $$ConnectionSessionsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $VehiclesTable _vehicleIdTable(_$AppDatabase db) =>
      db.vehicles.createAlias('connection_sessions__vehicle_id__vehicles__id');

  $$VehiclesTableProcessedTableManager get vehicleId {
    final $_column = $_itemColumn<int>('vehicle_id')!;

    final manager = $$VehiclesTableTableManager(
      $_db,
      $_db.vehicles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_vehicleIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ConnectionSessionsTableFilterComposer
    extends Composer<_$AppDatabase, $ConnectionSessionsTable> {
  $$ConnectionSessionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get adapterProfileId => $composableBuilder(
    column: $table.adapterProfileId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startedAtUtcMs => $composableBuilder(
    column: $table.startedAtUtcMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get endedAtUtcMs => $composableBuilder(
    column: $table.endedAtUtcMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get protocol => $composableBuilder(
    column: $table.protocol,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get adapterVersion => $composableBuilder(
    column: $table.adapterVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get error => $composableBuilder(
    column: $table.error,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get demo => $composableBuilder(
    column: $table.demo,
    builder: (column) => ColumnFilters(column),
  );

  $$VehiclesTableFilterComposer get vehicleId {
    final $$VehiclesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.vehicleId,
      referencedTable: $db.vehicles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VehiclesTableFilterComposer(
            $db: $db,
            $table: $db.vehicles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ConnectionSessionsTableOrderingComposer
    extends Composer<_$AppDatabase, $ConnectionSessionsTable> {
  $$ConnectionSessionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get adapterProfileId => $composableBuilder(
    column: $table.adapterProfileId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startedAtUtcMs => $composableBuilder(
    column: $table.startedAtUtcMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get endedAtUtcMs => $composableBuilder(
    column: $table.endedAtUtcMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get protocol => $composableBuilder(
    column: $table.protocol,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get adapterVersion => $composableBuilder(
    column: $table.adapterVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get error => $composableBuilder(
    column: $table.error,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get demo => $composableBuilder(
    column: $table.demo,
    builder: (column) => ColumnOrderings(column),
  );

  $$VehiclesTableOrderingComposer get vehicleId {
    final $$VehiclesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.vehicleId,
      referencedTable: $db.vehicles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VehiclesTableOrderingComposer(
            $db: $db,
            $table: $db.vehicles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ConnectionSessionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ConnectionSessionsTable> {
  $$ConnectionSessionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get adapterProfileId => $composableBuilder(
    column: $table.adapterProfileId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get startedAtUtcMs => $composableBuilder(
    column: $table.startedAtUtcMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get endedAtUtcMs => $composableBuilder(
    column: $table.endedAtUtcMs,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get protocol =>
      $composableBuilder(column: $table.protocol, builder: (column) => column);

  GeneratedColumn<String> get adapterVersion => $composableBuilder(
    column: $table.adapterVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get error =>
      $composableBuilder(column: $table.error, builder: (column) => column);

  GeneratedColumn<bool> get demo =>
      $composableBuilder(column: $table.demo, builder: (column) => column);

  $$VehiclesTableAnnotationComposer get vehicleId {
    final $$VehiclesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.vehicleId,
      referencedTable: $db.vehicles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VehiclesTableAnnotationComposer(
            $db: $db,
            $table: $db.vehicles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ConnectionSessionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ConnectionSessionsTable,
          ConnectionSession,
          $$ConnectionSessionsTableFilterComposer,
          $$ConnectionSessionsTableOrderingComposer,
          $$ConnectionSessionsTableAnnotationComposer,
          $$ConnectionSessionsTableCreateCompanionBuilder,
          $$ConnectionSessionsTableUpdateCompanionBuilder,
          (ConnectionSession, $$ConnectionSessionsTableReferences),
          ConnectionSession,
          PrefetchHooks Function({bool vehicleId})
        > {
  $$ConnectionSessionsTableTableManager(
    _$AppDatabase db,
    $ConnectionSessionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ConnectionSessionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ConnectionSessionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ConnectionSessionsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> vehicleId = const Value.absent(),
                Value<int?> adapterProfileId = const Value.absent(),
                Value<int> startedAtUtcMs = const Value.absent(),
                Value<int?> endedAtUtcMs = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> protocol = const Value.absent(),
                Value<String?> adapterVersion = const Value.absent(),
                Value<String?> error = const Value.absent(),
                Value<bool> demo = const Value.absent(),
              }) => ConnectionSessionsCompanion(
                id: id,
                vehicleId: vehicleId,
                adapterProfileId: adapterProfileId,
                startedAtUtcMs: startedAtUtcMs,
                endedAtUtcMs: endedAtUtcMs,
                status: status,
                protocol: protocol,
                adapterVersion: adapterVersion,
                error: error,
                demo: demo,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int vehicleId,
                Value<int?> adapterProfileId = const Value.absent(),
                required int startedAtUtcMs,
                Value<int?> endedAtUtcMs = const Value.absent(),
                required String status,
                Value<String?> protocol = const Value.absent(),
                Value<String?> adapterVersion = const Value.absent(),
                Value<String?> error = const Value.absent(),
                Value<bool> demo = const Value.absent(),
              }) => ConnectionSessionsCompanion.insert(
                id: id,
                vehicleId: vehicleId,
                adapterProfileId: adapterProfileId,
                startedAtUtcMs: startedAtUtcMs,
                endedAtUtcMs: endedAtUtcMs,
                status: status,
                protocol: protocol,
                adapterVersion: adapterVersion,
                error: error,
                demo: demo,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ConnectionSessionsTable, ConnectionSession>(
                    table,
                  ),
                  $$ConnectionSessionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({vehicleId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (vehicleId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.vehicleId,
                        referencedTable: $$ConnectionSessionsTableReferences
                            ._vehicleIdTable(db),
                        referencedColumn: $$ConnectionSessionsTableReferences
                            ._vehicleIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ConnectionSessionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ConnectionSessionsTable,
      ConnectionSession,
      $$ConnectionSessionsTableFilterComposer,
      $$ConnectionSessionsTableOrderingComposer,
      $$ConnectionSessionsTableAnnotationComposer,
      $$ConnectionSessionsTableCreateCompanionBuilder,
      $$ConnectionSessionsTableUpdateCompanionBuilder,
      (ConnectionSession, $$ConnectionSessionsTableReferences),
      ConnectionSession,
      PrefetchHooks Function({bool vehicleId})
    >;
typedef $$TripsTableCreateCompanionBuilder = TripsCompanion Function({
  Value<int> id,
  required int vehicleId,
  required int startedAtUtcMs,
  Value<int?> endedAtUtcMs,
  Value<int?> startMonoUs,
  required String status,
  Value<double> distanceM,
  Value<int> movingMs,
  Value<int> stoppedMs,
  Value<double> avgSpeedKmh,
  Value<double> movingAvgSpeedKmh,
  Value<double> maxGpsSpeedKmh,
  Value<double> maxObdSpeedKmh,
  Value<int> gapCount,
  Value<int> locationCount,
  Value<int> motionBatchCount,
  Value<int> obdSampleCount,
  Value<bool> hasGps,
  Value<bool> hasImu,
  Value<bool> hasObd,
  Value<bool> demo,
  Value<String?> error,
  required int updatedAtUtcMs,
});
typedef $$TripsTableUpdateCompanionBuilder = TripsCompanion Function({
  Value<int> id,
  Value<int> vehicleId,
  Value<int> startedAtUtcMs,
  Value<int?> endedAtUtcMs,
  Value<int?> startMonoUs,
  Value<String> status,
  Value<double> distanceM,
  Value<int> movingMs,
  Value<int> stoppedMs,
  Value<double> avgSpeedKmh,
  Value<double> movingAvgSpeedKmh,
  Value<double> maxGpsSpeedKmh,
  Value<double> maxObdSpeedKmh,
  Value<int> gapCount,
  Value<int> locationCount,
  Value<int> motionBatchCount,
  Value<int> obdSampleCount,
  Value<bool> hasGps,
  Value<bool> hasImu,
  Value<bool> hasObd,
  Value<bool> demo,
  Value<String?> error,
  Value<int> updatedAtUtcMs,
});

final class $$TripsTableReferences
    extends BaseReferences<_$AppDatabase, $TripsTable, Trip> {
  $$TripsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $VehiclesTable _vehicleIdTable(_$AppDatabase db) =>
      db.vehicles.createAlias('trips__vehicle_id__vehicles__id');

  $$VehiclesTableProcessedTableManager get vehicleId {
    final $_column = $_itemColumn<int>('vehicle_id')!;

    final manager = $$VehiclesTableTableManager(
      $_db,
      $_db.vehicles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_vehicleIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$LocationSamplesTable, List<LocationSample>>
  _locationSamplesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.locationSamples,
    aliasName: 'trips__id__location_samples__trip_id',
  );

  $$LocationSamplesTableProcessedTableManager get locationSamplesRefs {
    final manager = $$LocationSamplesTableTableManager(
      $_db,
      $_db.locationSamples,
    ).filter((f) => f.tripId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _locationSamplesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$MotionBatchesTable, List<MotionBatche>>
  _motionBatchesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.motionBatches,
    aliasName: 'trips__id__motion_batches__trip_id',
  );

  $$MotionBatchesTableProcessedTableManager get motionBatchesRefs {
    final manager = $$MotionBatchesTableTableManager(
      $_db,
      $_db.motionBatches,
    ).filter((f) => f.tripId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_motionBatchesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ObdSamplesTable, List<ObdSample>>
  _obdSamplesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.obdSamples,
    aliasName: 'trips__id__obd_samples__trip_id',
  );

  $$ObdSamplesTableProcessedTableManager get obdSamplesRefs {
    final manager = $$ObdSamplesTableTableManager(
      $_db,
      $_db.obdSamples,
    ).filter((f) => f.tripId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_obdSamplesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$TripsTableFilterComposer extends Composer<_$AppDatabase, $TripsTable> {
  $$TripsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startedAtUtcMs => $composableBuilder(
    column: $table.startedAtUtcMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get endedAtUtcMs => $composableBuilder(
    column: $table.endedAtUtcMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startMonoUs => $composableBuilder(
    column: $table.startMonoUs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get distanceM => $composableBuilder(
    column: $table.distanceM,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get movingMs => $composableBuilder(
    column: $table.movingMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get stoppedMs => $composableBuilder(
    column: $table.stoppedMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get avgSpeedKmh => $composableBuilder(
    column: $table.avgSpeedKmh,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get movingAvgSpeedKmh => $composableBuilder(
    column: $table.movingAvgSpeedKmh,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get maxGpsSpeedKmh => $composableBuilder(
    column: $table.maxGpsSpeedKmh,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get maxObdSpeedKmh => $composableBuilder(
    column: $table.maxObdSpeedKmh,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get gapCount => $composableBuilder(
    column: $table.gapCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get locationCount => $composableBuilder(
    column: $table.locationCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get motionBatchCount => $composableBuilder(
    column: $table.motionBatchCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get obdSampleCount => $composableBuilder(
    column: $table.obdSampleCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get hasGps => $composableBuilder(
    column: $table.hasGps,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get hasImu => $composableBuilder(
    column: $table.hasImu,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get hasObd => $composableBuilder(
    column: $table.hasObd,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get demo => $composableBuilder(
    column: $table.demo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get error => $composableBuilder(
    column: $table.error,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtUtcMs => $composableBuilder(
    column: $table.updatedAtUtcMs,
    builder: (column) => ColumnFilters(column),
  );

  $$VehiclesTableFilterComposer get vehicleId {
    final $$VehiclesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.vehicleId,
      referencedTable: $db.vehicles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VehiclesTableFilterComposer(
            $db: $db,
            $table: $db.vehicles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> locationSamplesRefs(
    Expression<bool> Function($$LocationSamplesTableFilterComposer f) f,
  ) {
    final $$LocationSamplesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.locationSamples,
      getReferencedColumn: (t) => t.tripId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LocationSamplesTableFilterComposer(
            $db: $db,
            $table: $db.locationSamples,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> motionBatchesRefs(
    Expression<bool> Function($$MotionBatchesTableFilterComposer f) f,
  ) {
    final $$MotionBatchesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.motionBatches,
      getReferencedColumn: (t) => t.tripId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MotionBatchesTableFilterComposer(
            $db: $db,
            $table: $db.motionBatches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> obdSamplesRefs(
    Expression<bool> Function($$ObdSamplesTableFilterComposer f) f,
  ) {
    final $$ObdSamplesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.obdSamples,
      getReferencedColumn: (t) => t.tripId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ObdSamplesTableFilterComposer(
            $db: $db,
            $table: $db.obdSamples,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TripsTableOrderingComposer
    extends Composer<_$AppDatabase, $TripsTable> {
  $$TripsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startedAtUtcMs => $composableBuilder(
    column: $table.startedAtUtcMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get endedAtUtcMs => $composableBuilder(
    column: $table.endedAtUtcMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startMonoUs => $composableBuilder(
    column: $table.startMonoUs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get distanceM => $composableBuilder(
    column: $table.distanceM,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get movingMs => $composableBuilder(
    column: $table.movingMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get stoppedMs => $composableBuilder(
    column: $table.stoppedMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get avgSpeedKmh => $composableBuilder(
    column: $table.avgSpeedKmh,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get movingAvgSpeedKmh => $composableBuilder(
    column: $table.movingAvgSpeedKmh,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get maxGpsSpeedKmh => $composableBuilder(
    column: $table.maxGpsSpeedKmh,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get maxObdSpeedKmh => $composableBuilder(
    column: $table.maxObdSpeedKmh,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get gapCount => $composableBuilder(
    column: $table.gapCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get locationCount => $composableBuilder(
    column: $table.locationCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get motionBatchCount => $composableBuilder(
    column: $table.motionBatchCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get obdSampleCount => $composableBuilder(
    column: $table.obdSampleCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get hasGps => $composableBuilder(
    column: $table.hasGps,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get hasImu => $composableBuilder(
    column: $table.hasImu,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get hasObd => $composableBuilder(
    column: $table.hasObd,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get demo => $composableBuilder(
    column: $table.demo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get error => $composableBuilder(
    column: $table.error,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtUtcMs => $composableBuilder(
    column: $table.updatedAtUtcMs,
    builder: (column) => ColumnOrderings(column),
  );

  $$VehiclesTableOrderingComposer get vehicleId {
    final $$VehiclesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.vehicleId,
      referencedTable: $db.vehicles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VehiclesTableOrderingComposer(
            $db: $db,
            $table: $db.vehicles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TripsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TripsTable> {
  $$TripsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get startedAtUtcMs => $composableBuilder(
    column: $table.startedAtUtcMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get endedAtUtcMs => $composableBuilder(
    column: $table.endedAtUtcMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get startMonoUs => $composableBuilder(
    column: $table.startMonoUs,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<double> get distanceM =>
      $composableBuilder(column: $table.distanceM, builder: (column) => column);

  GeneratedColumn<int> get movingMs =>
      $composableBuilder(column: $table.movingMs, builder: (column) => column);

  GeneratedColumn<int> get stoppedMs =>
      $composableBuilder(column: $table.stoppedMs, builder: (column) => column);

  GeneratedColumn<double> get avgSpeedKmh => $composableBuilder(
    column: $table.avgSpeedKmh,
    builder: (column) => column,
  );

  GeneratedColumn<double> get movingAvgSpeedKmh => $composableBuilder(
    column: $table.movingAvgSpeedKmh,
    builder: (column) => column,
  );

  GeneratedColumn<double> get maxGpsSpeedKmh => $composableBuilder(
    column: $table.maxGpsSpeedKmh,
    builder: (column) => column,
  );

  GeneratedColumn<double> get maxObdSpeedKmh => $composableBuilder(
    column: $table.maxObdSpeedKmh,
    builder: (column) => column,
  );

  GeneratedColumn<int> get gapCount =>
      $composableBuilder(column: $table.gapCount, builder: (column) => column);

  GeneratedColumn<int> get locationCount => $composableBuilder(
    column: $table.locationCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get motionBatchCount => $composableBuilder(
    column: $table.motionBatchCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get obdSampleCount => $composableBuilder(
    column: $table.obdSampleCount,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get hasGps =>
      $composableBuilder(column: $table.hasGps, builder: (column) => column);

  GeneratedColumn<bool> get hasImu =>
      $composableBuilder(column: $table.hasImu, builder: (column) => column);

  GeneratedColumn<bool> get hasObd =>
      $composableBuilder(column: $table.hasObd, builder: (column) => column);

  GeneratedColumn<bool> get demo =>
      $composableBuilder(column: $table.demo, builder: (column) => column);

  GeneratedColumn<String> get error =>
      $composableBuilder(column: $table.error, builder: (column) => column);

  GeneratedColumn<int> get updatedAtUtcMs => $composableBuilder(
    column: $table.updatedAtUtcMs,
    builder: (column) => column,
  );

  $$VehiclesTableAnnotationComposer get vehicleId {
    final $$VehiclesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.vehicleId,
      referencedTable: $db.vehicles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VehiclesTableAnnotationComposer(
            $db: $db,
            $table: $db.vehicles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> locationSamplesRefs<T extends Object>(
    Expression<T> Function($$LocationSamplesTableAnnotationComposer a) f,
  ) {
    final $$LocationSamplesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.locationSamples,
      getReferencedColumn: (t) => t.tripId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LocationSamplesTableAnnotationComposer(
            $db: $db,
            $table: $db.locationSamples,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> motionBatchesRefs<T extends Object>(
    Expression<T> Function($$MotionBatchesTableAnnotationComposer a) f,
  ) {
    final $$MotionBatchesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.motionBatches,
      getReferencedColumn: (t) => t.tripId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MotionBatchesTableAnnotationComposer(
            $db: $db,
            $table: $db.motionBatches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> obdSamplesRefs<T extends Object>(
    Expression<T> Function($$ObdSamplesTableAnnotationComposer a) f,
  ) {
    final $$ObdSamplesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.obdSamples,
      getReferencedColumn: (t) => t.tripId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ObdSamplesTableAnnotationComposer(
            $db: $db,
            $table: $db.obdSamples,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TripsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TripsTable,
          Trip,
          $$TripsTableFilterComposer,
          $$TripsTableOrderingComposer,
          $$TripsTableAnnotationComposer,
          $$TripsTableCreateCompanionBuilder,
          $$TripsTableUpdateCompanionBuilder,
          (Trip, $$TripsTableReferences),
          Trip,
          PrefetchHooks Function({
            bool vehicleId,
            bool locationSamplesRefs,
            bool motionBatchesRefs,
            bool obdSamplesRefs,
          })
        > {
  $$TripsTableTableManager(_$AppDatabase db, $TripsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TripsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TripsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TripsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> vehicleId = const Value.absent(),
                Value<int> startedAtUtcMs = const Value.absent(),
                Value<int?> endedAtUtcMs = const Value.absent(),
                Value<int?> startMonoUs = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<double> distanceM = const Value.absent(),
                Value<int> movingMs = const Value.absent(),
                Value<int> stoppedMs = const Value.absent(),
                Value<double> avgSpeedKmh = const Value.absent(),
                Value<double> movingAvgSpeedKmh = const Value.absent(),
                Value<double> maxGpsSpeedKmh = const Value.absent(),
                Value<double> maxObdSpeedKmh = const Value.absent(),
                Value<int> gapCount = const Value.absent(),
                Value<int> locationCount = const Value.absent(),
                Value<int> motionBatchCount = const Value.absent(),
                Value<int> obdSampleCount = const Value.absent(),
                Value<bool> hasGps = const Value.absent(),
                Value<bool> hasImu = const Value.absent(),
                Value<bool> hasObd = const Value.absent(),
                Value<bool> demo = const Value.absent(),
                Value<String?> error = const Value.absent(),
                Value<int> updatedAtUtcMs = const Value.absent(),
              }) => TripsCompanion(
                id: id,
                vehicleId: vehicleId,
                startedAtUtcMs: startedAtUtcMs,
                endedAtUtcMs: endedAtUtcMs,
                startMonoUs: startMonoUs,
                status: status,
                distanceM: distanceM,
                movingMs: movingMs,
                stoppedMs: stoppedMs,
                avgSpeedKmh: avgSpeedKmh,
                movingAvgSpeedKmh: movingAvgSpeedKmh,
                maxGpsSpeedKmh: maxGpsSpeedKmh,
                maxObdSpeedKmh: maxObdSpeedKmh,
                gapCount: gapCount,
                locationCount: locationCount,
                motionBatchCount: motionBatchCount,
                obdSampleCount: obdSampleCount,
                hasGps: hasGps,
                hasImu: hasImu,
                hasObd: hasObd,
                demo: demo,
                error: error,
                updatedAtUtcMs: updatedAtUtcMs,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int vehicleId,
                required int startedAtUtcMs,
                Value<int?> endedAtUtcMs = const Value.absent(),
                Value<int?> startMonoUs = const Value.absent(),
                required String status,
                Value<double> distanceM = const Value.absent(),
                Value<int> movingMs = const Value.absent(),
                Value<int> stoppedMs = const Value.absent(),
                Value<double> avgSpeedKmh = const Value.absent(),
                Value<double> movingAvgSpeedKmh = const Value.absent(),
                Value<double> maxGpsSpeedKmh = const Value.absent(),
                Value<double> maxObdSpeedKmh = const Value.absent(),
                Value<int> gapCount = const Value.absent(),
                Value<int> locationCount = const Value.absent(),
                Value<int> motionBatchCount = const Value.absent(),
                Value<int> obdSampleCount = const Value.absent(),
                Value<bool> hasGps = const Value.absent(),
                Value<bool> hasImu = const Value.absent(),
                Value<bool> hasObd = const Value.absent(),
                Value<bool> demo = const Value.absent(),
                Value<String?> error = const Value.absent(),
                required int updatedAtUtcMs,
              }) => TripsCompanion.insert(
                id: id,
                vehicleId: vehicleId,
                startedAtUtcMs: startedAtUtcMs,
                endedAtUtcMs: endedAtUtcMs,
                startMonoUs: startMonoUs,
                status: status,
                distanceM: distanceM,
                movingMs: movingMs,
                stoppedMs: stoppedMs,
                avgSpeedKmh: avgSpeedKmh,
                movingAvgSpeedKmh: movingAvgSpeedKmh,
                maxGpsSpeedKmh: maxGpsSpeedKmh,
                maxObdSpeedKmh: maxObdSpeedKmh,
                gapCount: gapCount,
                locationCount: locationCount,
                motionBatchCount: motionBatchCount,
                obdSampleCount: obdSampleCount,
                hasGps: hasGps,
                hasImu: hasImu,
                hasObd: hasObd,
                demo: demo,
                error: error,
                updatedAtUtcMs: updatedAtUtcMs,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TripsTable, Trip>(table),
                  $$TripsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                vehicleId = false,
                locationSamplesRefs = false,
                motionBatchesRefs = false,
                obdSamplesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (locationSamplesRefs) db.locationSamples,
                    if (motionBatchesRefs) db.motionBatches,
                    if (obdSamplesRefs) db.obdSamples,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (vehicleId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.vehicleId,
                            referencedTable: $$TripsTableReferences
                                ._vehicleIdTable(db),
                            referencedColumn: $$TripsTableReferences
                                ._vehicleIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (locationSamplesRefs)
                        await $_getPrefetchedDataByColumns<
                          Trip,
                          $TripsTable,
                          LocationSample,
                          $LocationSamplesTable
                        >(
                          currentTable: table,
                          referencedTable: $$TripsTableReferences
                              ._locationSamplesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TripsTableReferences(
                                db,
                                table,
                                p0,
                              ).locationSamplesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'trip_id',
                          typedResults: items,
                        ),
                      if (motionBatchesRefs)
                        await $_getPrefetchedDataByColumns<
                          Trip,
                          $TripsTable,
                          MotionBatche,
                          $MotionBatchesTable
                        >(
                          currentTable: table,
                          referencedTable: $$TripsTableReferences
                              ._motionBatchesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TripsTableReferences(
                                db,
                                table,
                                p0,
                              ).motionBatchesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'trip_id',
                          typedResults: items,
                        ),
                      if (obdSamplesRefs)
                        await $_getPrefetchedDataByColumns<
                          Trip,
                          $TripsTable,
                          ObdSample,
                          $ObdSamplesTable
                        >(
                          currentTable: table,
                          referencedTable: $$TripsTableReferences
                              ._obdSamplesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TripsTableReferences(
                                db,
                                table,
                                p0,
                              ).obdSamplesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'trip_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$TripsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TripsTable,
      Trip,
      $$TripsTableFilterComposer,
      $$TripsTableOrderingComposer,
      $$TripsTableAnnotationComposer,
      $$TripsTableCreateCompanionBuilder,
      $$TripsTableUpdateCompanionBuilder,
      (Trip, $$TripsTableReferences),
      Trip,
      PrefetchHooks Function({
        bool vehicleId,
        bool locationSamplesRefs,
        bool motionBatchesRefs,
        bool obdSamplesRefs,
      })
    >;
typedef $$LocationSamplesTableCreateCompanionBuilder =
    LocationSamplesCompanion Function({
      Value<int> id,
      required int tripId,
      required int tsUtcMs,
      required int monoUs,
      required double lat,
      required double lon,
      required double accuracyM,
      Value<double?> altitudeM,
      Value<double?> altitudeAccuracyM,
      Value<double?> speedMps,
      Value<double?> speedAccuracyMps,
      Value<bool> speedFromGps,
      Value<double?> headingDeg,
      required bool accepted,
      Value<String?> rejectReason,
      Value<double> distanceDeltaM,
      Value<int> segment,
      required String source,
      Value<bool> demo,
    });
typedef $$LocationSamplesTableUpdateCompanionBuilder =
    LocationSamplesCompanion Function({
      Value<int> id,
      Value<int> tripId,
      Value<int> tsUtcMs,
      Value<int> monoUs,
      Value<double> lat,
      Value<double> lon,
      Value<double> accuracyM,
      Value<double?> altitudeM,
      Value<double?> altitudeAccuracyM,
      Value<double?> speedMps,
      Value<double?> speedAccuracyMps,
      Value<bool> speedFromGps,
      Value<double?> headingDeg,
      Value<bool> accepted,
      Value<String?> rejectReason,
      Value<double> distanceDeltaM,
      Value<int> segment,
      Value<String> source,
      Value<bool> demo,
    });

final class $$LocationSamplesTableReferences
    extends
        BaseReferences<_$AppDatabase, $LocationSamplesTable, LocationSample> {
  $$LocationSamplesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $TripsTable _tripIdTable(_$AppDatabase db) =>
      db.trips.createAlias('location_samples__trip_id__trips__id');

  $$TripsTableProcessedTableManager get tripId {
    final $_column = $_itemColumn<int>('trip_id')!;

    final manager = $$TripsTableTableManager(
      $_db,
      $_db.trips,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_tripIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$LocationSamplesTableFilterComposer
    extends Composer<_$AppDatabase, $LocationSamplesTable> {
  $$LocationSamplesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get tsUtcMs => $composableBuilder(
    column: $table.tsUtcMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get monoUs => $composableBuilder(
    column: $table.monoUs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get lat => $composableBuilder(
    column: $table.lat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get lon => $composableBuilder(
    column: $table.lon,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get accuracyM => $composableBuilder(
    column: $table.accuracyM,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get altitudeM => $composableBuilder(
    column: $table.altitudeM,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get altitudeAccuracyM => $composableBuilder(
    column: $table.altitudeAccuracyM,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get speedMps => $composableBuilder(
    column: $table.speedMps,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get speedAccuracyMps => $composableBuilder(
    column: $table.speedAccuracyMps,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get speedFromGps => $composableBuilder(
    column: $table.speedFromGps,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get headingDeg => $composableBuilder(
    column: $table.headingDeg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get accepted => $composableBuilder(
    column: $table.accepted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rejectReason => $composableBuilder(
    column: $table.rejectReason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get distanceDeltaM => $composableBuilder(
    column: $table.distanceDeltaM,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get segment => $composableBuilder(
    column: $table.segment,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get demo => $composableBuilder(
    column: $table.demo,
    builder: (column) => ColumnFilters(column),
  );

  $$TripsTableFilterComposer get tripId {
    final $$TripsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tripId,
      referencedTable: $db.trips,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TripsTableFilterComposer(
            $db: $db,
            $table: $db.trips,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LocationSamplesTableOrderingComposer
    extends Composer<_$AppDatabase, $LocationSamplesTable> {
  $$LocationSamplesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get tsUtcMs => $composableBuilder(
    column: $table.tsUtcMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get monoUs => $composableBuilder(
    column: $table.monoUs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get lat => $composableBuilder(
    column: $table.lat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get lon => $composableBuilder(
    column: $table.lon,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get accuracyM => $composableBuilder(
    column: $table.accuracyM,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get altitudeM => $composableBuilder(
    column: $table.altitudeM,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get altitudeAccuracyM => $composableBuilder(
    column: $table.altitudeAccuracyM,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get speedMps => $composableBuilder(
    column: $table.speedMps,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get speedAccuracyMps => $composableBuilder(
    column: $table.speedAccuracyMps,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get speedFromGps => $composableBuilder(
    column: $table.speedFromGps,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get headingDeg => $composableBuilder(
    column: $table.headingDeg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get accepted => $composableBuilder(
    column: $table.accepted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rejectReason => $composableBuilder(
    column: $table.rejectReason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get distanceDeltaM => $composableBuilder(
    column: $table.distanceDeltaM,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get segment => $composableBuilder(
    column: $table.segment,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get demo => $composableBuilder(
    column: $table.demo,
    builder: (column) => ColumnOrderings(column),
  );

  $$TripsTableOrderingComposer get tripId {
    final $$TripsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tripId,
      referencedTable: $db.trips,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TripsTableOrderingComposer(
            $db: $db,
            $table: $db.trips,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LocationSamplesTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocationSamplesTable> {
  $$LocationSamplesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get tsUtcMs =>
      $composableBuilder(column: $table.tsUtcMs, builder: (column) => column);

  GeneratedColumn<int> get monoUs =>
      $composableBuilder(column: $table.monoUs, builder: (column) => column);

  GeneratedColumn<double> get lat =>
      $composableBuilder(column: $table.lat, builder: (column) => column);

  GeneratedColumn<double> get lon =>
      $composableBuilder(column: $table.lon, builder: (column) => column);

  GeneratedColumn<double> get accuracyM =>
      $composableBuilder(column: $table.accuracyM, builder: (column) => column);

  GeneratedColumn<double> get altitudeM =>
      $composableBuilder(column: $table.altitudeM, builder: (column) => column);

  GeneratedColumn<double> get altitudeAccuracyM => $composableBuilder(
    column: $table.altitudeAccuracyM,
    builder: (column) => column,
  );

  GeneratedColumn<double> get speedMps =>
      $composableBuilder(column: $table.speedMps, builder: (column) => column);

  GeneratedColumn<double> get speedAccuracyMps => $composableBuilder(
    column: $table.speedAccuracyMps,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get speedFromGps => $composableBuilder(
    column: $table.speedFromGps,
    builder: (column) => column,
  );

  GeneratedColumn<double> get headingDeg => $composableBuilder(
    column: $table.headingDeg,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get accepted =>
      $composableBuilder(column: $table.accepted, builder: (column) => column);

  GeneratedColumn<String> get rejectReason => $composableBuilder(
    column: $table.rejectReason,
    builder: (column) => column,
  );

  GeneratedColumn<double> get distanceDeltaM => $composableBuilder(
    column: $table.distanceDeltaM,
    builder: (column) => column,
  );

  GeneratedColumn<int> get segment =>
      $composableBuilder(column: $table.segment, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<bool> get demo =>
      $composableBuilder(column: $table.demo, builder: (column) => column);

  $$TripsTableAnnotationComposer get tripId {
    final $$TripsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tripId,
      referencedTable: $db.trips,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TripsTableAnnotationComposer(
            $db: $db,
            $table: $db.trips,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LocationSamplesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocationSamplesTable,
          LocationSample,
          $$LocationSamplesTableFilterComposer,
          $$LocationSamplesTableOrderingComposer,
          $$LocationSamplesTableAnnotationComposer,
          $$LocationSamplesTableCreateCompanionBuilder,
          $$LocationSamplesTableUpdateCompanionBuilder,
          (LocationSample, $$LocationSamplesTableReferences),
          LocationSample,
          PrefetchHooks Function({bool tripId})
        > {
  $$LocationSamplesTableTableManager(
    _$AppDatabase db,
    $LocationSamplesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocationSamplesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocationSamplesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocationSamplesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> tripId = const Value.absent(),
                Value<int> tsUtcMs = const Value.absent(),
                Value<int> monoUs = const Value.absent(),
                Value<double> lat = const Value.absent(),
                Value<double> lon = const Value.absent(),
                Value<double> accuracyM = const Value.absent(),
                Value<double?> altitudeM = const Value.absent(),
                Value<double?> altitudeAccuracyM = const Value.absent(),
                Value<double?> speedMps = const Value.absent(),
                Value<double?> speedAccuracyMps = const Value.absent(),
                Value<bool> speedFromGps = const Value.absent(),
                Value<double?> headingDeg = const Value.absent(),
                Value<bool> accepted = const Value.absent(),
                Value<String?> rejectReason = const Value.absent(),
                Value<double> distanceDeltaM = const Value.absent(),
                Value<int> segment = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<bool> demo = const Value.absent(),
              }) => LocationSamplesCompanion(
                id: id,
                tripId: tripId,
                tsUtcMs: tsUtcMs,
                monoUs: monoUs,
                lat: lat,
                lon: lon,
                accuracyM: accuracyM,
                altitudeM: altitudeM,
                altitudeAccuracyM: altitudeAccuracyM,
                speedMps: speedMps,
                speedAccuracyMps: speedAccuracyMps,
                speedFromGps: speedFromGps,
                headingDeg: headingDeg,
                accepted: accepted,
                rejectReason: rejectReason,
                distanceDeltaM: distanceDeltaM,
                segment: segment,
                source: source,
                demo: demo,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int tripId,
                required int tsUtcMs,
                required int monoUs,
                required double lat,
                required double lon,
                required double accuracyM,
                Value<double?> altitudeM = const Value.absent(),
                Value<double?> altitudeAccuracyM = const Value.absent(),
                Value<double?> speedMps = const Value.absent(),
                Value<double?> speedAccuracyMps = const Value.absent(),
                Value<bool> speedFromGps = const Value.absent(),
                Value<double?> headingDeg = const Value.absent(),
                required bool accepted,
                Value<String?> rejectReason = const Value.absent(),
                Value<double> distanceDeltaM = const Value.absent(),
                Value<int> segment = const Value.absent(),
                required String source,
                Value<bool> demo = const Value.absent(),
              }) => LocationSamplesCompanion.insert(
                id: id,
                tripId: tripId,
                tsUtcMs: tsUtcMs,
                monoUs: monoUs,
                lat: lat,
                lon: lon,
                accuracyM: accuracyM,
                altitudeM: altitudeM,
                altitudeAccuracyM: altitudeAccuracyM,
                speedMps: speedMps,
                speedAccuracyMps: speedAccuracyMps,
                speedFromGps: speedFromGps,
                headingDeg: headingDeg,
                accepted: accepted,
                rejectReason: rejectReason,
                distanceDeltaM: distanceDeltaM,
                segment: segment,
                source: source,
                demo: demo,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LocationSamplesTable, LocationSample>(table),
                  $$LocationSamplesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({tripId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (tripId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.tripId,
                        referencedTable: $$LocationSamplesTableReferences
                            ._tripIdTable(db),
                        referencedColumn: $$LocationSamplesTableReferences
                            ._tripIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$LocationSamplesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocationSamplesTable,
      LocationSample,
      $$LocationSamplesTableFilterComposer,
      $$LocationSamplesTableOrderingComposer,
      $$LocationSamplesTableAnnotationComposer,
      $$LocationSamplesTableCreateCompanionBuilder,
      $$LocationSamplesTableUpdateCompanionBuilder,
      (LocationSample, $$LocationSamplesTableReferences),
      LocationSample,
      PrefetchHooks Function({bool tripId})
    >;
typedef $$MotionBatchesTableCreateCompanionBuilder =
    MotionBatchesCompanion Function({
      Value<int> id,
      required int tripId,
      required int startUtcMs,
      required int startMonoUs,
      required int durationMs,
      required int frameCount,
      required int nominalHz,
      required Uint8List packedData,
      Value<bool> hasAccel,
      Value<bool> hasLinear,
      Value<bool> hasGyro,
      Value<bool> hasPressure,
      Value<bool> calibrated,
      Value<double?> calibrationQuality,
      Value<double?> maxLongitudinalG,
      Value<double?> minLongitudinalG,
      Value<double?> maxLateralAbsG,
      Value<double?> maxMagnitudeG,
      required String source,
      Value<bool> demo,
    });
typedef $$MotionBatchesTableUpdateCompanionBuilder =
    MotionBatchesCompanion Function({
      Value<int> id,
      Value<int> tripId,
      Value<int> startUtcMs,
      Value<int> startMonoUs,
      Value<int> durationMs,
      Value<int> frameCount,
      Value<int> nominalHz,
      Value<Uint8List> packedData,
      Value<bool> hasAccel,
      Value<bool> hasLinear,
      Value<bool> hasGyro,
      Value<bool> hasPressure,
      Value<bool> calibrated,
      Value<double?> calibrationQuality,
      Value<double?> maxLongitudinalG,
      Value<double?> minLongitudinalG,
      Value<double?> maxLateralAbsG,
      Value<double?> maxMagnitudeG,
      Value<String> source,
      Value<bool> demo,
    });

final class $$MotionBatchesTableReferences
    extends BaseReferences<_$AppDatabase, $MotionBatchesTable, MotionBatche> {
  $$MotionBatchesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $TripsTable _tripIdTable(_$AppDatabase db) =>
      db.trips.createAlias('motion_batches__trip_id__trips__id');

  $$TripsTableProcessedTableManager get tripId {
    final $_column = $_itemColumn<int>('trip_id')!;

    final manager = $$TripsTableTableManager(
      $_db,
      $_db.trips,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_tripIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$MotionBatchesTableFilterComposer
    extends Composer<_$AppDatabase, $MotionBatchesTable> {
  $$MotionBatchesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startUtcMs => $composableBuilder(
    column: $table.startUtcMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startMonoUs => $composableBuilder(
    column: $table.startMonoUs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get frameCount => $composableBuilder(
    column: $table.frameCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get nominalHz => $composableBuilder(
    column: $table.nominalHz,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<Uint8List> get packedData => $composableBuilder(
    column: $table.packedData,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get hasAccel => $composableBuilder(
    column: $table.hasAccel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get hasLinear => $composableBuilder(
    column: $table.hasLinear,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get hasGyro => $composableBuilder(
    column: $table.hasGyro,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get hasPressure => $composableBuilder(
    column: $table.hasPressure,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get calibrated => $composableBuilder(
    column: $table.calibrated,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get calibrationQuality => $composableBuilder(
    column: $table.calibrationQuality,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get maxLongitudinalG => $composableBuilder(
    column: $table.maxLongitudinalG,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get minLongitudinalG => $composableBuilder(
    column: $table.minLongitudinalG,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get maxLateralAbsG => $composableBuilder(
    column: $table.maxLateralAbsG,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get maxMagnitudeG => $composableBuilder(
    column: $table.maxMagnitudeG,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get demo => $composableBuilder(
    column: $table.demo,
    builder: (column) => ColumnFilters(column),
  );

  $$TripsTableFilterComposer get tripId {
    final $$TripsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tripId,
      referencedTable: $db.trips,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TripsTableFilterComposer(
            $db: $db,
            $table: $db.trips,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MotionBatchesTableOrderingComposer
    extends Composer<_$AppDatabase, $MotionBatchesTable> {
  $$MotionBatchesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startUtcMs => $composableBuilder(
    column: $table.startUtcMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startMonoUs => $composableBuilder(
    column: $table.startMonoUs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get frameCount => $composableBuilder(
    column: $table.frameCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get nominalHz => $composableBuilder(
    column: $table.nominalHz,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get packedData => $composableBuilder(
    column: $table.packedData,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get hasAccel => $composableBuilder(
    column: $table.hasAccel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get hasLinear => $composableBuilder(
    column: $table.hasLinear,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get hasGyro => $composableBuilder(
    column: $table.hasGyro,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get hasPressure => $composableBuilder(
    column: $table.hasPressure,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get calibrated => $composableBuilder(
    column: $table.calibrated,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get calibrationQuality => $composableBuilder(
    column: $table.calibrationQuality,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get maxLongitudinalG => $composableBuilder(
    column: $table.maxLongitudinalG,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get minLongitudinalG => $composableBuilder(
    column: $table.minLongitudinalG,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get maxLateralAbsG => $composableBuilder(
    column: $table.maxLateralAbsG,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get maxMagnitudeG => $composableBuilder(
    column: $table.maxMagnitudeG,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get demo => $composableBuilder(
    column: $table.demo,
    builder: (column) => ColumnOrderings(column),
  );

  $$TripsTableOrderingComposer get tripId {
    final $$TripsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tripId,
      referencedTable: $db.trips,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TripsTableOrderingComposer(
            $db: $db,
            $table: $db.trips,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MotionBatchesTableAnnotationComposer
    extends Composer<_$AppDatabase, $MotionBatchesTable> {
  $$MotionBatchesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get startUtcMs => $composableBuilder(
    column: $table.startUtcMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get startMonoUs => $composableBuilder(
    column: $table.startMonoUs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get frameCount => $composableBuilder(
    column: $table.frameCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get nominalHz =>
      $composableBuilder(column: $table.nominalHz, builder: (column) => column);

  GeneratedColumn<Uint8List> get packedData => $composableBuilder(
    column: $table.packedData,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get hasAccel =>
      $composableBuilder(column: $table.hasAccel, builder: (column) => column);

  GeneratedColumn<bool> get hasLinear =>
      $composableBuilder(column: $table.hasLinear, builder: (column) => column);

  GeneratedColumn<bool> get hasGyro =>
      $composableBuilder(column: $table.hasGyro, builder: (column) => column);

  GeneratedColumn<bool> get hasPressure => $composableBuilder(
    column: $table.hasPressure,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get calibrated => $composableBuilder(
    column: $table.calibrated,
    builder: (column) => column,
  );

  GeneratedColumn<double> get calibrationQuality => $composableBuilder(
    column: $table.calibrationQuality,
    builder: (column) => column,
  );

  GeneratedColumn<double> get maxLongitudinalG => $composableBuilder(
    column: $table.maxLongitudinalG,
    builder: (column) => column,
  );

  GeneratedColumn<double> get minLongitudinalG => $composableBuilder(
    column: $table.minLongitudinalG,
    builder: (column) => column,
  );

  GeneratedColumn<double> get maxLateralAbsG => $composableBuilder(
    column: $table.maxLateralAbsG,
    builder: (column) => column,
  );

  GeneratedColumn<double> get maxMagnitudeG => $composableBuilder(
    column: $table.maxMagnitudeG,
    builder: (column) => column,
  );

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<bool> get demo =>
      $composableBuilder(column: $table.demo, builder: (column) => column);

  $$TripsTableAnnotationComposer get tripId {
    final $$TripsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tripId,
      referencedTable: $db.trips,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TripsTableAnnotationComposer(
            $db: $db,
            $table: $db.trips,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MotionBatchesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MotionBatchesTable,
          MotionBatche,
          $$MotionBatchesTableFilterComposer,
          $$MotionBatchesTableOrderingComposer,
          $$MotionBatchesTableAnnotationComposer,
          $$MotionBatchesTableCreateCompanionBuilder,
          $$MotionBatchesTableUpdateCompanionBuilder,
          (MotionBatche, $$MotionBatchesTableReferences),
          MotionBatche,
          PrefetchHooks Function({bool tripId})
        > {
  $$MotionBatchesTableTableManager(_$AppDatabase db, $MotionBatchesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MotionBatchesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MotionBatchesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MotionBatchesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> tripId = const Value.absent(),
                Value<int> startUtcMs = const Value.absent(),
                Value<int> startMonoUs = const Value.absent(),
                Value<int> durationMs = const Value.absent(),
                Value<int> frameCount = const Value.absent(),
                Value<int> nominalHz = const Value.absent(),
                Value<Uint8List> packedData = const Value.absent(),
                Value<bool> hasAccel = const Value.absent(),
                Value<bool> hasLinear = const Value.absent(),
                Value<bool> hasGyro = const Value.absent(),
                Value<bool> hasPressure = const Value.absent(),
                Value<bool> calibrated = const Value.absent(),
                Value<double?> calibrationQuality = const Value.absent(),
                Value<double?> maxLongitudinalG = const Value.absent(),
                Value<double?> minLongitudinalG = const Value.absent(),
                Value<double?> maxLateralAbsG = const Value.absent(),
                Value<double?> maxMagnitudeG = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<bool> demo = const Value.absent(),
              }) => MotionBatchesCompanion(
                id: id,
                tripId: tripId,
                startUtcMs: startUtcMs,
                startMonoUs: startMonoUs,
                durationMs: durationMs,
                frameCount: frameCount,
                nominalHz: nominalHz,
                packedData: packedData,
                hasAccel: hasAccel,
                hasLinear: hasLinear,
                hasGyro: hasGyro,
                hasPressure: hasPressure,
                calibrated: calibrated,
                calibrationQuality: calibrationQuality,
                maxLongitudinalG: maxLongitudinalG,
                minLongitudinalG: minLongitudinalG,
                maxLateralAbsG: maxLateralAbsG,
                maxMagnitudeG: maxMagnitudeG,
                source: source,
                demo: demo,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int tripId,
                required int startUtcMs,
                required int startMonoUs,
                required int durationMs,
                required int frameCount,
                required int nominalHz,
                required Uint8List packedData,
                Value<bool> hasAccel = const Value.absent(),
                Value<bool> hasLinear = const Value.absent(),
                Value<bool> hasGyro = const Value.absent(),
                Value<bool> hasPressure = const Value.absent(),
                Value<bool> calibrated = const Value.absent(),
                Value<double?> calibrationQuality = const Value.absent(),
                Value<double?> maxLongitudinalG = const Value.absent(),
                Value<double?> minLongitudinalG = const Value.absent(),
                Value<double?> maxLateralAbsG = const Value.absent(),
                Value<double?> maxMagnitudeG = const Value.absent(),
                required String source,
                Value<bool> demo = const Value.absent(),
              }) => MotionBatchesCompanion.insert(
                id: id,
                tripId: tripId,
                startUtcMs: startUtcMs,
                startMonoUs: startMonoUs,
                durationMs: durationMs,
                frameCount: frameCount,
                nominalHz: nominalHz,
                packedData: packedData,
                hasAccel: hasAccel,
                hasLinear: hasLinear,
                hasGyro: hasGyro,
                hasPressure: hasPressure,
                calibrated: calibrated,
                calibrationQuality: calibrationQuality,
                maxLongitudinalG: maxLongitudinalG,
                minLongitudinalG: minLongitudinalG,
                maxLateralAbsG: maxLateralAbsG,
                maxMagnitudeG: maxMagnitudeG,
                source: source,
                demo: demo,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MotionBatchesTable, MotionBatche>(table),
                  $$MotionBatchesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({tripId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (tripId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.tripId,
                        referencedTable: $$MotionBatchesTableReferences
                            ._tripIdTable(db),
                        referencedColumn: $$MotionBatchesTableReferences
                            ._tripIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$MotionBatchesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MotionBatchesTable,
      MotionBatche,
      $$MotionBatchesTableFilterComposer,
      $$MotionBatchesTableOrderingComposer,
      $$MotionBatchesTableAnnotationComposer,
      $$MotionBatchesTableCreateCompanionBuilder,
      $$MotionBatchesTableUpdateCompanionBuilder,
      (MotionBatche, $$MotionBatchesTableReferences),
      MotionBatche,
      PrefetchHooks Function({bool tripId})
    >;
typedef $$ObdSamplesTableCreateCompanionBuilder = ObdSamplesCompanion Function({
  Value<int> id,
  required int tripId,
  required int tsUtcMs,
  required int monoUs,
  required String pid,
  required String name,
  required double value,
  required String unit,
  required String quality,
  required String source,
  Value<String?> rawHex,
  Value<bool> demo,
});
typedef $$ObdSamplesTableUpdateCompanionBuilder = ObdSamplesCompanion Function({
  Value<int> id,
  Value<int> tripId,
  Value<int> tsUtcMs,
  Value<int> monoUs,
  Value<String> pid,
  Value<String> name,
  Value<double> value,
  Value<String> unit,
  Value<String> quality,
  Value<String> source,
  Value<String?> rawHex,
  Value<bool> demo,
});

final class $$ObdSamplesTableReferences
    extends BaseReferences<_$AppDatabase, $ObdSamplesTable, ObdSample> {
  $$ObdSamplesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $TripsTable _tripIdTable(_$AppDatabase db) =>
      db.trips.createAlias('obd_samples__trip_id__trips__id');

  $$TripsTableProcessedTableManager get tripId {
    final $_column = $_itemColumn<int>('trip_id')!;

    final manager = $$TripsTableTableManager(
      $_db,
      $_db.trips,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_tripIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ObdSamplesTableFilterComposer
    extends Composer<_$AppDatabase, $ObdSamplesTable> {
  $$ObdSamplesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get tsUtcMs => $composableBuilder(
    column: $table.tsUtcMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get monoUs => $composableBuilder(
    column: $table.monoUs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pid => $composableBuilder(
    column: $table.pid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get quality => $composableBuilder(
    column: $table.quality,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rawHex => $composableBuilder(
    column: $table.rawHex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get demo => $composableBuilder(
    column: $table.demo,
    builder: (column) => ColumnFilters(column),
  );

  $$TripsTableFilterComposer get tripId {
    final $$TripsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tripId,
      referencedTable: $db.trips,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TripsTableFilterComposer(
            $db: $db,
            $table: $db.trips,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ObdSamplesTableOrderingComposer
    extends Composer<_$AppDatabase, $ObdSamplesTable> {
  $$ObdSamplesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get tsUtcMs => $composableBuilder(
    column: $table.tsUtcMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get monoUs => $composableBuilder(
    column: $table.monoUs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pid => $composableBuilder(
    column: $table.pid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get quality => $composableBuilder(
    column: $table.quality,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rawHex => $composableBuilder(
    column: $table.rawHex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get demo => $composableBuilder(
    column: $table.demo,
    builder: (column) => ColumnOrderings(column),
  );

  $$TripsTableOrderingComposer get tripId {
    final $$TripsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tripId,
      referencedTable: $db.trips,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TripsTableOrderingComposer(
            $db: $db,
            $table: $db.trips,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ObdSamplesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ObdSamplesTable> {
  $$ObdSamplesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get tsUtcMs =>
      $composableBuilder(column: $table.tsUtcMs, builder: (column) => column);

  GeneratedColumn<int> get monoUs =>
      $composableBuilder(column: $table.monoUs, builder: (column) => column);

  GeneratedColumn<String> get pid =>
      $composableBuilder(column: $table.pid, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<double> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);

  GeneratedColumn<String> get unit =>
      $composableBuilder(column: $table.unit, builder: (column) => column);

  GeneratedColumn<String> get quality =>
      $composableBuilder(column: $table.quality, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get rawHex =>
      $composableBuilder(column: $table.rawHex, builder: (column) => column);

  GeneratedColumn<bool> get demo =>
      $composableBuilder(column: $table.demo, builder: (column) => column);

  $$TripsTableAnnotationComposer get tripId {
    final $$TripsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tripId,
      referencedTable: $db.trips,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TripsTableAnnotationComposer(
            $db: $db,
            $table: $db.trips,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ObdSamplesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ObdSamplesTable,
          ObdSample,
          $$ObdSamplesTableFilterComposer,
          $$ObdSamplesTableOrderingComposer,
          $$ObdSamplesTableAnnotationComposer,
          $$ObdSamplesTableCreateCompanionBuilder,
          $$ObdSamplesTableUpdateCompanionBuilder,
          (ObdSample, $$ObdSamplesTableReferences),
          ObdSample,
          PrefetchHooks Function({bool tripId})
        > {
  $$ObdSamplesTableTableManager(_$AppDatabase db, $ObdSamplesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ObdSamplesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ObdSamplesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ObdSamplesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> tripId = const Value.absent(),
                Value<int> tsUtcMs = const Value.absent(),
                Value<int> monoUs = const Value.absent(),
                Value<String> pid = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<double> value = const Value.absent(),
                Value<String> unit = const Value.absent(),
                Value<String> quality = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<String?> rawHex = const Value.absent(),
                Value<bool> demo = const Value.absent(),
              }) => ObdSamplesCompanion(
                id: id,
                tripId: tripId,
                tsUtcMs: tsUtcMs,
                monoUs: monoUs,
                pid: pid,
                name: name,
                value: value,
                unit: unit,
                quality: quality,
                source: source,
                rawHex: rawHex,
                demo: demo,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int tripId,
                required int tsUtcMs,
                required int monoUs,
                required String pid,
                required String name,
                required double value,
                required String unit,
                required String quality,
                required String source,
                Value<String?> rawHex = const Value.absent(),
                Value<bool> demo = const Value.absent(),
              }) => ObdSamplesCompanion.insert(
                id: id,
                tripId: tripId,
                tsUtcMs: tsUtcMs,
                monoUs: monoUs,
                pid: pid,
                name: name,
                value: value,
                unit: unit,
                quality: quality,
                source: source,
                rawHex: rawHex,
                demo: demo,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ObdSamplesTable, ObdSample>(table),
                  $$ObdSamplesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({tripId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (tripId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.tripId,
                        referencedTable: $$ObdSamplesTableReferences
                            ._tripIdTable(db),
                        referencedColumn: $$ObdSamplesTableReferences
                            ._tripIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ObdSamplesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ObdSamplesTable,
      ObdSample,
      $$ObdSamplesTableFilterComposer,
      $$ObdSamplesTableOrderingComposer,
      $$ObdSamplesTableAnnotationComposer,
      $$ObdSamplesTableCreateCompanionBuilder,
      $$ObdSamplesTableUpdateCompanionBuilder,
      (ObdSample, $$ObdSamplesTableReferences),
      ObdSample,
      PrefetchHooks Function({bool tripId})
    >;
typedef $$DiagnosticEventsTableCreateCompanionBuilder =
    DiagnosticEventsCompanion Function({
      Value<int> id,
      required int vehicleId,
      Value<int?> tripId,
      required String kind,
      required String title,
      Value<String?> description,
      required String severity,
      Value<String?> code,
      required String source,
      Value<String?> snapshotJson,
      Value<bool> demo,
      required int tsUtcMs,
    });
typedef $$DiagnosticEventsTableUpdateCompanionBuilder =
    DiagnosticEventsCompanion Function({
      Value<int> id,
      Value<int> vehicleId,
      Value<int?> tripId,
      Value<String> kind,
      Value<String> title,
      Value<String?> description,
      Value<String> severity,
      Value<String?> code,
      Value<String> source,
      Value<String?> snapshotJson,
      Value<bool> demo,
      Value<int> tsUtcMs,
    });

final class $$DiagnosticEventsTableReferences
    extends
        BaseReferences<_$AppDatabase, $DiagnosticEventsTable, DiagnosticEvent> {
  $$DiagnosticEventsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $VehiclesTable _vehicleIdTable(_$AppDatabase db) =>
      db.vehicles.createAlias('diagnostic_events__vehicle_id__vehicles__id');

  $$VehiclesTableProcessedTableManager get vehicleId {
    final $_column = $_itemColumn<int>('vehicle_id')!;

    final manager = $$VehiclesTableTableManager(
      $_db,
      $_db.vehicles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_vehicleIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$DiagnosticEventsTableFilterComposer
    extends Composer<_$AppDatabase, $DiagnosticEventsTable> {
  $$DiagnosticEventsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get tripId => $composableBuilder(
    column: $table.tripId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get severity => $composableBuilder(
    column: $table.severity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get snapshotJson => $composableBuilder(
    column: $table.snapshotJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get demo => $composableBuilder(
    column: $table.demo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get tsUtcMs => $composableBuilder(
    column: $table.tsUtcMs,
    builder: (column) => ColumnFilters(column),
  );

  $$VehiclesTableFilterComposer get vehicleId {
    final $$VehiclesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.vehicleId,
      referencedTable: $db.vehicles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VehiclesTableFilterComposer(
            $db: $db,
            $table: $db.vehicles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DiagnosticEventsTableOrderingComposer
    extends Composer<_$AppDatabase, $DiagnosticEventsTable> {
  $$DiagnosticEventsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get tripId => $composableBuilder(
    column: $table.tripId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get severity => $composableBuilder(
    column: $table.severity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get snapshotJson => $composableBuilder(
    column: $table.snapshotJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get demo => $composableBuilder(
    column: $table.demo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get tsUtcMs => $composableBuilder(
    column: $table.tsUtcMs,
    builder: (column) => ColumnOrderings(column),
  );

  $$VehiclesTableOrderingComposer get vehicleId {
    final $$VehiclesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.vehicleId,
      referencedTable: $db.vehicles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VehiclesTableOrderingComposer(
            $db: $db,
            $table: $db.vehicles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DiagnosticEventsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DiagnosticEventsTable> {
  $$DiagnosticEventsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get tripId =>
      $composableBuilder(column: $table.tripId, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get severity =>
      $composableBuilder(column: $table.severity, builder: (column) => column);

  GeneratedColumn<String> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get snapshotJson => $composableBuilder(
    column: $table.snapshotJson,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get demo =>
      $composableBuilder(column: $table.demo, builder: (column) => column);

  GeneratedColumn<int> get tsUtcMs =>
      $composableBuilder(column: $table.tsUtcMs, builder: (column) => column);

  $$VehiclesTableAnnotationComposer get vehicleId {
    final $$VehiclesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.vehicleId,
      referencedTable: $db.vehicles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VehiclesTableAnnotationComposer(
            $db: $db,
            $table: $db.vehicles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DiagnosticEventsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DiagnosticEventsTable,
          DiagnosticEvent,
          $$DiagnosticEventsTableFilterComposer,
          $$DiagnosticEventsTableOrderingComposer,
          $$DiagnosticEventsTableAnnotationComposer,
          $$DiagnosticEventsTableCreateCompanionBuilder,
          $$DiagnosticEventsTableUpdateCompanionBuilder,
          (DiagnosticEvent, $$DiagnosticEventsTableReferences),
          DiagnosticEvent,
          PrefetchHooks Function({bool vehicleId})
        > {
  $$DiagnosticEventsTableTableManager(
    _$AppDatabase db,
    $DiagnosticEventsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DiagnosticEventsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DiagnosticEventsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DiagnosticEventsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> vehicleId = const Value.absent(),
                Value<int?> tripId = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<String> severity = const Value.absent(),
                Value<String?> code = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<String?> snapshotJson = const Value.absent(),
                Value<bool> demo = const Value.absent(),
                Value<int> tsUtcMs = const Value.absent(),
              }) => DiagnosticEventsCompanion(
                id: id,
                vehicleId: vehicleId,
                tripId: tripId,
                kind: kind,
                title: title,
                description: description,
                severity: severity,
                code: code,
                source: source,
                snapshotJson: snapshotJson,
                demo: demo,
                tsUtcMs: tsUtcMs,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int vehicleId,
                Value<int?> tripId = const Value.absent(),
                required String kind,
                required String title,
                Value<String?> description = const Value.absent(),
                required String severity,
                Value<String?> code = const Value.absent(),
                required String source,
                Value<String?> snapshotJson = const Value.absent(),
                Value<bool> demo = const Value.absent(),
                required int tsUtcMs,
              }) => DiagnosticEventsCompanion.insert(
                id: id,
                vehicleId: vehicleId,
                tripId: tripId,
                kind: kind,
                title: title,
                description: description,
                severity: severity,
                code: code,
                source: source,
                snapshotJson: snapshotJson,
                demo: demo,
                tsUtcMs: tsUtcMs,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DiagnosticEventsTable, DiagnosticEvent>(table),
                  $$DiagnosticEventsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({vehicleId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (vehicleId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.vehicleId,
                        referencedTable: $$DiagnosticEventsTableReferences
                            ._vehicleIdTable(db),
                        referencedColumn: $$DiagnosticEventsTableReferences
                            ._vehicleIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$DiagnosticEventsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DiagnosticEventsTable,
      DiagnosticEvent,
      $$DiagnosticEventsTableFilterComposer,
      $$DiagnosticEventsTableOrderingComposer,
      $$DiagnosticEventsTableAnnotationComposer,
      $$DiagnosticEventsTableCreateCompanionBuilder,
      $$DiagnosticEventsTableUpdateCompanionBuilder,
      (DiagnosticEvent, $$DiagnosticEventsTableReferences),
      DiagnosticEvent,
      PrefetchHooks Function({bool vehicleId})
    >;
typedef $$ParkingLocationsTableCreateCompanionBuilder =
    ParkingLocationsCompanion Function({
      Value<int> id,
      required int vehicleId,
      required double lat,
      required double lon,
      required double accuracyM,
      required int capturedAtUtcMs,
      required String source,
      Value<String?> note,
      Value<bool> demo,
      required int createdAtUtcMs,
    });
typedef $$ParkingLocationsTableUpdateCompanionBuilder =
    ParkingLocationsCompanion Function({
      Value<int> id,
      Value<int> vehicleId,
      Value<double> lat,
      Value<double> lon,
      Value<double> accuracyM,
      Value<int> capturedAtUtcMs,
      Value<String> source,
      Value<String?> note,
      Value<bool> demo,
      Value<int> createdAtUtcMs,
    });

final class $$ParkingLocationsTableReferences
    extends
        BaseReferences<_$AppDatabase, $ParkingLocationsTable, ParkingLocation> {
  $$ParkingLocationsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $VehiclesTable _vehicleIdTable(_$AppDatabase db) =>
      db.vehicles.createAlias('parking_locations__vehicle_id__vehicles__id');

  $$VehiclesTableProcessedTableManager get vehicleId {
    final $_column = $_itemColumn<int>('vehicle_id')!;

    final manager = $$VehiclesTableTableManager(
      $_db,
      $_db.vehicles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_vehicleIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ParkingLocationsTableFilterComposer
    extends Composer<_$AppDatabase, $ParkingLocationsTable> {
  $$ParkingLocationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get lat => $composableBuilder(
    column: $table.lat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get lon => $composableBuilder(
    column: $table.lon,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get accuracyM => $composableBuilder(
    column: $table.accuracyM,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get capturedAtUtcMs => $composableBuilder(
    column: $table.capturedAtUtcMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get demo => $composableBuilder(
    column: $table.demo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtUtcMs => $composableBuilder(
    column: $table.createdAtUtcMs,
    builder: (column) => ColumnFilters(column),
  );

  $$VehiclesTableFilterComposer get vehicleId {
    final $$VehiclesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.vehicleId,
      referencedTable: $db.vehicles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VehiclesTableFilterComposer(
            $db: $db,
            $table: $db.vehicles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ParkingLocationsTableOrderingComposer
    extends Composer<_$AppDatabase, $ParkingLocationsTable> {
  $$ParkingLocationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get lat => $composableBuilder(
    column: $table.lat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get lon => $composableBuilder(
    column: $table.lon,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get accuracyM => $composableBuilder(
    column: $table.accuracyM,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get capturedAtUtcMs => $composableBuilder(
    column: $table.capturedAtUtcMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get demo => $composableBuilder(
    column: $table.demo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtUtcMs => $composableBuilder(
    column: $table.createdAtUtcMs,
    builder: (column) => ColumnOrderings(column),
  );

  $$VehiclesTableOrderingComposer get vehicleId {
    final $$VehiclesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.vehicleId,
      referencedTable: $db.vehicles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VehiclesTableOrderingComposer(
            $db: $db,
            $table: $db.vehicles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ParkingLocationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ParkingLocationsTable> {
  $$ParkingLocationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<double> get lat =>
      $composableBuilder(column: $table.lat, builder: (column) => column);

  GeneratedColumn<double> get lon =>
      $composableBuilder(column: $table.lon, builder: (column) => column);

  GeneratedColumn<double> get accuracyM =>
      $composableBuilder(column: $table.accuracyM, builder: (column) => column);

  GeneratedColumn<int> get capturedAtUtcMs => $composableBuilder(
    column: $table.capturedAtUtcMs,
    builder: (column) => column,
  );

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<bool> get demo =>
      $composableBuilder(column: $table.demo, builder: (column) => column);

  GeneratedColumn<int> get createdAtUtcMs => $composableBuilder(
    column: $table.createdAtUtcMs,
    builder: (column) => column,
  );

  $$VehiclesTableAnnotationComposer get vehicleId {
    final $$VehiclesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.vehicleId,
      referencedTable: $db.vehicles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VehiclesTableAnnotationComposer(
            $db: $db,
            $table: $db.vehicles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ParkingLocationsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ParkingLocationsTable,
          ParkingLocation,
          $$ParkingLocationsTableFilterComposer,
          $$ParkingLocationsTableOrderingComposer,
          $$ParkingLocationsTableAnnotationComposer,
          $$ParkingLocationsTableCreateCompanionBuilder,
          $$ParkingLocationsTableUpdateCompanionBuilder,
          (ParkingLocation, $$ParkingLocationsTableReferences),
          ParkingLocation,
          PrefetchHooks Function({bool vehicleId})
        > {
  $$ParkingLocationsTableTableManager(
    _$AppDatabase db,
    $ParkingLocationsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ParkingLocationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ParkingLocationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ParkingLocationsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> vehicleId = const Value.absent(),
                Value<double> lat = const Value.absent(),
                Value<double> lon = const Value.absent(),
                Value<double> accuracyM = const Value.absent(),
                Value<int> capturedAtUtcMs = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<bool> demo = const Value.absent(),
                Value<int> createdAtUtcMs = const Value.absent(),
              }) => ParkingLocationsCompanion(
                id: id,
                vehicleId: vehicleId,
                lat: lat,
                lon: lon,
                accuracyM: accuracyM,
                capturedAtUtcMs: capturedAtUtcMs,
                source: source,
                note: note,
                demo: demo,
                createdAtUtcMs: createdAtUtcMs,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int vehicleId,
                required double lat,
                required double lon,
                required double accuracyM,
                required int capturedAtUtcMs,
                required String source,
                Value<String?> note = const Value.absent(),
                Value<bool> demo = const Value.absent(),
                required int createdAtUtcMs,
              }) => ParkingLocationsCompanion.insert(
                id: id,
                vehicleId: vehicleId,
                lat: lat,
                lon: lon,
                accuracyM: accuracyM,
                capturedAtUtcMs: capturedAtUtcMs,
                source: source,
                note: note,
                demo: demo,
                createdAtUtcMs: createdAtUtcMs,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ParkingLocationsTable, ParkingLocation>(table),
                  $$ParkingLocationsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({vehicleId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (vehicleId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.vehicleId,
                        referencedTable: $$ParkingLocationsTableReferences
                            ._vehicleIdTable(db),
                        referencedColumn: $$ParkingLocationsTableReferences
                            ._vehicleIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ParkingLocationsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ParkingLocationsTable,
      ParkingLocation,
      $$ParkingLocationsTableFilterComposer,
      $$ParkingLocationsTableOrderingComposer,
      $$ParkingLocationsTableAnnotationComposer,
      $$ParkingLocationsTableCreateCompanionBuilder,
      $$ParkingLocationsTableUpdateCompanionBuilder,
      (ParkingLocation, $$ParkingLocationsTableReferences),
      ParkingLocation,
      PrefetchHooks Function({bool vehicleId})
    >;
typedef $$AttachmentsTableCreateCompanionBuilder =
    AttachmentsCompanion Function({
      Value<int> id,
      required String ownerType,
      required int ownerId,
      required String kind,
      required String filePath,
      Value<String?> mimeType,
      required int createdAtUtcMs,
    });
typedef $$AttachmentsTableUpdateCompanionBuilder =
    AttachmentsCompanion Function({
      Value<int> id,
      Value<String> ownerType,
      Value<int> ownerId,
      Value<String> kind,
      Value<String> filePath,
      Value<String?> mimeType,
      Value<int> createdAtUtcMs,
    });

class $$AttachmentsTableFilterComposer
    extends Composer<_$AppDatabase, $AttachmentsTable> {
  $$AttachmentsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ownerType => $composableBuilder(
    column: $table.ownerType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ownerId => $composableBuilder(
    column: $table.ownerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get filePath => $composableBuilder(
    column: $table.filePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mimeType => $composableBuilder(
    column: $table.mimeType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtUtcMs => $composableBuilder(
    column: $table.createdAtUtcMs,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AttachmentsTableOrderingComposer
    extends Composer<_$AppDatabase, $AttachmentsTable> {
  $$AttachmentsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ownerType => $composableBuilder(
    column: $table.ownerType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ownerId => $composableBuilder(
    column: $table.ownerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get filePath => $composableBuilder(
    column: $table.filePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mimeType => $composableBuilder(
    column: $table.mimeType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtUtcMs => $composableBuilder(
    column: $table.createdAtUtcMs,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AttachmentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AttachmentsTable> {
  $$AttachmentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get ownerType =>
      $composableBuilder(column: $table.ownerType, builder: (column) => column);

  GeneratedColumn<int> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get filePath =>
      $composableBuilder(column: $table.filePath, builder: (column) => column);

  GeneratedColumn<String> get mimeType =>
      $composableBuilder(column: $table.mimeType, builder: (column) => column);

  GeneratedColumn<int> get createdAtUtcMs => $composableBuilder(
    column: $table.createdAtUtcMs,
    builder: (column) => column,
  );
}

class $$AttachmentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AttachmentsTable,
          Attachment,
          $$AttachmentsTableFilterComposer,
          $$AttachmentsTableOrderingComposer,
          $$AttachmentsTableAnnotationComposer,
          $$AttachmentsTableCreateCompanionBuilder,
          $$AttachmentsTableUpdateCompanionBuilder,
          (
            Attachment,
            BaseReferences<_$AppDatabase, $AttachmentsTable, Attachment>,
          ),
          Attachment,
          PrefetchHooks Function()
        > {
  $$AttachmentsTableTableManager(_$AppDatabase db, $AttachmentsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AttachmentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AttachmentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AttachmentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> ownerType = const Value.absent(),
                Value<int> ownerId = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> filePath = const Value.absent(),
                Value<String?> mimeType = const Value.absent(),
                Value<int> createdAtUtcMs = const Value.absent(),
              }) => AttachmentsCompanion(
                id: id,
                ownerType: ownerType,
                ownerId: ownerId,
                kind: kind,
                filePath: filePath,
                mimeType: mimeType,
                createdAtUtcMs: createdAtUtcMs,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String ownerType,
                required int ownerId,
                required String kind,
                required String filePath,
                Value<String?> mimeType = const Value.absent(),
                required int createdAtUtcMs,
              }) => AttachmentsCompanion.insert(
                id: id,
                ownerType: ownerType,
                ownerId: ownerId,
                kind: kind,
                filePath: filePath,
                mimeType: mimeType,
                createdAtUtcMs: createdAtUtcMs,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AttachmentsTable, Attachment>(table),
                  BaseReferences<_$AppDatabase, $AttachmentsTable, Attachment>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AttachmentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AttachmentsTable,
      Attachment,
      $$AttachmentsTableFilterComposer,
      $$AttachmentsTableOrderingComposer,
      $$AttachmentsTableAnnotationComposer,
      $$AttachmentsTableCreateCompanionBuilder,
      $$AttachmentsTableUpdateCompanionBuilder,
      (
        Attachment,
        BaseReferences<_$AppDatabase, $AttachmentsTable, Attachment>,
      ),
      Attachment,
      PrefetchHooks Function()
    >;
typedef $$AppSettingsTableCreateCompanionBuilder =
    AppSettingsCompanion Function({
      required String key,
      required String value,
      Value<int> rowid,
    });
typedef $$AppSettingsTableUpdateCompanionBuilder =
    AppSettingsCompanion Function({
      Value<String> key,
      Value<String> value,
      Value<int> rowid,
    });

class $$AppSettingsTableFilterComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AppSettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppSettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$AppSettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppSettingsTable,
          AppSetting,
          $$AppSettingsTableFilterComposer,
          $$AppSettingsTableOrderingComposer,
          $$AppSettingsTableAnnotationComposer,
          $$AppSettingsTableCreateCompanionBuilder,
          $$AppSettingsTableUpdateCompanionBuilder,
          (
            AppSetting,
            BaseReferences<_$AppDatabase, $AppSettingsTable, AppSetting>,
          ),
          AppSetting,
          PrefetchHooks Function()
        > {
  $$AppSettingsTableTableManager(_$AppDatabase db, $AppSettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppSettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppSettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppSettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => AppSettingsCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                Value<int> rowid = const Value.absent(),
              }) => AppSettingsCompanion.insert(
                key: key,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AppSettingsTable, AppSetting>(table),
                  BaseReferences<_$AppDatabase, $AppSettingsTable, AppSetting>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AppSettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppSettingsTable,
      AppSetting,
      $$AppSettingsTableFilterComposer,
      $$AppSettingsTableOrderingComposer,
      $$AppSettingsTableAnnotationComposer,
      $$AppSettingsTableCreateCompanionBuilder,
      $$AppSettingsTableUpdateCompanionBuilder,
      (
        AppSetting,
        BaseReferences<_$AppDatabase, $AppSettingsTable, AppSetting>,
      ),
      AppSetting,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$VehiclesTableTableManager get vehicles =>
      $$VehiclesTableTableManager(_db, _db.vehicles);
  $$VehicleComponentsTableTableManager get vehicleComponents =>
      $$VehicleComponentsTableTableManager(_db, _db.vehicleComponents);
  $$OdometerRecordsTableTableManager get odometerRecords =>
      $$OdometerRecordsTableTableManager(_db, _db.odometerRecords);
  $$AdapterProfilesTableTableManager get adapterProfiles =>
      $$AdapterProfilesTableTableManager(_db, _db.adapterProfiles);
  $$ConnectionSessionsTableTableManager get connectionSessions =>
      $$ConnectionSessionsTableTableManager(_db, _db.connectionSessions);
  $$TripsTableTableManager get trips =>
      $$TripsTableTableManager(_db, _db.trips);
  $$LocationSamplesTableTableManager get locationSamples =>
      $$LocationSamplesTableTableManager(_db, _db.locationSamples);
  $$MotionBatchesTableTableManager get motionBatches =>
      $$MotionBatchesTableTableManager(_db, _db.motionBatches);
  $$ObdSamplesTableTableManager get obdSamples =>
      $$ObdSamplesTableTableManager(_db, _db.obdSamples);
  $$DiagnosticEventsTableTableManager get diagnosticEvents =>
      $$DiagnosticEventsTableTableManager(_db, _db.diagnosticEvents);
  $$ParkingLocationsTableTableManager get parkingLocations =>
      $$ParkingLocationsTableTableManager(_db, _db.parkingLocations);
  $$AttachmentsTableTableManager get attachments =>
      $$AttachmentsTableTableManager(_db, _db.attachments);
  $$AppSettingsTableTableManager get appSettings =>
      $$AppSettingsTableTableManager(_db, _db.appSettings);
}
