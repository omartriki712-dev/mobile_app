// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $CategoryTableTable extends CategoryTable
    with TableInfo<$CategoryTableTable, CategoryTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CategoryTableTable(this.attachedDatabase, [this._alias]);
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
  @override
  List<GeneratedColumn> get $columns => [id, name];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'categories';
  @override
  VerificationContext validateIntegrity(
    Insertable<CategoryTableData> instance, {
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
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CategoryTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CategoryTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
    );
  }

  @override
  $CategoryTableTable createAlias(String alias) {
    return $CategoryTableTable(attachedDatabase, alias);
  }
}

class CategoryTableData extends DataClass
    implements Insertable<CategoryTableData> {
  final int id;
  final String name;
  const CategoryTableData({required this.id, required this.name});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    return map;
  }

  CategoryTableCompanion toCompanion(bool nullToAbsent) {
    return CategoryTableCompanion(id: Value(id), name: Value(name));
  }

  factory CategoryTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CategoryTableData(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
    };
  }

  CategoryTableData copyWith({int? id, String? name}) =>
      CategoryTableData(id: id ?? this.id, name: name ?? this.name);
  CategoryTableData copyWithCompanion(CategoryTableCompanion data) {
    return CategoryTableData(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CategoryTableData(')
          ..write('id: $id, ')
          ..write('name: $name')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CategoryTableData &&
          other.id == this.id &&
          other.name == this.name);
}

class CategoryTableCompanion extends UpdateCompanion<CategoryTableData> {
  final Value<int> id;
  final Value<String> name;
  const CategoryTableCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
  });
  CategoryTableCompanion.insert({
    this.id = const Value.absent(),
    required String name,
  }) : name = Value(name);
  static Insertable<CategoryTableData> custom({
    Expression<int>? id,
    Expression<String>? name,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
    });
  }

  CategoryTableCompanion copyWith({Value<int>? id, Value<String>? name}) {
    return CategoryTableCompanion(id: id ?? this.id, name: name ?? this.name);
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
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CategoryTableCompanion(')
          ..write('id: $id, ')
          ..write('name: $name')
          ..write(')'))
        .toString();
  }
}

class $SupplierTableTable extends SupplierTable
    with TableInfo<$SupplierTableTable, SupplierTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SupplierTableTable(this.attachedDatabase, [this._alias]);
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
  @override
  List<GeneratedColumn> get $columns => [id, name];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'suppliers';
  @override
  VerificationContext validateIntegrity(
    Insertable<SupplierTableData> instance, {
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
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SupplierTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SupplierTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
    );
  }

  @override
  $SupplierTableTable createAlias(String alias) {
    return $SupplierTableTable(attachedDatabase, alias);
  }
}

class SupplierTableData extends DataClass
    implements Insertable<SupplierTableData> {
  final int id;
  final String name;
  const SupplierTableData({required this.id, required this.name});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    return map;
  }

  SupplierTableCompanion toCompanion(bool nullToAbsent) {
    return SupplierTableCompanion(id: Value(id), name: Value(name));
  }

  factory SupplierTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SupplierTableData(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
    };
  }

  SupplierTableData copyWith({int? id, String? name}) =>
      SupplierTableData(id: id ?? this.id, name: name ?? this.name);
  SupplierTableData copyWithCompanion(SupplierTableCompanion data) {
    return SupplierTableData(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SupplierTableData(')
          ..write('id: $id, ')
          ..write('name: $name')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SupplierTableData &&
          other.id == this.id &&
          other.name == this.name);
}

class SupplierTableCompanion extends UpdateCompanion<SupplierTableData> {
  final Value<int> id;
  final Value<String> name;
  const SupplierTableCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
  });
  SupplierTableCompanion.insert({
    this.id = const Value.absent(),
    required String name,
  }) : name = Value(name);
  static Insertable<SupplierTableData> custom({
    Expression<int>? id,
    Expression<String>? name,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
    });
  }

  SupplierTableCompanion copyWith({Value<int>? id, Value<String>? name}) {
    return SupplierTableCompanion(id: id ?? this.id, name: name ?? this.name);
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
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SupplierTableCompanion(')
          ..write('id: $id, ')
          ..write('name: $name')
          ..write(')'))
        .toString();
  }
}

class $UserTableTable extends UserTable
    with TableInfo<$UserTableTable, UserData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UserTableTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _firstnameMeta = const VerificationMeta(
    'firstname',
  );
  @override
  late final GeneratedColumn<String> firstname = GeneratedColumn<String>(
    'firstname',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastnameMeta = const VerificationMeta(
    'lastname',
  );
  @override
  late final GeneratedColumn<String> lastname = GeneratedColumn<String>(
    'lastname',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _emailMeta = const VerificationMeta('email');
  @override
  late final GeneratedColumn<String> email = GeneratedColumn<String>(
    'email',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _passwordMeta = const VerificationMeta(
    'password',
  );
  @override
  late final GeneratedColumn<String> password = GeneratedColumn<String>(
    'password',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isConnectedMeta = const VerificationMeta(
    'isConnected',
  );
  @override
  late final GeneratedColumn<bool> isConnected = GeneratedColumn<bool>(
    'is_connected',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_connected" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    firstname,
    lastname,
    email,
    password,
    isConnected,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'user_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<UserData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('firstname')) {
      context.handle(
        _firstnameMeta,
        firstname.isAcceptableOrUnknown(data['firstname']!, _firstnameMeta),
      );
    } else if (isInserting) {
      context.missing(_firstnameMeta);
    }
    if (data.containsKey('lastname')) {
      context.handle(
        _lastnameMeta,
        lastname.isAcceptableOrUnknown(data['lastname']!, _lastnameMeta),
      );
    } else if (isInserting) {
      context.missing(_lastnameMeta);
    }
    if (data.containsKey('email')) {
      context.handle(
        _emailMeta,
        email.isAcceptableOrUnknown(data['email']!, _emailMeta),
      );
    } else if (isInserting) {
      context.missing(_emailMeta);
    }
    if (data.containsKey('password')) {
      context.handle(
        _passwordMeta,
        password.isAcceptableOrUnknown(data['password']!, _passwordMeta),
      );
    } else if (isInserting) {
      context.missing(_passwordMeta);
    }
    if (data.containsKey('is_connected')) {
      context.handle(
        _isConnectedMeta,
        isConnected.isAcceptableOrUnknown(
          data['is_connected']!,
          _isConnectedMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  UserData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      firstname: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}firstname'],
      )!,
      lastname: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lastname'],
      )!,
      email: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}email'],
      )!,
      password: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}password'],
      )!,
      isConnected: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_connected'],
      )!,
    );
  }

  @override
  $UserTableTable createAlias(String alias) {
    return $UserTableTable(attachedDatabase, alias);
  }
}

class UserData extends DataClass implements Insertable<UserData> {
  final int id;
  final String firstname;
  final String lastname;
  final String email;
  final String password;
  final bool isConnected;
  const UserData({
    required this.id,
    required this.firstname,
    required this.lastname,
    required this.email,
    required this.password,
    required this.isConnected,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['firstname'] = Variable<String>(firstname);
    map['lastname'] = Variable<String>(lastname);
    map['email'] = Variable<String>(email);
    map['password'] = Variable<String>(password);
    map['is_connected'] = Variable<bool>(isConnected);
    return map;
  }

  UserTableCompanion toCompanion(bool nullToAbsent) {
    return UserTableCompanion(
      id: Value(id),
      firstname: Value(firstname),
      lastname: Value(lastname),
      email: Value(email),
      password: Value(password),
      isConnected: Value(isConnected),
    );
  }

  factory UserData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserData(
      id: serializer.fromJson<int>(json['id']),
      firstname: serializer.fromJson<String>(json['firstname']),
      lastname: serializer.fromJson<String>(json['lastname']),
      email: serializer.fromJson<String>(json['email']),
      password: serializer.fromJson<String>(json['password']),
      isConnected: serializer.fromJson<bool>(json['isConnected']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'firstname': serializer.toJson<String>(firstname),
      'lastname': serializer.toJson<String>(lastname),
      'email': serializer.toJson<String>(email),
      'password': serializer.toJson<String>(password),
      'isConnected': serializer.toJson<bool>(isConnected),
    };
  }

  UserData copyWith({
    int? id,
    String? firstname,
    String? lastname,
    String? email,
    String? password,
    bool? isConnected,
  }) => UserData(
    id: id ?? this.id,
    firstname: firstname ?? this.firstname,
    lastname: lastname ?? this.lastname,
    email: email ?? this.email,
    password: password ?? this.password,
    isConnected: isConnected ?? this.isConnected,
  );
  UserData copyWithCompanion(UserTableCompanion data) {
    return UserData(
      id: data.id.present ? data.id.value : this.id,
      firstname: data.firstname.present ? data.firstname.value : this.firstname,
      lastname: data.lastname.present ? data.lastname.value : this.lastname,
      email: data.email.present ? data.email.value : this.email,
      password: data.password.present ? data.password.value : this.password,
      isConnected: data.isConnected.present
          ? data.isConnected.value
          : this.isConnected,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserData(')
          ..write('id: $id, ')
          ..write('firstname: $firstname, ')
          ..write('lastname: $lastname, ')
          ..write('email: $email, ')
          ..write('password: $password, ')
          ..write('isConnected: $isConnected')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, firstname, lastname, email, password, isConnected);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserData &&
          other.id == this.id &&
          other.firstname == this.firstname &&
          other.lastname == this.lastname &&
          other.email == this.email &&
          other.password == this.password &&
          other.isConnected == this.isConnected);
}

class UserTableCompanion extends UpdateCompanion<UserData> {
  final Value<int> id;
  final Value<String> firstname;
  final Value<String> lastname;
  final Value<String> email;
  final Value<String> password;
  final Value<bool> isConnected;
  const UserTableCompanion({
    this.id = const Value.absent(),
    this.firstname = const Value.absent(),
    this.lastname = const Value.absent(),
    this.email = const Value.absent(),
    this.password = const Value.absent(),
    this.isConnected = const Value.absent(),
  });
  UserTableCompanion.insert({
    this.id = const Value.absent(),
    required String firstname,
    required String lastname,
    required String email,
    required String password,
    this.isConnected = const Value.absent(),
  }) : firstname = Value(firstname),
       lastname = Value(lastname),
       email = Value(email),
       password = Value(password);
  static Insertable<UserData> custom({
    Expression<int>? id,
    Expression<String>? firstname,
    Expression<String>? lastname,
    Expression<String>? email,
    Expression<String>? password,
    Expression<bool>? isConnected,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (firstname != null) 'firstname': firstname,
      if (lastname != null) 'lastname': lastname,
      if (email != null) 'email': email,
      if (password != null) 'password': password,
      if (isConnected != null) 'is_connected': isConnected,
    });
  }

  UserTableCompanion copyWith({
    Value<int>? id,
    Value<String>? firstname,
    Value<String>? lastname,
    Value<String>? email,
    Value<String>? password,
    Value<bool>? isConnected,
  }) {
    return UserTableCompanion(
      id: id ?? this.id,
      firstname: firstname ?? this.firstname,
      lastname: lastname ?? this.lastname,
      email: email ?? this.email,
      password: password ?? this.password,
      isConnected: isConnected ?? this.isConnected,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (firstname.present) {
      map['firstname'] = Variable<String>(firstname.value);
    }
    if (lastname.present) {
      map['lastname'] = Variable<String>(lastname.value);
    }
    if (email.present) {
      map['email'] = Variable<String>(email.value);
    }
    if (password.present) {
      map['password'] = Variable<String>(password.value);
    }
    if (isConnected.present) {
      map['is_connected'] = Variable<bool>(isConnected.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UserTableCompanion(')
          ..write('id: $id, ')
          ..write('firstname: $firstname, ')
          ..write('lastname: $lastname, ')
          ..write('email: $email, ')
          ..write('password: $password, ')
          ..write('isConnected: $isConnected')
          ..write(')'))
        .toString();
  }
}

class $InvoiceTableTable extends InvoiceTable
    with TableInfo<$InvoiceTableTable, InvoiceData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $InvoiceTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _controlledInvoiceNumberMeta =
      const VerificationMeta('controlledInvoiceNumber');
  @override
  late final GeneratedColumn<int> controlledInvoiceNumber =
      GeneratedColumn<int>(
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
  static const VerificationMeta _traderSystemInvoiceNumberMeta =
      const VerificationMeta('traderSystemInvoiceNumber');
  @override
  late final GeneratedColumn<int> traderSystemInvoiceNumber =
      GeneratedColumn<int>(
        'trader_system_invoice_number',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _dateInvoiceMeta = const VerificationMeta(
    'dateInvoice',
  );
  @override
  late final GeneratedColumn<DateTime> dateInvoice = GeneratedColumn<DateTime>(
    'date_invoice',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _supplierIdMeta = const VerificationMeta(
    'supplierId',
  );
  @override
  late final GeneratedColumn<int> supplierId = GeneratedColumn<int>(
    'supplier_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES suppliers (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  @override
  late final GeneratedColumn<int> categoryId = GeneratedColumn<int>(
    'category_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES categories (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _totalAmountMeta = const VerificationMeta(
    'totalAmount',
  );
  @override
  late final GeneratedColumn<double> totalAmount = GeneratedColumn<double>(
    'total_amount',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _vatRateMeta = const VerificationMeta(
    'vatRate',
  );
  @override
  late final GeneratedColumn<double> vatRate = GeneratedColumn<double>(
    'vat_rate',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _netAmountMeta = const VerificationMeta(
    'netAmount',
  );
  @override
  late final GeneratedColumn<double> netAmount = GeneratedColumn<double>(
    'net_amount',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _currencyMeta = const VerificationMeta(
    'currency',
  );
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mPesaReferenceMeta = const VerificationMeta(
    'mPesaReference',
  );
  @override
  late final GeneratedColumn<String> mPesaReference = GeneratedColumn<String>(
    'm_pesa_reference',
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
  @override
  List<GeneratedColumn> get $columns => [
    controlledInvoiceNumber,
    traderSystemInvoiceNumber,
    dateInvoice,
    supplierId,
    categoryId,
    totalAmount,
    vatRate,
    netAmount,
    currency,
    mPesaReference,
    notes,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'invoice_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<InvoiceData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(
        _controlledInvoiceNumberMeta,
        controlledInvoiceNumber.isAcceptableOrUnknown(
          data['id']!,
          _controlledInvoiceNumberMeta,
        ),
      );
    }
    if (data.containsKey('trader_system_invoice_number')) {
      context.handle(
        _traderSystemInvoiceNumberMeta,
        traderSystemInvoiceNumber.isAcceptableOrUnknown(
          data['trader_system_invoice_number']!,
          _traderSystemInvoiceNumberMeta,
        ),
      );
    }
    if (data.containsKey('date_invoice')) {
      context.handle(
        _dateInvoiceMeta,
        dateInvoice.isAcceptableOrUnknown(
          data['date_invoice']!,
          _dateInvoiceMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_dateInvoiceMeta);
    }
    if (data.containsKey('supplier_id')) {
      context.handle(
        _supplierIdMeta,
        supplierId.isAcceptableOrUnknown(data['supplier_id']!, _supplierIdMeta),
      );
    } else if (isInserting) {
      context.missing(_supplierIdMeta);
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryIdMeta);
    }
    if (data.containsKey('total_amount')) {
      context.handle(
        _totalAmountMeta,
        totalAmount.isAcceptableOrUnknown(
          data['total_amount']!,
          _totalAmountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_totalAmountMeta);
    }
    if (data.containsKey('vat_rate')) {
      context.handle(
        _vatRateMeta,
        vatRate.isAcceptableOrUnknown(data['vat_rate']!, _vatRateMeta),
      );
    } else if (isInserting) {
      context.missing(_vatRateMeta);
    }
    if (data.containsKey('net_amount')) {
      context.handle(
        _netAmountMeta,
        netAmount.isAcceptableOrUnknown(data['net_amount']!, _netAmountMeta),
      );
    } else if (isInserting) {
      context.missing(_netAmountMeta);
    }
    if (data.containsKey('currency')) {
      context.handle(
        _currencyMeta,
        currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta),
      );
    } else if (isInserting) {
      context.missing(_currencyMeta);
    }
    if (data.containsKey('m_pesa_reference')) {
      context.handle(
        _mPesaReferenceMeta,
        mPesaReference.isAcceptableOrUnknown(
          data['m_pesa_reference']!,
          _mPesaReferenceMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_mPesaReferenceMeta);
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {controlledInvoiceNumber};
  @override
  InvoiceData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return InvoiceData(
      controlledInvoiceNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      traderSystemInvoiceNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}trader_system_invoice_number'],
      ),
      dateInvoice: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date_invoice'],
      )!,
      supplierId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}supplier_id'],
      )!,
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}category_id'],
      )!,
      totalAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}total_amount'],
      )!,
      vatRate: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}vat_rate'],
      )!,
      netAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}net_amount'],
      )!,
      currency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency'],
      )!,
      mPesaReference: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}m_pesa_reference'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
    );
  }

  @override
  $InvoiceTableTable createAlias(String alias) {
    return $InvoiceTableTable(attachedDatabase, alias);
  }
}

class InvoiceData extends DataClass implements Insertable<InvoiceData> {
  final int controlledInvoiceNumber;
  final int? traderSystemInvoiceNumber;
  final DateTime dateInvoice;
  final int supplierId;
  final int categoryId;
  final double totalAmount;
  final double vatRate;
  final double netAmount;
  final String currency;
  final String mPesaReference;
  final String? notes;
  const InvoiceData({
    required this.controlledInvoiceNumber,
    this.traderSystemInvoiceNumber,
    required this.dateInvoice,
    required this.supplierId,
    required this.categoryId,
    required this.totalAmount,
    required this.vatRate,
    required this.netAmount,
    required this.currency,
    required this.mPesaReference,
    this.notes,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(controlledInvoiceNumber);
    if (!nullToAbsent || traderSystemInvoiceNumber != null) {
      map['trader_system_invoice_number'] = Variable<int>(
        traderSystemInvoiceNumber,
      );
    }
    map['date_invoice'] = Variable<DateTime>(dateInvoice);
    map['supplier_id'] = Variable<int>(supplierId);
    map['category_id'] = Variable<int>(categoryId);
    map['total_amount'] = Variable<double>(totalAmount);
    map['vat_rate'] = Variable<double>(vatRate);
    map['net_amount'] = Variable<double>(netAmount);
    map['currency'] = Variable<String>(currency);
    map['m_pesa_reference'] = Variable<String>(mPesaReference);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    return map;
  }

  InvoiceTableCompanion toCompanion(bool nullToAbsent) {
    return InvoiceTableCompanion(
      controlledInvoiceNumber: Value(controlledInvoiceNumber),
      traderSystemInvoiceNumber:
          traderSystemInvoiceNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(traderSystemInvoiceNumber),
      dateInvoice: Value(dateInvoice),
      supplierId: Value(supplierId),
      categoryId: Value(categoryId),
      totalAmount: Value(totalAmount),
      vatRate: Value(vatRate),
      netAmount: Value(netAmount),
      currency: Value(currency),
      mPesaReference: Value(mPesaReference),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
    );
  }

  factory InvoiceData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return InvoiceData(
      controlledInvoiceNumber: serializer.fromJson<int>(
        json['controlledInvoiceNumber'],
      ),
      traderSystemInvoiceNumber: serializer.fromJson<int?>(
        json['traderSystemInvoiceNumber'],
      ),
      dateInvoice: serializer.fromJson<DateTime>(json['dateInvoice']),
      supplierId: serializer.fromJson<int>(json['supplierId']),
      categoryId: serializer.fromJson<int>(json['categoryId']),
      totalAmount: serializer.fromJson<double>(json['totalAmount']),
      vatRate: serializer.fromJson<double>(json['vatRate']),
      netAmount: serializer.fromJson<double>(json['netAmount']),
      currency: serializer.fromJson<String>(json['currency']),
      mPesaReference: serializer.fromJson<String>(json['mPesaReference']),
      notes: serializer.fromJson<String?>(json['notes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'controlledInvoiceNumber': serializer.toJson<int>(
        controlledInvoiceNumber,
      ),
      'traderSystemInvoiceNumber': serializer.toJson<int?>(
        traderSystemInvoiceNumber,
      ),
      'dateInvoice': serializer.toJson<DateTime>(dateInvoice),
      'supplierId': serializer.toJson<int>(supplierId),
      'categoryId': serializer.toJson<int>(categoryId),
      'totalAmount': serializer.toJson<double>(totalAmount),
      'vatRate': serializer.toJson<double>(vatRate),
      'netAmount': serializer.toJson<double>(netAmount),
      'currency': serializer.toJson<String>(currency),
      'mPesaReference': serializer.toJson<String>(mPesaReference),
      'notes': serializer.toJson<String?>(notes),
    };
  }

  InvoiceData copyWith({
    int? controlledInvoiceNumber,
    Value<int?> traderSystemInvoiceNumber = const Value.absent(),
    DateTime? dateInvoice,
    int? supplierId,
    int? categoryId,
    double? totalAmount,
    double? vatRate,
    double? netAmount,
    String? currency,
    String? mPesaReference,
    Value<String?> notes = const Value.absent(),
  }) => InvoiceData(
    controlledInvoiceNumber:
        controlledInvoiceNumber ?? this.controlledInvoiceNumber,
    traderSystemInvoiceNumber: traderSystemInvoiceNumber.present
        ? traderSystemInvoiceNumber.value
        : this.traderSystemInvoiceNumber,
    dateInvoice: dateInvoice ?? this.dateInvoice,
    supplierId: supplierId ?? this.supplierId,
    categoryId: categoryId ?? this.categoryId,
    totalAmount: totalAmount ?? this.totalAmount,
    vatRate: vatRate ?? this.vatRate,
    netAmount: netAmount ?? this.netAmount,
    currency: currency ?? this.currency,
    mPesaReference: mPesaReference ?? this.mPesaReference,
    notes: notes.present ? notes.value : this.notes,
  );
  InvoiceData copyWithCompanion(InvoiceTableCompanion data) {
    return InvoiceData(
      controlledInvoiceNumber: data.controlledInvoiceNumber.present
          ? data.controlledInvoiceNumber.value
          : this.controlledInvoiceNumber,
      traderSystemInvoiceNumber: data.traderSystemInvoiceNumber.present
          ? data.traderSystemInvoiceNumber.value
          : this.traderSystemInvoiceNumber,
      dateInvoice: data.dateInvoice.present
          ? data.dateInvoice.value
          : this.dateInvoice,
      supplierId: data.supplierId.present
          ? data.supplierId.value
          : this.supplierId,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      totalAmount: data.totalAmount.present
          ? data.totalAmount.value
          : this.totalAmount,
      vatRate: data.vatRate.present ? data.vatRate.value : this.vatRate,
      netAmount: data.netAmount.present ? data.netAmount.value : this.netAmount,
      currency: data.currency.present ? data.currency.value : this.currency,
      mPesaReference: data.mPesaReference.present
          ? data.mPesaReference.value
          : this.mPesaReference,
      notes: data.notes.present ? data.notes.value : this.notes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('InvoiceData(')
          ..write('controlledInvoiceNumber: $controlledInvoiceNumber, ')
          ..write('traderSystemInvoiceNumber: $traderSystemInvoiceNumber, ')
          ..write('dateInvoice: $dateInvoice, ')
          ..write('supplierId: $supplierId, ')
          ..write('categoryId: $categoryId, ')
          ..write('totalAmount: $totalAmount, ')
          ..write('vatRate: $vatRate, ')
          ..write('netAmount: $netAmount, ')
          ..write('currency: $currency, ')
          ..write('mPesaReference: $mPesaReference, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    controlledInvoiceNumber,
    traderSystemInvoiceNumber,
    dateInvoice,
    supplierId,
    categoryId,
    totalAmount,
    vatRate,
    netAmount,
    currency,
    mPesaReference,
    notes,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is InvoiceData &&
          other.controlledInvoiceNumber == this.controlledInvoiceNumber &&
          other.traderSystemInvoiceNumber == this.traderSystemInvoiceNumber &&
          other.dateInvoice == this.dateInvoice &&
          other.supplierId == this.supplierId &&
          other.categoryId == this.categoryId &&
          other.totalAmount == this.totalAmount &&
          other.vatRate == this.vatRate &&
          other.netAmount == this.netAmount &&
          other.currency == this.currency &&
          other.mPesaReference == this.mPesaReference &&
          other.notes == this.notes);
}

class InvoiceTableCompanion extends UpdateCompanion<InvoiceData> {
  final Value<int> controlledInvoiceNumber;
  final Value<int?> traderSystemInvoiceNumber;
  final Value<DateTime> dateInvoice;
  final Value<int> supplierId;
  final Value<int> categoryId;
  final Value<double> totalAmount;
  final Value<double> vatRate;
  final Value<double> netAmount;
  final Value<String> currency;
  final Value<String> mPesaReference;
  final Value<String?> notes;
  const InvoiceTableCompanion({
    this.controlledInvoiceNumber = const Value.absent(),
    this.traderSystemInvoiceNumber = const Value.absent(),
    this.dateInvoice = const Value.absent(),
    this.supplierId = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.totalAmount = const Value.absent(),
    this.vatRate = const Value.absent(),
    this.netAmount = const Value.absent(),
    this.currency = const Value.absent(),
    this.mPesaReference = const Value.absent(),
    this.notes = const Value.absent(),
  });
  InvoiceTableCompanion.insert({
    this.controlledInvoiceNumber = const Value.absent(),
    this.traderSystemInvoiceNumber = const Value.absent(),
    required DateTime dateInvoice,
    required int supplierId,
    required int categoryId,
    required double totalAmount,
    required double vatRate,
    required double netAmount,
    required String currency,
    required String mPesaReference,
    this.notes = const Value.absent(),
  }) : dateInvoice = Value(dateInvoice),
       supplierId = Value(supplierId),
       categoryId = Value(categoryId),
       totalAmount = Value(totalAmount),
       vatRate = Value(vatRate),
       netAmount = Value(netAmount),
       currency = Value(currency),
       mPesaReference = Value(mPesaReference);
  static Insertable<InvoiceData> custom({
    Expression<int>? controlledInvoiceNumber,
    Expression<int>? traderSystemInvoiceNumber,
    Expression<DateTime>? dateInvoice,
    Expression<int>? supplierId,
    Expression<int>? categoryId,
    Expression<double>? totalAmount,
    Expression<double>? vatRate,
    Expression<double>? netAmount,
    Expression<String>? currency,
    Expression<String>? mPesaReference,
    Expression<String>? notes,
  }) {
    return RawValuesInsertable({
      if (controlledInvoiceNumber != null) 'id': controlledInvoiceNumber,
      if (traderSystemInvoiceNumber != null)
        'trader_system_invoice_number': traderSystemInvoiceNumber,
      if (dateInvoice != null) 'date_invoice': dateInvoice,
      if (supplierId != null) 'supplier_id': supplierId,
      if (categoryId != null) 'category_id': categoryId,
      if (totalAmount != null) 'total_amount': totalAmount,
      if (vatRate != null) 'vat_rate': vatRate,
      if (netAmount != null) 'net_amount': netAmount,
      if (currency != null) 'currency': currency,
      if (mPesaReference != null) 'm_pesa_reference': mPesaReference,
      if (notes != null) 'notes': notes,
    });
  }

  InvoiceTableCompanion copyWith({
    Value<int>? controlledInvoiceNumber,
    Value<int?>? traderSystemInvoiceNumber,
    Value<DateTime>? dateInvoice,
    Value<int>? supplierId,
    Value<int>? categoryId,
    Value<double>? totalAmount,
    Value<double>? vatRate,
    Value<double>? netAmount,
    Value<String>? currency,
    Value<String>? mPesaReference,
    Value<String?>? notes,
  }) {
    return InvoiceTableCompanion(
      controlledInvoiceNumber:
          controlledInvoiceNumber ?? this.controlledInvoiceNumber,
      traderSystemInvoiceNumber:
          traderSystemInvoiceNumber ?? this.traderSystemInvoiceNumber,
      dateInvoice: dateInvoice ?? this.dateInvoice,
      supplierId: supplierId ?? this.supplierId,
      categoryId: categoryId ?? this.categoryId,
      totalAmount: totalAmount ?? this.totalAmount,
      vatRate: vatRate ?? this.vatRate,
      netAmount: netAmount ?? this.netAmount,
      currency: currency ?? this.currency,
      mPesaReference: mPesaReference ?? this.mPesaReference,
      notes: notes ?? this.notes,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (controlledInvoiceNumber.present) {
      map['id'] = Variable<int>(controlledInvoiceNumber.value);
    }
    if (traderSystemInvoiceNumber.present) {
      map['trader_system_invoice_number'] = Variable<int>(
        traderSystemInvoiceNumber.value,
      );
    }
    if (dateInvoice.present) {
      map['date_invoice'] = Variable<DateTime>(dateInvoice.value);
    }
    if (supplierId.present) {
      map['supplier_id'] = Variable<int>(supplierId.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<int>(categoryId.value);
    }
    if (totalAmount.present) {
      map['total_amount'] = Variable<double>(totalAmount.value);
    }
    if (vatRate.present) {
      map['vat_rate'] = Variable<double>(vatRate.value);
    }
    if (netAmount.present) {
      map['net_amount'] = Variable<double>(netAmount.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (mPesaReference.present) {
      map['m_pesa_reference'] = Variable<String>(mPesaReference.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('InvoiceTableCompanion(')
          ..write('controlledInvoiceNumber: $controlledInvoiceNumber, ')
          ..write('traderSystemInvoiceNumber: $traderSystemInvoiceNumber, ')
          ..write('dateInvoice: $dateInvoice, ')
          ..write('supplierId: $supplierId, ')
          ..write('categoryId: $categoryId, ')
          ..write('totalAmount: $totalAmount, ')
          ..write('vatRate: $vatRate, ')
          ..write('netAmount: $netAmount, ')
          ..write('currency: $currency, ')
          ..write('mPesaReference: $mPesaReference, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $CategoryTableTable categoryTable = $CategoryTableTable(this);
  late final $SupplierTableTable supplierTable = $SupplierTableTable(this);
  late final $UserTableTable userTable = $UserTableTable(this);
  late final $InvoiceTableTable invoiceTable = $InvoiceTableTable(this);
  late final CategoryDao categoryDao = CategoryDao(this as AppDatabase);
  late final SupplierDao supplierDao = SupplierDao(this as AppDatabase);
  late final UserDao userDao = UserDao(this as AppDatabase);
  late final InvoiceDao invoiceDao = InvoiceDao(this as AppDatabase);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    categoryTable,
    supplierTable,
    userTable,
    invoiceTable,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'suppliers',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('invoice_table', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'categories',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('invoice_table', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$CategoryTableTableCreateCompanionBuilder =
    CategoryTableCompanion Function({Value<int> id, required String name});
typedef $$CategoryTableTableUpdateCompanionBuilder =
    CategoryTableCompanion Function({Value<int> id, Value<String> name});

final class $$CategoryTableTableReferences
    extends
        BaseReferences<_$AppDatabase, $CategoryTableTable, CategoryTableData> {
  $$CategoryTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$InvoiceTableTable, List<InvoiceData>>
  _invoiceTableRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.invoiceTable,
    aliasName: $_aliasNameGenerator(
      db.categoryTable.id,
      db.invoiceTable.categoryId,
    ),
  );

  $$InvoiceTableTableProcessedTableManager get invoiceTableRefs {
    final manager = $$InvoiceTableTableTableManager(
      $_db,
      $_db.invoiceTable,
    ).filter((f) => f.categoryId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_invoiceTableRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$CategoryTableTableFilterComposer
    extends Composer<_$AppDatabase, $CategoryTableTable> {
  $$CategoryTableTableFilterComposer({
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

  Expression<bool> invoiceTableRefs(
    Expression<bool> Function($$InvoiceTableTableFilterComposer f) f,
  ) {
    final $$InvoiceTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.invoiceTable,
      getReferencedColumn: (t) => t.categoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InvoiceTableTableFilterComposer(
            $db: $db,
            $table: $db.invoiceTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CategoryTableTableOrderingComposer
    extends Composer<_$AppDatabase, $CategoryTableTable> {
  $$CategoryTableTableOrderingComposer({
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
}

class $$CategoryTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $CategoryTableTable> {
  $$CategoryTableTableAnnotationComposer({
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

  Expression<T> invoiceTableRefs<T extends Object>(
    Expression<T> Function($$InvoiceTableTableAnnotationComposer a) f,
  ) {
    final $$InvoiceTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.invoiceTable,
      getReferencedColumn: (t) => t.categoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InvoiceTableTableAnnotationComposer(
            $db: $db,
            $table: $db.invoiceTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CategoryTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CategoryTableTable,
          CategoryTableData,
          $$CategoryTableTableFilterComposer,
          $$CategoryTableTableOrderingComposer,
          $$CategoryTableTableAnnotationComposer,
          $$CategoryTableTableCreateCompanionBuilder,
          $$CategoryTableTableUpdateCompanionBuilder,
          (CategoryTableData, $$CategoryTableTableReferences),
          CategoryTableData,
          PrefetchHooks Function({bool invoiceTableRefs})
        > {
  $$CategoryTableTableTableManager(_$AppDatabase db, $CategoryTableTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CategoryTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CategoryTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CategoryTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
              }) => CategoryTableCompanion(id: id, name: name),
          createCompanionCallback:
              ({Value<int> id = const Value.absent(), required String name}) =>
                  CategoryTableCompanion.insert(id: id, name: name),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$CategoryTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({invoiceTableRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (invoiceTableRefs) db.invoiceTable],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (invoiceTableRefs)
                    await $_getPrefetchedData<
                      CategoryTableData,
                      $CategoryTableTable,
                      InvoiceData
                    >(
                      currentTable: table,
                      referencedTable: $$CategoryTableTableReferences
                          ._invoiceTableRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$CategoryTableTableReferences(
                            db,
                            table,
                            p0,
                          ).invoiceTableRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where((e) => e.categoryId == item.id),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$CategoryTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CategoryTableTable,
      CategoryTableData,
      $$CategoryTableTableFilterComposer,
      $$CategoryTableTableOrderingComposer,
      $$CategoryTableTableAnnotationComposer,
      $$CategoryTableTableCreateCompanionBuilder,
      $$CategoryTableTableUpdateCompanionBuilder,
      (CategoryTableData, $$CategoryTableTableReferences),
      CategoryTableData,
      PrefetchHooks Function({bool invoiceTableRefs})
    >;
typedef $$SupplierTableTableCreateCompanionBuilder =
    SupplierTableCompanion Function({Value<int> id, required String name});
typedef $$SupplierTableTableUpdateCompanionBuilder =
    SupplierTableCompanion Function({Value<int> id, Value<String> name});

final class $$SupplierTableTableReferences
    extends
        BaseReferences<_$AppDatabase, $SupplierTableTable, SupplierTableData> {
  $$SupplierTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$InvoiceTableTable, List<InvoiceData>>
  _invoiceTableRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.invoiceTable,
    aliasName: $_aliasNameGenerator(
      db.supplierTable.id,
      db.invoiceTable.supplierId,
    ),
  );

  $$InvoiceTableTableProcessedTableManager get invoiceTableRefs {
    final manager = $$InvoiceTableTableTableManager(
      $_db,
      $_db.invoiceTable,
    ).filter((f) => f.supplierId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_invoiceTableRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$SupplierTableTableFilterComposer
    extends Composer<_$AppDatabase, $SupplierTableTable> {
  $$SupplierTableTableFilterComposer({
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

  Expression<bool> invoiceTableRefs(
    Expression<bool> Function($$InvoiceTableTableFilterComposer f) f,
  ) {
    final $$InvoiceTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.invoiceTable,
      getReferencedColumn: (t) => t.supplierId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InvoiceTableTableFilterComposer(
            $db: $db,
            $table: $db.invoiceTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SupplierTableTableOrderingComposer
    extends Composer<_$AppDatabase, $SupplierTableTable> {
  $$SupplierTableTableOrderingComposer({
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
}

class $$SupplierTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $SupplierTableTable> {
  $$SupplierTableTableAnnotationComposer({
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

  Expression<T> invoiceTableRefs<T extends Object>(
    Expression<T> Function($$InvoiceTableTableAnnotationComposer a) f,
  ) {
    final $$InvoiceTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.invoiceTable,
      getReferencedColumn: (t) => t.supplierId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InvoiceTableTableAnnotationComposer(
            $db: $db,
            $table: $db.invoiceTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SupplierTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SupplierTableTable,
          SupplierTableData,
          $$SupplierTableTableFilterComposer,
          $$SupplierTableTableOrderingComposer,
          $$SupplierTableTableAnnotationComposer,
          $$SupplierTableTableCreateCompanionBuilder,
          $$SupplierTableTableUpdateCompanionBuilder,
          (SupplierTableData, $$SupplierTableTableReferences),
          SupplierTableData,
          PrefetchHooks Function({bool invoiceTableRefs})
        > {
  $$SupplierTableTableTableManager(_$AppDatabase db, $SupplierTableTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SupplierTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SupplierTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SupplierTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
              }) => SupplierTableCompanion(id: id, name: name),
          createCompanionCallback:
              ({Value<int> id = const Value.absent(), required String name}) =>
                  SupplierTableCompanion.insert(id: id, name: name),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$SupplierTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({invoiceTableRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (invoiceTableRefs) db.invoiceTable],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (invoiceTableRefs)
                    await $_getPrefetchedData<
                      SupplierTableData,
                      $SupplierTableTable,
                      InvoiceData
                    >(
                      currentTable: table,
                      referencedTable: $$SupplierTableTableReferences
                          ._invoiceTableRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$SupplierTableTableReferences(
                            db,
                            table,
                            p0,
                          ).invoiceTableRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where((e) => e.supplierId == item.id),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$SupplierTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SupplierTableTable,
      SupplierTableData,
      $$SupplierTableTableFilterComposer,
      $$SupplierTableTableOrderingComposer,
      $$SupplierTableTableAnnotationComposer,
      $$SupplierTableTableCreateCompanionBuilder,
      $$SupplierTableTableUpdateCompanionBuilder,
      (SupplierTableData, $$SupplierTableTableReferences),
      SupplierTableData,
      PrefetchHooks Function({bool invoiceTableRefs})
    >;
typedef $$UserTableTableCreateCompanionBuilder =
    UserTableCompanion Function({
      Value<int> id,
      required String firstname,
      required String lastname,
      required String email,
      required String password,
      Value<bool> isConnected,
    });
typedef $$UserTableTableUpdateCompanionBuilder =
    UserTableCompanion Function({
      Value<int> id,
      Value<String> firstname,
      Value<String> lastname,
      Value<String> email,
      Value<String> password,
      Value<bool> isConnected,
    });

class $$UserTableTableFilterComposer
    extends Composer<_$AppDatabase, $UserTableTable> {
  $$UserTableTableFilterComposer({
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

  ColumnFilters<String> get firstname => $composableBuilder(
    column: $table.firstname,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastname => $composableBuilder(
    column: $table.lastname,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get password => $composableBuilder(
    column: $table.password,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isConnected => $composableBuilder(
    column: $table.isConnected,
    builder: (column) => ColumnFilters(column),
  );
}

class $$UserTableTableOrderingComposer
    extends Composer<_$AppDatabase, $UserTableTable> {
  $$UserTableTableOrderingComposer({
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

  ColumnOrderings<String> get firstname => $composableBuilder(
    column: $table.firstname,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastname => $composableBuilder(
    column: $table.lastname,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get password => $composableBuilder(
    column: $table.password,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isConnected => $composableBuilder(
    column: $table.isConnected,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UserTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $UserTableTable> {
  $$UserTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get firstname =>
      $composableBuilder(column: $table.firstname, builder: (column) => column);

  GeneratedColumn<String> get lastname =>
      $composableBuilder(column: $table.lastname, builder: (column) => column);

  GeneratedColumn<String> get email =>
      $composableBuilder(column: $table.email, builder: (column) => column);

  GeneratedColumn<String> get password =>
      $composableBuilder(column: $table.password, builder: (column) => column);

  GeneratedColumn<bool> get isConnected => $composableBuilder(
    column: $table.isConnected,
    builder: (column) => column,
  );
}

class $$UserTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $UserTableTable,
          UserData,
          $$UserTableTableFilterComposer,
          $$UserTableTableOrderingComposer,
          $$UserTableTableAnnotationComposer,
          $$UserTableTableCreateCompanionBuilder,
          $$UserTableTableUpdateCompanionBuilder,
          (UserData, BaseReferences<_$AppDatabase, $UserTableTable, UserData>),
          UserData,
          PrefetchHooks Function()
        > {
  $$UserTableTableTableManager(_$AppDatabase db, $UserTableTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UserTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UserTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UserTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> firstname = const Value.absent(),
                Value<String> lastname = const Value.absent(),
                Value<String> email = const Value.absent(),
                Value<String> password = const Value.absent(),
                Value<bool> isConnected = const Value.absent(),
              }) => UserTableCompanion(
                id: id,
                firstname: firstname,
                lastname: lastname,
                email: email,
                password: password,
                isConnected: isConnected,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String firstname,
                required String lastname,
                required String email,
                required String password,
                Value<bool> isConnected = const Value.absent(),
              }) => UserTableCompanion.insert(
                id: id,
                firstname: firstname,
                lastname: lastname,
                email: email,
                password: password,
                isConnected: isConnected,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$UserTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $UserTableTable,
      UserData,
      $$UserTableTableFilterComposer,
      $$UserTableTableOrderingComposer,
      $$UserTableTableAnnotationComposer,
      $$UserTableTableCreateCompanionBuilder,
      $$UserTableTableUpdateCompanionBuilder,
      (UserData, BaseReferences<_$AppDatabase, $UserTableTable, UserData>),
      UserData,
      PrefetchHooks Function()
    >;
typedef $$InvoiceTableTableCreateCompanionBuilder =
    InvoiceTableCompanion Function({
      Value<int> controlledInvoiceNumber,
      Value<int?> traderSystemInvoiceNumber,
      required DateTime dateInvoice,
      required int supplierId,
      required int categoryId,
      required double totalAmount,
      required double vatRate,
      required double netAmount,
      required String currency,
      required String mPesaReference,
      Value<String?> notes,
    });
typedef $$InvoiceTableTableUpdateCompanionBuilder =
    InvoiceTableCompanion Function({
      Value<int> controlledInvoiceNumber,
      Value<int?> traderSystemInvoiceNumber,
      Value<DateTime> dateInvoice,
      Value<int> supplierId,
      Value<int> categoryId,
      Value<double> totalAmount,
      Value<double> vatRate,
      Value<double> netAmount,
      Value<String> currency,
      Value<String> mPesaReference,
      Value<String?> notes,
    });

final class $$InvoiceTableTableReferences
    extends BaseReferences<_$AppDatabase, $InvoiceTableTable, InvoiceData> {
  $$InvoiceTableTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $SupplierTableTable _supplierIdTable(_$AppDatabase db) =>
      db.supplierTable.createAlias(
        $_aliasNameGenerator(db.invoiceTable.supplierId, db.supplierTable.id),
      );

  $$SupplierTableTableProcessedTableManager get supplierId {
    final $_column = $_itemColumn<int>('supplier_id')!;

    final manager = $$SupplierTableTableTableManager(
      $_db,
      $_db.supplierTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_supplierIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $CategoryTableTable _categoryIdTable(_$AppDatabase db) =>
      db.categoryTable.createAlias(
        $_aliasNameGenerator(db.invoiceTable.categoryId, db.categoryTable.id),
      );

  $$CategoryTableTableProcessedTableManager get categoryId {
    final $_column = $_itemColumn<int>('category_id')!;

    final manager = $$CategoryTableTableTableManager(
      $_db,
      $_db.categoryTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_categoryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$InvoiceTableTableFilterComposer
    extends Composer<_$AppDatabase, $InvoiceTableTable> {
  $$InvoiceTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get controlledInvoiceNumber => $composableBuilder(
    column: $table.controlledInvoiceNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get traderSystemInvoiceNumber => $composableBuilder(
    column: $table.traderSystemInvoiceNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get dateInvoice => $composableBuilder(
    column: $table.dateInvoice,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get totalAmount => $composableBuilder(
    column: $table.totalAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get vatRate => $composableBuilder(
    column: $table.vatRate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get netAmount => $composableBuilder(
    column: $table.netAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mPesaReference => $composableBuilder(
    column: $table.mPesaReference,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  $$SupplierTableTableFilterComposer get supplierId {
    final $$SupplierTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.supplierId,
      referencedTable: $db.supplierTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SupplierTableTableFilterComposer(
            $db: $db,
            $table: $db.supplierTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CategoryTableTableFilterComposer get categoryId {
    final $$CategoryTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categoryTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoryTableTableFilterComposer(
            $db: $db,
            $table: $db.categoryTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$InvoiceTableTableOrderingComposer
    extends Composer<_$AppDatabase, $InvoiceTableTable> {
  $$InvoiceTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get controlledInvoiceNumber => $composableBuilder(
    column: $table.controlledInvoiceNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get traderSystemInvoiceNumber => $composableBuilder(
    column: $table.traderSystemInvoiceNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get dateInvoice => $composableBuilder(
    column: $table.dateInvoice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get totalAmount => $composableBuilder(
    column: $table.totalAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get vatRate => $composableBuilder(
    column: $table.vatRate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get netAmount => $composableBuilder(
    column: $table.netAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mPesaReference => $composableBuilder(
    column: $table.mPesaReference,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  $$SupplierTableTableOrderingComposer get supplierId {
    final $$SupplierTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.supplierId,
      referencedTable: $db.supplierTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SupplierTableTableOrderingComposer(
            $db: $db,
            $table: $db.supplierTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CategoryTableTableOrderingComposer get categoryId {
    final $$CategoryTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categoryTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoryTableTableOrderingComposer(
            $db: $db,
            $table: $db.categoryTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$InvoiceTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $InvoiceTableTable> {
  $$InvoiceTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get controlledInvoiceNumber => $composableBuilder(
    column: $table.controlledInvoiceNumber,
    builder: (column) => column,
  );

  GeneratedColumn<int> get traderSystemInvoiceNumber => $composableBuilder(
    column: $table.traderSystemInvoiceNumber,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get dateInvoice => $composableBuilder(
    column: $table.dateInvoice,
    builder: (column) => column,
  );

  GeneratedColumn<double> get totalAmount => $composableBuilder(
    column: $table.totalAmount,
    builder: (column) => column,
  );

  GeneratedColumn<double> get vatRate =>
      $composableBuilder(column: $table.vatRate, builder: (column) => column);

  GeneratedColumn<double> get netAmount =>
      $composableBuilder(column: $table.netAmount, builder: (column) => column);

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<String> get mPesaReference => $composableBuilder(
    column: $table.mPesaReference,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  $$SupplierTableTableAnnotationComposer get supplierId {
    final $$SupplierTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.supplierId,
      referencedTable: $db.supplierTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SupplierTableTableAnnotationComposer(
            $db: $db,
            $table: $db.supplierTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CategoryTableTableAnnotationComposer get categoryId {
    final $$CategoryTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categoryTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoryTableTableAnnotationComposer(
            $db: $db,
            $table: $db.categoryTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$InvoiceTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $InvoiceTableTable,
          InvoiceData,
          $$InvoiceTableTableFilterComposer,
          $$InvoiceTableTableOrderingComposer,
          $$InvoiceTableTableAnnotationComposer,
          $$InvoiceTableTableCreateCompanionBuilder,
          $$InvoiceTableTableUpdateCompanionBuilder,
          (InvoiceData, $$InvoiceTableTableReferences),
          InvoiceData,
          PrefetchHooks Function({bool supplierId, bool categoryId})
        > {
  $$InvoiceTableTableTableManager(_$AppDatabase db, $InvoiceTableTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$InvoiceTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$InvoiceTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$InvoiceTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> controlledInvoiceNumber = const Value.absent(),
                Value<int?> traderSystemInvoiceNumber = const Value.absent(),
                Value<DateTime> dateInvoice = const Value.absent(),
                Value<int> supplierId = const Value.absent(),
                Value<int> categoryId = const Value.absent(),
                Value<double> totalAmount = const Value.absent(),
                Value<double> vatRate = const Value.absent(),
                Value<double> netAmount = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<String> mPesaReference = const Value.absent(),
                Value<String?> notes = const Value.absent(),
              }) => InvoiceTableCompanion(
                controlledInvoiceNumber: controlledInvoiceNumber,
                traderSystemInvoiceNumber: traderSystemInvoiceNumber,
                dateInvoice: dateInvoice,
                supplierId: supplierId,
                categoryId: categoryId,
                totalAmount: totalAmount,
                vatRate: vatRate,
                netAmount: netAmount,
                currency: currency,
                mPesaReference: mPesaReference,
                notes: notes,
              ),
          createCompanionCallback:
              ({
                Value<int> controlledInvoiceNumber = const Value.absent(),
                Value<int?> traderSystemInvoiceNumber = const Value.absent(),
                required DateTime dateInvoice,
                required int supplierId,
                required int categoryId,
                required double totalAmount,
                required double vatRate,
                required double netAmount,
                required String currency,
                required String mPesaReference,
                Value<String?> notes = const Value.absent(),
              }) => InvoiceTableCompanion.insert(
                controlledInvoiceNumber: controlledInvoiceNumber,
                traderSystemInvoiceNumber: traderSystemInvoiceNumber,
                dateInvoice: dateInvoice,
                supplierId: supplierId,
                categoryId: categoryId,
                totalAmount: totalAmount,
                vatRate: vatRate,
                netAmount: netAmount,
                currency: currency,
                mPesaReference: mPesaReference,
                notes: notes,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$InvoiceTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({supplierId = false, categoryId = false}) {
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
                    if (supplierId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.supplierId,
                                referencedTable: $$InvoiceTableTableReferences
                                    ._supplierIdTable(db),
                                referencedColumn: $$InvoiceTableTableReferences
                                    ._supplierIdTable(db)
                                    .id,
                              )
                              as T;
                    }
                    if (categoryId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.categoryId,
                                referencedTable: $$InvoiceTableTableReferences
                                    ._categoryIdTable(db),
                                referencedColumn: $$InvoiceTableTableReferences
                                    ._categoryIdTable(db)
                                    .id,
                              )
                              as T;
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

typedef $$InvoiceTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $InvoiceTableTable,
      InvoiceData,
      $$InvoiceTableTableFilterComposer,
      $$InvoiceTableTableOrderingComposer,
      $$InvoiceTableTableAnnotationComposer,
      $$InvoiceTableTableCreateCompanionBuilder,
      $$InvoiceTableTableUpdateCompanionBuilder,
      (InvoiceData, $$InvoiceTableTableReferences),
      InvoiceData,
      PrefetchHooks Function({bool supplierId, bool categoryId})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$CategoryTableTableTableManager get categoryTable =>
      $$CategoryTableTableTableManager(_db, _db.categoryTable);
  $$SupplierTableTableTableManager get supplierTable =>
      $$SupplierTableTableTableManager(_db, _db.supplierTable);
  $$UserTableTableTableManager get userTable =>
      $$UserTableTableTableManager(_db, _db.userTable);
  $$InvoiceTableTableTableManager get invoiceTable =>
      $$InvoiceTableTableTableManager(_db, _db.invoiceTable);
}
