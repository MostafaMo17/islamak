// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class AyahsFts extends Table
    with TableInfo<AyahsFts, AyahsFt>, VirtualTableInfo<AyahsFts, AyahsFt> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  AyahsFts(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _textNormalizedMeta = const VerificationMeta(
    'textNormalized',
  );
  late final GeneratedColumn<String> textNormalized = GeneratedColumn<String>(
    'text_normalized',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: '',
  );
  static const VerificationMeta _surahNameNormalizedMeta =
      const VerificationMeta('surahNameNormalized');
  late final GeneratedColumn<String> surahNameNormalized =
      GeneratedColumn<String>(
        'surah_name_normalized',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
        $customConstraints: '',
      );
  @override
  List<GeneratedColumn> get $columns => [textNormalized, surahNameNormalized];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ayahs_fts';
  @override
  VerificationContext validateIntegrity(
    Insertable<AyahsFt> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('text_normalized')) {
      context.handle(
        _textNormalizedMeta,
        textNormalized.isAcceptableOrUnknown(
          data['text_normalized']!,
          _textNormalizedMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_textNormalizedMeta);
    }
    if (data.containsKey('surah_name_normalized')) {
      context.handle(
        _surahNameNormalizedMeta,
        surahNameNormalized.isAcceptableOrUnknown(
          data['surah_name_normalized']!,
          _surahNameNormalizedMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_surahNameNormalizedMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => const {};
  @override
  AyahsFt map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AyahsFt(
      textNormalized: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}text_normalized'],
      )!,
      surahNameNormalized: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}surah_name_normalized'],
      )!,
    );
  }

  @override
  AyahsFts createAlias(String alias) {
    return AyahsFts(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
  @override
  String get moduleAndArgs =>
      'fts5(text_normalized, surah_name_normalized, content=\'\', tokenize=\'unicode61 remove_diacritics 0\', prefix=\'2 3\')';
}

class AyahsFt extends DataClass implements Insertable<AyahsFt> {
  final String textNormalized;
  final String surahNameNormalized;
  const AyahsFt({
    required this.textNormalized,
    required this.surahNameNormalized,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['text_normalized'] = Variable<String>(textNormalized);
    map['surah_name_normalized'] = Variable<String>(surahNameNormalized);
    return map;
  }

  AyahsFtsCompanion toCompanion(bool nullToAbsent) {
    return AyahsFtsCompanion(
      textNormalized: Value(textNormalized),
      surahNameNormalized: Value(surahNameNormalized),
    );
  }

  factory AyahsFt.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AyahsFt(
      textNormalized: serializer.fromJson<String>(json['text_normalized']),
      surahNameNormalized: serializer.fromJson<String>(
        json['surah_name_normalized'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'text_normalized': serializer.toJson<String>(textNormalized),
      'surah_name_normalized': serializer.toJson<String>(surahNameNormalized),
    };
  }

  AyahsFt copyWith({String? textNormalized, String? surahNameNormalized}) =>
      AyahsFt(
        textNormalized: textNormalized ?? this.textNormalized,
        surahNameNormalized: surahNameNormalized ?? this.surahNameNormalized,
      );
  AyahsFt copyWithCompanion(AyahsFtsCompanion data) {
    return AyahsFt(
      textNormalized: data.textNormalized.present
          ? data.textNormalized.value
          : this.textNormalized,
      surahNameNormalized: data.surahNameNormalized.present
          ? data.surahNameNormalized.value
          : this.surahNameNormalized,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AyahsFt(')
          ..write('textNormalized: $textNormalized, ')
          ..write('surahNameNormalized: $surahNameNormalized')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(textNormalized, surahNameNormalized);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AyahsFt &&
          other.textNormalized == this.textNormalized &&
          other.surahNameNormalized == this.surahNameNormalized);
}

class AyahsFtsCompanion extends UpdateCompanion<AyahsFt> {
  final Value<String> textNormalized;
  final Value<String> surahNameNormalized;
  final Value<int> rowid;
  const AyahsFtsCompanion({
    this.textNormalized = const Value.absent(),
    this.surahNameNormalized = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AyahsFtsCompanion.insert({
    required String textNormalized,
    required String surahNameNormalized,
    this.rowid = const Value.absent(),
  }) : textNormalized = Value(textNormalized),
       surahNameNormalized = Value(surahNameNormalized);
  static Insertable<AyahsFt> custom({
    Expression<String>? textNormalized,
    Expression<String>? surahNameNormalized,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (textNormalized != null) 'text_normalized': textNormalized,
      if (surahNameNormalized != null)
        'surah_name_normalized': surahNameNormalized,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AyahsFtsCompanion copyWith({
    Value<String>? textNormalized,
    Value<String>? surahNameNormalized,
    Value<int>? rowid,
  }) {
    return AyahsFtsCompanion(
      textNormalized: textNormalized ?? this.textNormalized,
      surahNameNormalized: surahNameNormalized ?? this.surahNameNormalized,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (textNormalized.present) {
      map['text_normalized'] = Variable<String>(textNormalized.value);
    }
    if (surahNameNormalized.present) {
      map['surah_name_normalized'] = Variable<String>(
        surahNameNormalized.value,
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AyahsFtsCompanion(')
          ..write('textNormalized: $textNormalized, ')
          ..write('surahNameNormalized: $surahNameNormalized, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SurahsTable extends Surahs with TableInfo<$SurahsTable, SurahRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SurahsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameArMeta = const VerificationMeta('nameAr');
  @override
  late final GeneratedColumn<String> nameAr = GeneratedColumn<String>(
    'name_ar',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameNormalizedMeta = const VerificationMeta(
    'nameNormalized',
  );
  @override
  late final GeneratedColumn<String> nameNormalized = GeneratedColumn<String>(
    'name_normalized',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameEnMeta = const VerificationMeta('nameEn');
  @override
  late final GeneratedColumn<String> nameEn = GeneratedColumn<String>(
    'name_en',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<RevelationType, String>
  revelationType = GeneratedColumn<String>(
    'revelation_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<RevelationType>($SurahsTable.$converterrevelationType);
  static const VerificationMeta _ayahCountMeta = const VerificationMeta(
    'ayahCount',
  );
  @override
  late final GeneratedColumn<int> ayahCount = GeneratedColumn<int>(
    'ayah_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startPageMeta = const VerificationMeta(
    'startPage',
  );
  @override
  late final GeneratedColumn<int> startPage = GeneratedColumn<int>(
    'start_page',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    nameAr,
    nameNormalized,
    nameEn,
    revelationType,
    ayahCount,
    startPage,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'surahs';
  @override
  VerificationContext validateIntegrity(
    Insertable<SurahRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name_ar')) {
      context.handle(
        _nameArMeta,
        nameAr.isAcceptableOrUnknown(data['name_ar']!, _nameArMeta),
      );
    } else if (isInserting) {
      context.missing(_nameArMeta);
    }
    if (data.containsKey('name_normalized')) {
      context.handle(
        _nameNormalizedMeta,
        nameNormalized.isAcceptableOrUnknown(
          data['name_normalized']!,
          _nameNormalizedMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_nameNormalizedMeta);
    }
    if (data.containsKey('name_en')) {
      context.handle(
        _nameEnMeta,
        nameEn.isAcceptableOrUnknown(data['name_en']!, _nameEnMeta),
      );
    } else if (isInserting) {
      context.missing(_nameEnMeta);
    }
    if (data.containsKey('ayah_count')) {
      context.handle(
        _ayahCountMeta,
        ayahCount.isAcceptableOrUnknown(data['ayah_count']!, _ayahCountMeta),
      );
    } else if (isInserting) {
      context.missing(_ayahCountMeta);
    }
    if (data.containsKey('start_page')) {
      context.handle(
        _startPageMeta,
        startPage.isAcceptableOrUnknown(data['start_page']!, _startPageMeta),
      );
    } else if (isInserting) {
      context.missing(_startPageMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SurahRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SurahRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      nameAr: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_ar'],
      )!,
      nameNormalized: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_normalized'],
      )!,
      nameEn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_en'],
      )!,
      revelationType: $SurahsTable.$converterrevelationType.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}revelation_type'],
        )!,
      ),
      ayahCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ayah_count'],
      )!,
      startPage: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}start_page'],
      )!,
    );
  }

  @override
  $SurahsTable createAlias(String alias) {
    return $SurahsTable(attachedDatabase, alias);
  }

  static TypeConverter<RevelationType, String> $converterrevelationType =
      const StoredEnumConverter(RevelationType.values);
}

class SurahRow extends DataClass implements Insertable<SurahRow> {
  /// 1-114.
  final int id;
  final String nameAr;
  final String nameNormalized;
  final String nameEn;
  final RevelationType revelationType;
  final int ayahCount;
  final int startPage;
  const SurahRow({
    required this.id,
    required this.nameAr,
    required this.nameNormalized,
    required this.nameEn,
    required this.revelationType,
    required this.ayahCount,
    required this.startPage,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name_ar'] = Variable<String>(nameAr);
    map['name_normalized'] = Variable<String>(nameNormalized);
    map['name_en'] = Variable<String>(nameEn);
    {
      map['revelation_type'] = Variable<String>(
        $SurahsTable.$converterrevelationType.toSql(revelationType),
      );
    }
    map['ayah_count'] = Variable<int>(ayahCount);
    map['start_page'] = Variable<int>(startPage);
    return map;
  }

  SurahsCompanion toCompanion(bool nullToAbsent) {
    return SurahsCompanion(
      id: Value(id),
      nameAr: Value(nameAr),
      nameNormalized: Value(nameNormalized),
      nameEn: Value(nameEn),
      revelationType: Value(revelationType),
      ayahCount: Value(ayahCount),
      startPage: Value(startPage),
    );
  }

  factory SurahRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SurahRow(
      id: serializer.fromJson<int>(json['id']),
      nameAr: serializer.fromJson<String>(json['nameAr']),
      nameNormalized: serializer.fromJson<String>(json['nameNormalized']),
      nameEn: serializer.fromJson<String>(json['nameEn']),
      revelationType: serializer.fromJson<RevelationType>(
        json['revelationType'],
      ),
      ayahCount: serializer.fromJson<int>(json['ayahCount']),
      startPage: serializer.fromJson<int>(json['startPage']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'nameAr': serializer.toJson<String>(nameAr),
      'nameNormalized': serializer.toJson<String>(nameNormalized),
      'nameEn': serializer.toJson<String>(nameEn),
      'revelationType': serializer.toJson<RevelationType>(revelationType),
      'ayahCount': serializer.toJson<int>(ayahCount),
      'startPage': serializer.toJson<int>(startPage),
    };
  }

  SurahRow copyWith({
    int? id,
    String? nameAr,
    String? nameNormalized,
    String? nameEn,
    RevelationType? revelationType,
    int? ayahCount,
    int? startPage,
  }) => SurahRow(
    id: id ?? this.id,
    nameAr: nameAr ?? this.nameAr,
    nameNormalized: nameNormalized ?? this.nameNormalized,
    nameEn: nameEn ?? this.nameEn,
    revelationType: revelationType ?? this.revelationType,
    ayahCount: ayahCount ?? this.ayahCount,
    startPage: startPage ?? this.startPage,
  );
  SurahRow copyWithCompanion(SurahsCompanion data) {
    return SurahRow(
      id: data.id.present ? data.id.value : this.id,
      nameAr: data.nameAr.present ? data.nameAr.value : this.nameAr,
      nameNormalized: data.nameNormalized.present
          ? data.nameNormalized.value
          : this.nameNormalized,
      nameEn: data.nameEn.present ? data.nameEn.value : this.nameEn,
      revelationType: data.revelationType.present
          ? data.revelationType.value
          : this.revelationType,
      ayahCount: data.ayahCount.present ? data.ayahCount.value : this.ayahCount,
      startPage: data.startPage.present ? data.startPage.value : this.startPage,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SurahRow(')
          ..write('id: $id, ')
          ..write('nameAr: $nameAr, ')
          ..write('nameNormalized: $nameNormalized, ')
          ..write('nameEn: $nameEn, ')
          ..write('revelationType: $revelationType, ')
          ..write('ayahCount: $ayahCount, ')
          ..write('startPage: $startPage')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    nameAr,
    nameNormalized,
    nameEn,
    revelationType,
    ayahCount,
    startPage,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SurahRow &&
          other.id == this.id &&
          other.nameAr == this.nameAr &&
          other.nameNormalized == this.nameNormalized &&
          other.nameEn == this.nameEn &&
          other.revelationType == this.revelationType &&
          other.ayahCount == this.ayahCount &&
          other.startPage == this.startPage);
}

class SurahsCompanion extends UpdateCompanion<SurahRow> {
  final Value<int> id;
  final Value<String> nameAr;
  final Value<String> nameNormalized;
  final Value<String> nameEn;
  final Value<RevelationType> revelationType;
  final Value<int> ayahCount;
  final Value<int> startPage;
  const SurahsCompanion({
    this.id = const Value.absent(),
    this.nameAr = const Value.absent(),
    this.nameNormalized = const Value.absent(),
    this.nameEn = const Value.absent(),
    this.revelationType = const Value.absent(),
    this.ayahCount = const Value.absent(),
    this.startPage = const Value.absent(),
  });
  SurahsCompanion.insert({
    this.id = const Value.absent(),
    required String nameAr,
    required String nameNormalized,
    required String nameEn,
    required RevelationType revelationType,
    required int ayahCount,
    required int startPage,
  }) : nameAr = Value(nameAr),
       nameNormalized = Value(nameNormalized),
       nameEn = Value(nameEn),
       revelationType = Value(revelationType),
       ayahCount = Value(ayahCount),
       startPage = Value(startPage);
  static Insertable<SurahRow> custom({
    Expression<int>? id,
    Expression<String>? nameAr,
    Expression<String>? nameNormalized,
    Expression<String>? nameEn,
    Expression<String>? revelationType,
    Expression<int>? ayahCount,
    Expression<int>? startPage,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nameAr != null) 'name_ar': nameAr,
      if (nameNormalized != null) 'name_normalized': nameNormalized,
      if (nameEn != null) 'name_en': nameEn,
      if (revelationType != null) 'revelation_type': revelationType,
      if (ayahCount != null) 'ayah_count': ayahCount,
      if (startPage != null) 'start_page': startPage,
    });
  }

  SurahsCompanion copyWith({
    Value<int>? id,
    Value<String>? nameAr,
    Value<String>? nameNormalized,
    Value<String>? nameEn,
    Value<RevelationType>? revelationType,
    Value<int>? ayahCount,
    Value<int>? startPage,
  }) {
    return SurahsCompanion(
      id: id ?? this.id,
      nameAr: nameAr ?? this.nameAr,
      nameNormalized: nameNormalized ?? this.nameNormalized,
      nameEn: nameEn ?? this.nameEn,
      revelationType: revelationType ?? this.revelationType,
      ayahCount: ayahCount ?? this.ayahCount,
      startPage: startPage ?? this.startPage,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (nameAr.present) {
      map['name_ar'] = Variable<String>(nameAr.value);
    }
    if (nameNormalized.present) {
      map['name_normalized'] = Variable<String>(nameNormalized.value);
    }
    if (nameEn.present) {
      map['name_en'] = Variable<String>(nameEn.value);
    }
    if (revelationType.present) {
      map['revelation_type'] = Variable<String>(
        $SurahsTable.$converterrevelationType.toSql(revelationType.value),
      );
    }
    if (ayahCount.present) {
      map['ayah_count'] = Variable<int>(ayahCount.value);
    }
    if (startPage.present) {
      map['start_page'] = Variable<int>(startPage.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SurahsCompanion(')
          ..write('id: $id, ')
          ..write('nameAr: $nameAr, ')
          ..write('nameNormalized: $nameNormalized, ')
          ..write('nameEn: $nameEn, ')
          ..write('revelationType: $revelationType, ')
          ..write('ayahCount: $ayahCount, ')
          ..write('startPage: $startPage')
          ..write(')'))
        .toString();
  }
}

class $AyahsTable extends Ayahs with TableInfo<$AyahsTable, AyahRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AyahsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _surahIdMeta = const VerificationMeta(
    'surahId',
  );
  @override
  late final GeneratedColumn<int> surahId = GeneratedColumn<int>(
    'surah_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES surahs (id)',
    ),
  );
  static const VerificationMeta _ayahNumberMeta = const VerificationMeta(
    'ayahNumber',
  );
  @override
  late final GeneratedColumn<int> ayahNumber = GeneratedColumn<int>(
    'ayah_number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pageNumberMeta = const VerificationMeta(
    'pageNumber',
  );
  @override
  late final GeneratedColumn<int> pageNumber = GeneratedColumn<int>(
    'page_number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _juzNumberMeta = const VerificationMeta(
    'juzNumber',
  );
  @override
  late final GeneratedColumn<int> juzNumber = GeneratedColumn<int>(
    'juz_number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _hizbNumberMeta = const VerificationMeta(
    'hizbNumber',
  );
  @override
  late final GeneratedColumn<int> hizbNumber = GeneratedColumn<int>(
    'hizb_number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _textUthmaniMeta = const VerificationMeta(
    'textUthmani',
  );
  @override
  late final GeneratedColumn<String> textUthmani = GeneratedColumn<String>(
    'text_uthmani',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _textNormalizedMeta = const VerificationMeta(
    'textNormalized',
  );
  @override
  late final GeneratedColumn<String> textNormalized = GeneratedColumn<String>(
    'text_normalized',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    surahId,
    ayahNumber,
    pageNumber,
    juzNumber,
    hizbNumber,
    textUthmani,
    textNormalized,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ayahs';
  @override
  VerificationContext validateIntegrity(
    Insertable<AyahRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('surah_id')) {
      context.handle(
        _surahIdMeta,
        surahId.isAcceptableOrUnknown(data['surah_id']!, _surahIdMeta),
      );
    } else if (isInserting) {
      context.missing(_surahIdMeta);
    }
    if (data.containsKey('ayah_number')) {
      context.handle(
        _ayahNumberMeta,
        ayahNumber.isAcceptableOrUnknown(data['ayah_number']!, _ayahNumberMeta),
      );
    } else if (isInserting) {
      context.missing(_ayahNumberMeta);
    }
    if (data.containsKey('page_number')) {
      context.handle(
        _pageNumberMeta,
        pageNumber.isAcceptableOrUnknown(data['page_number']!, _pageNumberMeta),
      );
    } else if (isInserting) {
      context.missing(_pageNumberMeta);
    }
    if (data.containsKey('juz_number')) {
      context.handle(
        _juzNumberMeta,
        juzNumber.isAcceptableOrUnknown(data['juz_number']!, _juzNumberMeta),
      );
    } else if (isInserting) {
      context.missing(_juzNumberMeta);
    }
    if (data.containsKey('hizb_number')) {
      context.handle(
        _hizbNumberMeta,
        hizbNumber.isAcceptableOrUnknown(data['hizb_number']!, _hizbNumberMeta),
      );
    } else if (isInserting) {
      context.missing(_hizbNumberMeta);
    }
    if (data.containsKey('text_uthmani')) {
      context.handle(
        _textUthmaniMeta,
        textUthmani.isAcceptableOrUnknown(
          data['text_uthmani']!,
          _textUthmaniMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_textUthmaniMeta);
    }
    if (data.containsKey('text_normalized')) {
      context.handle(
        _textNormalizedMeta,
        textNormalized.isAcceptableOrUnknown(
          data['text_normalized']!,
          _textNormalizedMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_textNormalizedMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {surahId, ayahNumber},
  ];
  @override
  AyahRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AyahRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      surahId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}surah_id'],
      )!,
      ayahNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ayah_number'],
      )!,
      pageNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}page_number'],
      )!,
      juzNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}juz_number'],
      )!,
      hizbNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}hizb_number'],
      )!,
      textUthmani: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}text_uthmani'],
      )!,
      textNormalized: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}text_normalized'],
      )!,
    );
  }

  @override
  $AyahsTable createAlias(String alias) {
    return $AyahsTable(attachedDatabase, alias);
  }
}

class AyahRow extends DataClass implements Insertable<AyahRow> {
  /// `surahId * 1000 + ayahNumber`, see `ayahIdOf`. Never changes, whatever file
  /// the text came from.
  final int id;
  final int surahId;
  final int ayahNumber;
  final int pageNumber;
  final int juzNumber;
  final int hizbNumber;
  final String textUthmani;

  /// Search text, see `ArabicNormalizer`.
  final String textNormalized;
  const AyahRow({
    required this.id,
    required this.surahId,
    required this.ayahNumber,
    required this.pageNumber,
    required this.juzNumber,
    required this.hizbNumber,
    required this.textUthmani,
    required this.textNormalized,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['surah_id'] = Variable<int>(surahId);
    map['ayah_number'] = Variable<int>(ayahNumber);
    map['page_number'] = Variable<int>(pageNumber);
    map['juz_number'] = Variable<int>(juzNumber);
    map['hizb_number'] = Variable<int>(hizbNumber);
    map['text_uthmani'] = Variable<String>(textUthmani);
    map['text_normalized'] = Variable<String>(textNormalized);
    return map;
  }

  AyahsCompanion toCompanion(bool nullToAbsent) {
    return AyahsCompanion(
      id: Value(id),
      surahId: Value(surahId),
      ayahNumber: Value(ayahNumber),
      pageNumber: Value(pageNumber),
      juzNumber: Value(juzNumber),
      hizbNumber: Value(hizbNumber),
      textUthmani: Value(textUthmani),
      textNormalized: Value(textNormalized),
    );
  }

  factory AyahRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AyahRow(
      id: serializer.fromJson<int>(json['id']),
      surahId: serializer.fromJson<int>(json['surahId']),
      ayahNumber: serializer.fromJson<int>(json['ayahNumber']),
      pageNumber: serializer.fromJson<int>(json['pageNumber']),
      juzNumber: serializer.fromJson<int>(json['juzNumber']),
      hizbNumber: serializer.fromJson<int>(json['hizbNumber']),
      textUthmani: serializer.fromJson<String>(json['textUthmani']),
      textNormalized: serializer.fromJson<String>(json['textNormalized']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'surahId': serializer.toJson<int>(surahId),
      'ayahNumber': serializer.toJson<int>(ayahNumber),
      'pageNumber': serializer.toJson<int>(pageNumber),
      'juzNumber': serializer.toJson<int>(juzNumber),
      'hizbNumber': serializer.toJson<int>(hizbNumber),
      'textUthmani': serializer.toJson<String>(textUthmani),
      'textNormalized': serializer.toJson<String>(textNormalized),
    };
  }

  AyahRow copyWith({
    int? id,
    int? surahId,
    int? ayahNumber,
    int? pageNumber,
    int? juzNumber,
    int? hizbNumber,
    String? textUthmani,
    String? textNormalized,
  }) => AyahRow(
    id: id ?? this.id,
    surahId: surahId ?? this.surahId,
    ayahNumber: ayahNumber ?? this.ayahNumber,
    pageNumber: pageNumber ?? this.pageNumber,
    juzNumber: juzNumber ?? this.juzNumber,
    hizbNumber: hizbNumber ?? this.hizbNumber,
    textUthmani: textUthmani ?? this.textUthmani,
    textNormalized: textNormalized ?? this.textNormalized,
  );
  AyahRow copyWithCompanion(AyahsCompanion data) {
    return AyahRow(
      id: data.id.present ? data.id.value : this.id,
      surahId: data.surahId.present ? data.surahId.value : this.surahId,
      ayahNumber: data.ayahNumber.present
          ? data.ayahNumber.value
          : this.ayahNumber,
      pageNumber: data.pageNumber.present
          ? data.pageNumber.value
          : this.pageNumber,
      juzNumber: data.juzNumber.present ? data.juzNumber.value : this.juzNumber,
      hizbNumber: data.hizbNumber.present
          ? data.hizbNumber.value
          : this.hizbNumber,
      textUthmani: data.textUthmani.present
          ? data.textUthmani.value
          : this.textUthmani,
      textNormalized: data.textNormalized.present
          ? data.textNormalized.value
          : this.textNormalized,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AyahRow(')
          ..write('id: $id, ')
          ..write('surahId: $surahId, ')
          ..write('ayahNumber: $ayahNumber, ')
          ..write('pageNumber: $pageNumber, ')
          ..write('juzNumber: $juzNumber, ')
          ..write('hizbNumber: $hizbNumber, ')
          ..write('textUthmani: $textUthmani, ')
          ..write('textNormalized: $textNormalized')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    surahId,
    ayahNumber,
    pageNumber,
    juzNumber,
    hizbNumber,
    textUthmani,
    textNormalized,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AyahRow &&
          other.id == this.id &&
          other.surahId == this.surahId &&
          other.ayahNumber == this.ayahNumber &&
          other.pageNumber == this.pageNumber &&
          other.juzNumber == this.juzNumber &&
          other.hizbNumber == this.hizbNumber &&
          other.textUthmani == this.textUthmani &&
          other.textNormalized == this.textNormalized);
}

class AyahsCompanion extends UpdateCompanion<AyahRow> {
  final Value<int> id;
  final Value<int> surahId;
  final Value<int> ayahNumber;
  final Value<int> pageNumber;
  final Value<int> juzNumber;
  final Value<int> hizbNumber;
  final Value<String> textUthmani;
  final Value<String> textNormalized;
  const AyahsCompanion({
    this.id = const Value.absent(),
    this.surahId = const Value.absent(),
    this.ayahNumber = const Value.absent(),
    this.pageNumber = const Value.absent(),
    this.juzNumber = const Value.absent(),
    this.hizbNumber = const Value.absent(),
    this.textUthmani = const Value.absent(),
    this.textNormalized = const Value.absent(),
  });
  AyahsCompanion.insert({
    this.id = const Value.absent(),
    required int surahId,
    required int ayahNumber,
    required int pageNumber,
    required int juzNumber,
    required int hizbNumber,
    required String textUthmani,
    required String textNormalized,
  }) : surahId = Value(surahId),
       ayahNumber = Value(ayahNumber),
       pageNumber = Value(pageNumber),
       juzNumber = Value(juzNumber),
       hizbNumber = Value(hizbNumber),
       textUthmani = Value(textUthmani),
       textNormalized = Value(textNormalized);
  static Insertable<AyahRow> custom({
    Expression<int>? id,
    Expression<int>? surahId,
    Expression<int>? ayahNumber,
    Expression<int>? pageNumber,
    Expression<int>? juzNumber,
    Expression<int>? hizbNumber,
    Expression<String>? textUthmani,
    Expression<String>? textNormalized,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (surahId != null) 'surah_id': surahId,
      if (ayahNumber != null) 'ayah_number': ayahNumber,
      if (pageNumber != null) 'page_number': pageNumber,
      if (juzNumber != null) 'juz_number': juzNumber,
      if (hizbNumber != null) 'hizb_number': hizbNumber,
      if (textUthmani != null) 'text_uthmani': textUthmani,
      if (textNormalized != null) 'text_normalized': textNormalized,
    });
  }

  AyahsCompanion copyWith({
    Value<int>? id,
    Value<int>? surahId,
    Value<int>? ayahNumber,
    Value<int>? pageNumber,
    Value<int>? juzNumber,
    Value<int>? hizbNumber,
    Value<String>? textUthmani,
    Value<String>? textNormalized,
  }) {
    return AyahsCompanion(
      id: id ?? this.id,
      surahId: surahId ?? this.surahId,
      ayahNumber: ayahNumber ?? this.ayahNumber,
      pageNumber: pageNumber ?? this.pageNumber,
      juzNumber: juzNumber ?? this.juzNumber,
      hizbNumber: hizbNumber ?? this.hizbNumber,
      textUthmani: textUthmani ?? this.textUthmani,
      textNormalized: textNormalized ?? this.textNormalized,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (surahId.present) {
      map['surah_id'] = Variable<int>(surahId.value);
    }
    if (ayahNumber.present) {
      map['ayah_number'] = Variable<int>(ayahNumber.value);
    }
    if (pageNumber.present) {
      map['page_number'] = Variable<int>(pageNumber.value);
    }
    if (juzNumber.present) {
      map['juz_number'] = Variable<int>(juzNumber.value);
    }
    if (hizbNumber.present) {
      map['hizb_number'] = Variable<int>(hizbNumber.value);
    }
    if (textUthmani.present) {
      map['text_uthmani'] = Variable<String>(textUthmani.value);
    }
    if (textNormalized.present) {
      map['text_normalized'] = Variable<String>(textNormalized.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AyahsCompanion(')
          ..write('id: $id, ')
          ..write('surahId: $surahId, ')
          ..write('ayahNumber: $ayahNumber, ')
          ..write('pageNumber: $pageNumber, ')
          ..write('juzNumber: $juzNumber, ')
          ..write('hizbNumber: $hizbNumber, ')
          ..write('textUthmani: $textUthmani, ')
          ..write('textNormalized: $textNormalized')
          ..write(')'))
        .toString();
  }
}

class $TafsirEntriesTable extends TafsirEntries
    with TableInfo<$TafsirEntriesTable, TafsirRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TafsirEntriesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _sourceIdMeta = const VerificationMeta(
    'sourceId',
  );
  @override
  late final GeneratedColumn<String> sourceId = GeneratedColumn<String>(
    'source_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ayahIdMeta = const VerificationMeta('ayahId');
  @override
  late final GeneratedColumn<int> ayahId = GeneratedColumn<int>(
    'ayah_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _textContentMeta = const VerificationMeta(
    'textContent',
  );
  @override
  late final GeneratedColumn<String> textContent = GeneratedColumn<String>(
    'text_content',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _textNormalizedMeta = const VerificationMeta(
    'textNormalized',
  );
  @override
  late final GeneratedColumn<String> textNormalized = GeneratedColumn<String>(
    'text_normalized',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sameAsAyahIdMeta = const VerificationMeta(
    'sameAsAyahId',
  );
  @override
  late final GeneratedColumn<int> sameAsAyahId = GeneratedColumn<int>(
    'same_as_ayah_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    sourceId,
    ayahId,
    textContent,
    textNormalized,
    sameAsAyahId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tafsir_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<TafsirRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('source_id')) {
      context.handle(
        _sourceIdMeta,
        sourceId.isAcceptableOrUnknown(data['source_id']!, _sourceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceIdMeta);
    }
    if (data.containsKey('ayah_id')) {
      context.handle(
        _ayahIdMeta,
        ayahId.isAcceptableOrUnknown(data['ayah_id']!, _ayahIdMeta),
      );
    } else if (isInserting) {
      context.missing(_ayahIdMeta);
    }
    if (data.containsKey('text_content')) {
      context.handle(
        _textContentMeta,
        textContent.isAcceptableOrUnknown(
          data['text_content']!,
          _textContentMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_textContentMeta);
    }
    if (data.containsKey('text_normalized')) {
      context.handle(
        _textNormalizedMeta,
        textNormalized.isAcceptableOrUnknown(
          data['text_normalized']!,
          _textNormalizedMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_textNormalizedMeta);
    }
    if (data.containsKey('same_as_ayah_id')) {
      context.handle(
        _sameAsAyahIdMeta,
        sameAsAyahId.isAcceptableOrUnknown(
          data['same_as_ayah_id']!,
          _sameAsAyahIdMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {sourceId, ayahId},
  ];
  @override
  TafsirRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TafsirRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      sourceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_id'],
      )!,
      ayahId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ayah_id'],
      )!,
      textContent: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}text_content'],
      )!,
      textNormalized: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}text_normalized'],
      )!,
      sameAsAyahId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}same_as_ayah_id'],
      ),
    );
  }

  @override
  $TafsirEntriesTable createAlias(String alias) {
    return $TafsirEntriesTable(attachedDatabase, alias);
  }
}

class TafsirRow extends DataClass implements Insertable<TafsirRow> {
  final int id;

  /// `muyassar`, or the id of a [TafsirPacks] row.
  final String sourceId;
  final int ayahId;

  /// Empty when [sameAsAyahId] is set.
  final String textContent;

  /// Empty for packs, which are not searched.
  final String textNormalized;

  /// The first ayah of a passage that is explained as a whole. Its row has the
  /// text, which would otherwise be stored for every ayah. Since schema version 3.
  final int? sameAsAyahId;
  const TafsirRow({
    required this.id,
    required this.sourceId,
    required this.ayahId,
    required this.textContent,
    required this.textNormalized,
    this.sameAsAyahId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['source_id'] = Variable<String>(sourceId);
    map['ayah_id'] = Variable<int>(ayahId);
    map['text_content'] = Variable<String>(textContent);
    map['text_normalized'] = Variable<String>(textNormalized);
    if (!nullToAbsent || sameAsAyahId != null) {
      map['same_as_ayah_id'] = Variable<int>(sameAsAyahId);
    }
    return map;
  }

  TafsirEntriesCompanion toCompanion(bool nullToAbsent) {
    return TafsirEntriesCompanion(
      id: Value(id),
      sourceId: Value(sourceId),
      ayahId: Value(ayahId),
      textContent: Value(textContent),
      textNormalized: Value(textNormalized),
      sameAsAyahId: sameAsAyahId == null && nullToAbsent
          ? const Value.absent()
          : Value(sameAsAyahId),
    );
  }

  factory TafsirRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TafsirRow(
      id: serializer.fromJson<int>(json['id']),
      sourceId: serializer.fromJson<String>(json['sourceId']),
      ayahId: serializer.fromJson<int>(json['ayahId']),
      textContent: serializer.fromJson<String>(json['textContent']),
      textNormalized: serializer.fromJson<String>(json['textNormalized']),
      sameAsAyahId: serializer.fromJson<int?>(json['sameAsAyahId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'sourceId': serializer.toJson<String>(sourceId),
      'ayahId': serializer.toJson<int>(ayahId),
      'textContent': serializer.toJson<String>(textContent),
      'textNormalized': serializer.toJson<String>(textNormalized),
      'sameAsAyahId': serializer.toJson<int?>(sameAsAyahId),
    };
  }

  TafsirRow copyWith({
    int? id,
    String? sourceId,
    int? ayahId,
    String? textContent,
    String? textNormalized,
    Value<int?> sameAsAyahId = const Value.absent(),
  }) => TafsirRow(
    id: id ?? this.id,
    sourceId: sourceId ?? this.sourceId,
    ayahId: ayahId ?? this.ayahId,
    textContent: textContent ?? this.textContent,
    textNormalized: textNormalized ?? this.textNormalized,
    sameAsAyahId: sameAsAyahId.present ? sameAsAyahId.value : this.sameAsAyahId,
  );
  TafsirRow copyWithCompanion(TafsirEntriesCompanion data) {
    return TafsirRow(
      id: data.id.present ? data.id.value : this.id,
      sourceId: data.sourceId.present ? data.sourceId.value : this.sourceId,
      ayahId: data.ayahId.present ? data.ayahId.value : this.ayahId,
      textContent: data.textContent.present
          ? data.textContent.value
          : this.textContent,
      textNormalized: data.textNormalized.present
          ? data.textNormalized.value
          : this.textNormalized,
      sameAsAyahId: data.sameAsAyahId.present
          ? data.sameAsAyahId.value
          : this.sameAsAyahId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TafsirRow(')
          ..write('id: $id, ')
          ..write('sourceId: $sourceId, ')
          ..write('ayahId: $ayahId, ')
          ..write('textContent: $textContent, ')
          ..write('textNormalized: $textNormalized, ')
          ..write('sameAsAyahId: $sameAsAyahId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    sourceId,
    ayahId,
    textContent,
    textNormalized,
    sameAsAyahId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TafsirRow &&
          other.id == this.id &&
          other.sourceId == this.sourceId &&
          other.ayahId == this.ayahId &&
          other.textContent == this.textContent &&
          other.textNormalized == this.textNormalized &&
          other.sameAsAyahId == this.sameAsAyahId);
}

class TafsirEntriesCompanion extends UpdateCompanion<TafsirRow> {
  final Value<int> id;
  final Value<String> sourceId;
  final Value<int> ayahId;
  final Value<String> textContent;
  final Value<String> textNormalized;
  final Value<int?> sameAsAyahId;
  const TafsirEntriesCompanion({
    this.id = const Value.absent(),
    this.sourceId = const Value.absent(),
    this.ayahId = const Value.absent(),
    this.textContent = const Value.absent(),
    this.textNormalized = const Value.absent(),
    this.sameAsAyahId = const Value.absent(),
  });
  TafsirEntriesCompanion.insert({
    this.id = const Value.absent(),
    required String sourceId,
    required int ayahId,
    required String textContent,
    required String textNormalized,
    this.sameAsAyahId = const Value.absent(),
  }) : sourceId = Value(sourceId),
       ayahId = Value(ayahId),
       textContent = Value(textContent),
       textNormalized = Value(textNormalized);
  static Insertable<TafsirRow> custom({
    Expression<int>? id,
    Expression<String>? sourceId,
    Expression<int>? ayahId,
    Expression<String>? textContent,
    Expression<String>? textNormalized,
    Expression<int>? sameAsAyahId,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sourceId != null) 'source_id': sourceId,
      if (ayahId != null) 'ayah_id': ayahId,
      if (textContent != null) 'text_content': textContent,
      if (textNormalized != null) 'text_normalized': textNormalized,
      if (sameAsAyahId != null) 'same_as_ayah_id': sameAsAyahId,
    });
  }

  TafsirEntriesCompanion copyWith({
    Value<int>? id,
    Value<String>? sourceId,
    Value<int>? ayahId,
    Value<String>? textContent,
    Value<String>? textNormalized,
    Value<int?>? sameAsAyahId,
  }) {
    return TafsirEntriesCompanion(
      id: id ?? this.id,
      sourceId: sourceId ?? this.sourceId,
      ayahId: ayahId ?? this.ayahId,
      textContent: textContent ?? this.textContent,
      textNormalized: textNormalized ?? this.textNormalized,
      sameAsAyahId: sameAsAyahId ?? this.sameAsAyahId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (sourceId.present) {
      map['source_id'] = Variable<String>(sourceId.value);
    }
    if (ayahId.present) {
      map['ayah_id'] = Variable<int>(ayahId.value);
    }
    if (textContent.present) {
      map['text_content'] = Variable<String>(textContent.value);
    }
    if (textNormalized.present) {
      map['text_normalized'] = Variable<String>(textNormalized.value);
    }
    if (sameAsAyahId.present) {
      map['same_as_ayah_id'] = Variable<int>(sameAsAyahId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TafsirEntriesCompanion(')
          ..write('id: $id, ')
          ..write('sourceId: $sourceId, ')
          ..write('ayahId: $ayahId, ')
          ..write('textContent: $textContent, ')
          ..write('textNormalized: $textNormalized, ')
          ..write('sameAsAyahId: $sameAsAyahId')
          ..write(')'))
        .toString();
  }
}

class $AyahBookmarksTable extends AyahBookmarks
    with TableInfo<$AyahBookmarksTable, AyahBookmarkRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AyahBookmarksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ayahIdMeta = const VerificationMeta('ayahId');
  @override
  late final GeneratedColumn<int> ayahId = GeneratedColumn<int>(
    'ayah_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _surahIdMeta = const VerificationMeta(
    'surahId',
  );
  @override
  late final GeneratedColumn<int> surahId = GeneratedColumn<int>(
    'surah_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pageNumberMeta = const VerificationMeta(
    'pageNumber',
  );
  @override
  late final GeneratedColumn<int> pageNumber = GeneratedColumn<int>(
    'page_number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _colorTagMeta = const VerificationMeta(
    'colorTag',
  );
  @override
  late final GeneratedColumn<String> colorTag = GeneratedColumn<String>(
    'color_tag',
    aliasedName,
    true,
    type: DriftSqlType.string,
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
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    ayahId,
    surahId,
    pageNumber,
    colorTag,
    note,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ayah_bookmarks';
  @override
  VerificationContext validateIntegrity(
    Insertable<AyahBookmarkRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('ayah_id')) {
      context.handle(
        _ayahIdMeta,
        ayahId.isAcceptableOrUnknown(data['ayah_id']!, _ayahIdMeta),
      );
    } else if (isInserting) {
      context.missing(_ayahIdMeta);
    }
    if (data.containsKey('surah_id')) {
      context.handle(
        _surahIdMeta,
        surahId.isAcceptableOrUnknown(data['surah_id']!, _surahIdMeta),
      );
    } else if (isInserting) {
      context.missing(_surahIdMeta);
    }
    if (data.containsKey('page_number')) {
      context.handle(
        _pageNumberMeta,
        pageNumber.isAcceptableOrUnknown(data['page_number']!, _pageNumberMeta),
      );
    } else if (isInserting) {
      context.missing(_pageNumberMeta);
    }
    if (data.containsKey('color_tag')) {
      context.handle(
        _colorTagMeta,
        colorTag.isAcceptableOrUnknown(data['color_tag']!, _colorTagMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AyahBookmarkRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AyahBookmarkRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      ayahId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ayah_id'],
      )!,
      surahId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}surah_id'],
      )!,
      pageNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}page_number'],
      )!,
      colorTag: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}color_tag'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $AyahBookmarksTable createAlias(String alias) {
    return $AyahBookmarksTable(attachedDatabase, alias);
  }
}

class AyahBookmarkRow extends DataClass implements Insertable<AyahBookmarkRow> {
  /// UUID, so that backups from two devices can be merged.
  final String id;

  /// Not foreign keys: restoring a backup must work before the Quran text has
  /// been imported.
  final int ayahId;
  final int surahId;
  final int pageNumber;
  final String? colorTag;
  final String? note;
  final DateTime createdAt;
  const AyahBookmarkRow({
    required this.id,
    required this.ayahId,
    required this.surahId,
    required this.pageNumber,
    this.colorTag,
    this.note,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['ayah_id'] = Variable<int>(ayahId);
    map['surah_id'] = Variable<int>(surahId);
    map['page_number'] = Variable<int>(pageNumber);
    if (!nullToAbsent || colorTag != null) {
      map['color_tag'] = Variable<String>(colorTag);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  AyahBookmarksCompanion toCompanion(bool nullToAbsent) {
    return AyahBookmarksCompanion(
      id: Value(id),
      ayahId: Value(ayahId),
      surahId: Value(surahId),
      pageNumber: Value(pageNumber),
      colorTag: colorTag == null && nullToAbsent
          ? const Value.absent()
          : Value(colorTag),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      createdAt: Value(createdAt),
    );
  }

  factory AyahBookmarkRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AyahBookmarkRow(
      id: serializer.fromJson<String>(json['id']),
      ayahId: serializer.fromJson<int>(json['ayahId']),
      surahId: serializer.fromJson<int>(json['surahId']),
      pageNumber: serializer.fromJson<int>(json['pageNumber']),
      colorTag: serializer.fromJson<String?>(json['colorTag']),
      note: serializer.fromJson<String?>(json['note']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'ayahId': serializer.toJson<int>(ayahId),
      'surahId': serializer.toJson<int>(surahId),
      'pageNumber': serializer.toJson<int>(pageNumber),
      'colorTag': serializer.toJson<String?>(colorTag),
      'note': serializer.toJson<String?>(note),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  AyahBookmarkRow copyWith({
    String? id,
    int? ayahId,
    int? surahId,
    int? pageNumber,
    Value<String?> colorTag = const Value.absent(),
    Value<String?> note = const Value.absent(),
    DateTime? createdAt,
  }) => AyahBookmarkRow(
    id: id ?? this.id,
    ayahId: ayahId ?? this.ayahId,
    surahId: surahId ?? this.surahId,
    pageNumber: pageNumber ?? this.pageNumber,
    colorTag: colorTag.present ? colorTag.value : this.colorTag,
    note: note.present ? note.value : this.note,
    createdAt: createdAt ?? this.createdAt,
  );
  AyahBookmarkRow copyWithCompanion(AyahBookmarksCompanion data) {
    return AyahBookmarkRow(
      id: data.id.present ? data.id.value : this.id,
      ayahId: data.ayahId.present ? data.ayahId.value : this.ayahId,
      surahId: data.surahId.present ? data.surahId.value : this.surahId,
      pageNumber: data.pageNumber.present
          ? data.pageNumber.value
          : this.pageNumber,
      colorTag: data.colorTag.present ? data.colorTag.value : this.colorTag,
      note: data.note.present ? data.note.value : this.note,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AyahBookmarkRow(')
          ..write('id: $id, ')
          ..write('ayahId: $ayahId, ')
          ..write('surahId: $surahId, ')
          ..write('pageNumber: $pageNumber, ')
          ..write('colorTag: $colorTag, ')
          ..write('note: $note, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, ayahId, surahId, pageNumber, colorTag, note, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AyahBookmarkRow &&
          other.id == this.id &&
          other.ayahId == this.ayahId &&
          other.surahId == this.surahId &&
          other.pageNumber == this.pageNumber &&
          other.colorTag == this.colorTag &&
          other.note == this.note &&
          other.createdAt == this.createdAt);
}

class AyahBookmarksCompanion extends UpdateCompanion<AyahBookmarkRow> {
  final Value<String> id;
  final Value<int> ayahId;
  final Value<int> surahId;
  final Value<int> pageNumber;
  final Value<String?> colorTag;
  final Value<String?> note;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const AyahBookmarksCompanion({
    this.id = const Value.absent(),
    this.ayahId = const Value.absent(),
    this.surahId = const Value.absent(),
    this.pageNumber = const Value.absent(),
    this.colorTag = const Value.absent(),
    this.note = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AyahBookmarksCompanion.insert({
    required String id,
    required int ayahId,
    required int surahId,
    required int pageNumber,
    this.colorTag = const Value.absent(),
    this.note = const Value.absent(),
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       ayahId = Value(ayahId),
       surahId = Value(surahId),
       pageNumber = Value(pageNumber),
       createdAt = Value(createdAt);
  static Insertable<AyahBookmarkRow> custom({
    Expression<String>? id,
    Expression<int>? ayahId,
    Expression<int>? surahId,
    Expression<int>? pageNumber,
    Expression<String>? colorTag,
    Expression<String>? note,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (ayahId != null) 'ayah_id': ayahId,
      if (surahId != null) 'surah_id': surahId,
      if (pageNumber != null) 'page_number': pageNumber,
      if (colorTag != null) 'color_tag': colorTag,
      if (note != null) 'note': note,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AyahBookmarksCompanion copyWith({
    Value<String>? id,
    Value<int>? ayahId,
    Value<int>? surahId,
    Value<int>? pageNumber,
    Value<String?>? colorTag,
    Value<String?>? note,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return AyahBookmarksCompanion(
      id: id ?? this.id,
      ayahId: ayahId ?? this.ayahId,
      surahId: surahId ?? this.surahId,
      pageNumber: pageNumber ?? this.pageNumber,
      colorTag: colorTag ?? this.colorTag,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (ayahId.present) {
      map['ayah_id'] = Variable<int>(ayahId.value);
    }
    if (surahId.present) {
      map['surah_id'] = Variable<int>(surahId.value);
    }
    if (pageNumber.present) {
      map['page_number'] = Variable<int>(pageNumber.value);
    }
    if (colorTag.present) {
      map['color_tag'] = Variable<String>(colorTag.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AyahBookmarksCompanion(')
          ..write('id: $id, ')
          ..write('ayahId: $ayahId, ')
          ..write('surahId: $surahId, ')
          ..write('pageNumber: $pageNumber, ')
          ..write('colorTag: $colorTag, ')
          ..write('note: $note, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TafsirPacksTable extends TafsirPacks
    with TableInfo<$TafsirPacksTable, TafsirPackRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TafsirPacksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _sourceIdMeta = const VerificationMeta(
    'sourceId',
  );
  @override
  late final GeneratedColumn<String> sourceId = GeneratedColumn<String>(
    'source_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameArMeta = const VerificationMeta('nameAr');
  @override
  late final GeneratedColumn<String> nameAr = GeneratedColumn<String>(
    'name_ar',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _storedBytesMeta = const VerificationMeta(
    'storedBytes',
  );
  @override
  late final GeneratedColumn<int> storedBytes = GeneratedColumn<int>(
    'stored_bytes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _installedAtMeta = const VerificationMeta(
    'installedAt',
  );
  @override
  late final GeneratedColumn<DateTime> installedAt = GeneratedColumn<DateTime>(
    'installed_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    sourceId,
    nameAr,
    storedBytes,
    installedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tafsir_packs';
  @override
  VerificationContext validateIntegrity(
    Insertable<TafsirPackRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('source_id')) {
      context.handle(
        _sourceIdMeta,
        sourceId.isAcceptableOrUnknown(data['source_id']!, _sourceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceIdMeta);
    }
    if (data.containsKey('name_ar')) {
      context.handle(
        _nameArMeta,
        nameAr.isAcceptableOrUnknown(data['name_ar']!, _nameArMeta),
      );
    } else if (isInserting) {
      context.missing(_nameArMeta);
    }
    if (data.containsKey('stored_bytes')) {
      context.handle(
        _storedBytesMeta,
        storedBytes.isAcceptableOrUnknown(
          data['stored_bytes']!,
          _storedBytesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_storedBytesMeta);
    }
    if (data.containsKey('installed_at')) {
      context.handle(
        _installedAtMeta,
        installedAt.isAcceptableOrUnknown(
          data['installed_at']!,
          _installedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_installedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {sourceId};
  @override
  TafsirPackRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TafsirPackRow(
      sourceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_id'],
      )!,
      nameAr: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_ar'],
      )!,
      storedBytes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}stored_bytes'],
      )!,
      installedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}installed_at'],
      )!,
    );
  }

  @override
  $TafsirPacksTable createAlias(String alias) {
    return $TafsirPacksTable(attachedDatabase, alias);
  }
}

class TafsirPackRow extends DataClass implements Insertable<TafsirPackRow> {
  final String sourceId;
  final String nameAr;

  /// Size of the texts, without what is stored only once.
  final int storedBytes;
  final DateTime installedAt;
  const TafsirPackRow({
    required this.sourceId,
    required this.nameAr,
    required this.storedBytes,
    required this.installedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['source_id'] = Variable<String>(sourceId);
    map['name_ar'] = Variable<String>(nameAr);
    map['stored_bytes'] = Variable<int>(storedBytes);
    map['installed_at'] = Variable<DateTime>(installedAt);
    return map;
  }

  TafsirPacksCompanion toCompanion(bool nullToAbsent) {
    return TafsirPacksCompanion(
      sourceId: Value(sourceId),
      nameAr: Value(nameAr),
      storedBytes: Value(storedBytes),
      installedAt: Value(installedAt),
    );
  }

  factory TafsirPackRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TafsirPackRow(
      sourceId: serializer.fromJson<String>(json['sourceId']),
      nameAr: serializer.fromJson<String>(json['nameAr']),
      storedBytes: serializer.fromJson<int>(json['storedBytes']),
      installedAt: serializer.fromJson<DateTime>(json['installedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'sourceId': serializer.toJson<String>(sourceId),
      'nameAr': serializer.toJson<String>(nameAr),
      'storedBytes': serializer.toJson<int>(storedBytes),
      'installedAt': serializer.toJson<DateTime>(installedAt),
    };
  }

  TafsirPackRow copyWith({
    String? sourceId,
    String? nameAr,
    int? storedBytes,
    DateTime? installedAt,
  }) => TafsirPackRow(
    sourceId: sourceId ?? this.sourceId,
    nameAr: nameAr ?? this.nameAr,
    storedBytes: storedBytes ?? this.storedBytes,
    installedAt: installedAt ?? this.installedAt,
  );
  TafsirPackRow copyWithCompanion(TafsirPacksCompanion data) {
    return TafsirPackRow(
      sourceId: data.sourceId.present ? data.sourceId.value : this.sourceId,
      nameAr: data.nameAr.present ? data.nameAr.value : this.nameAr,
      storedBytes: data.storedBytes.present
          ? data.storedBytes.value
          : this.storedBytes,
      installedAt: data.installedAt.present
          ? data.installedAt.value
          : this.installedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TafsirPackRow(')
          ..write('sourceId: $sourceId, ')
          ..write('nameAr: $nameAr, ')
          ..write('storedBytes: $storedBytes, ')
          ..write('installedAt: $installedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(sourceId, nameAr, storedBytes, installedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TafsirPackRow &&
          other.sourceId == this.sourceId &&
          other.nameAr == this.nameAr &&
          other.storedBytes == this.storedBytes &&
          other.installedAt == this.installedAt);
}

class TafsirPacksCompanion extends UpdateCompanion<TafsirPackRow> {
  final Value<String> sourceId;
  final Value<String> nameAr;
  final Value<int> storedBytes;
  final Value<DateTime> installedAt;
  final Value<int> rowid;
  const TafsirPacksCompanion({
    this.sourceId = const Value.absent(),
    this.nameAr = const Value.absent(),
    this.storedBytes = const Value.absent(),
    this.installedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TafsirPacksCompanion.insert({
    required String sourceId,
    required String nameAr,
    required int storedBytes,
    required DateTime installedAt,
    this.rowid = const Value.absent(),
  }) : sourceId = Value(sourceId),
       nameAr = Value(nameAr),
       storedBytes = Value(storedBytes),
       installedAt = Value(installedAt);
  static Insertable<TafsirPackRow> custom({
    Expression<String>? sourceId,
    Expression<String>? nameAr,
    Expression<int>? storedBytes,
    Expression<DateTime>? installedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (sourceId != null) 'source_id': sourceId,
      if (nameAr != null) 'name_ar': nameAr,
      if (storedBytes != null) 'stored_bytes': storedBytes,
      if (installedAt != null) 'installed_at': installedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TafsirPacksCompanion copyWith({
    Value<String>? sourceId,
    Value<String>? nameAr,
    Value<int>? storedBytes,
    Value<DateTime>? installedAt,
    Value<int>? rowid,
  }) {
    return TafsirPacksCompanion(
      sourceId: sourceId ?? this.sourceId,
      nameAr: nameAr ?? this.nameAr,
      storedBytes: storedBytes ?? this.storedBytes,
      installedAt: installedAt ?? this.installedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (sourceId.present) {
      map['source_id'] = Variable<String>(sourceId.value);
    }
    if (nameAr.present) {
      map['name_ar'] = Variable<String>(nameAr.value);
    }
    if (storedBytes.present) {
      map['stored_bytes'] = Variable<int>(storedBytes.value);
    }
    if (installedAt.present) {
      map['installed_at'] = Variable<DateTime>(installedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TafsirPacksCompanion(')
          ..write('sourceId: $sourceId, ')
          ..write('nameAr: $nameAr, ')
          ..write('storedBytes: $storedBytes, ')
          ..write('installedAt: $installedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AdhkarCategoriesTable extends AdhkarCategories
    with TableInfo<$AdhkarCategoriesTable, AdhkarCategoryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AdhkarCategoriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _slugMeta = const VerificationMeta('slug');
  @override
  late final GeneratedColumn<String> slug = GeneratedColumn<String>(
    'slug',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _titleArMeta = const VerificationMeta(
    'titleAr',
  );
  @override
  late final GeneratedColumn<String> titleAr = GeneratedColumn<String>(
    'title_ar',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, slug, titleAr, sortOrder];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'adhkar_categories';
  @override
  VerificationContext validateIntegrity(
    Insertable<AdhkarCategoryRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('slug')) {
      context.handle(
        _slugMeta,
        slug.isAcceptableOrUnknown(data['slug']!, _slugMeta),
      );
    } else if (isInserting) {
      context.missing(_slugMeta);
    }
    if (data.containsKey('title_ar')) {
      context.handle(
        _titleArMeta,
        titleAr.isAcceptableOrUnknown(data['title_ar']!, _titleArMeta),
      );
    } else if (isInserting) {
      context.missing(_titleArMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    } else if (isInserting) {
      context.missing(_sortOrderMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AdhkarCategoryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AdhkarCategoryRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      slug: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}slug'],
      )!,
      titleAr: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title_ar'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
    );
  }

  @override
  $AdhkarCategoriesTable createAlias(String alias) {
    return $AdhkarCategoriesTable(attachedDatabase, alias);
  }
}

class AdhkarCategoryRow extends DataClass
    implements Insertable<AdhkarCategoryRow> {
  final int id;

  /// Stable name for code that targets one category: `morning`, `evening`.
  final String slug;
  final String titleAr;
  final int sortOrder;
  const AdhkarCategoryRow({
    required this.id,
    required this.slug,
    required this.titleAr,
    required this.sortOrder,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['slug'] = Variable<String>(slug);
    map['title_ar'] = Variable<String>(titleAr);
    map['sort_order'] = Variable<int>(sortOrder);
    return map;
  }

  AdhkarCategoriesCompanion toCompanion(bool nullToAbsent) {
    return AdhkarCategoriesCompanion(
      id: Value(id),
      slug: Value(slug),
      titleAr: Value(titleAr),
      sortOrder: Value(sortOrder),
    );
  }

  factory AdhkarCategoryRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AdhkarCategoryRow(
      id: serializer.fromJson<int>(json['id']),
      slug: serializer.fromJson<String>(json['slug']),
      titleAr: serializer.fromJson<String>(json['titleAr']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'slug': serializer.toJson<String>(slug),
      'titleAr': serializer.toJson<String>(titleAr),
      'sortOrder': serializer.toJson<int>(sortOrder),
    };
  }

  AdhkarCategoryRow copyWith({
    int? id,
    String? slug,
    String? titleAr,
    int? sortOrder,
  }) => AdhkarCategoryRow(
    id: id ?? this.id,
    slug: slug ?? this.slug,
    titleAr: titleAr ?? this.titleAr,
    sortOrder: sortOrder ?? this.sortOrder,
  );
  AdhkarCategoryRow copyWithCompanion(AdhkarCategoriesCompanion data) {
    return AdhkarCategoryRow(
      id: data.id.present ? data.id.value : this.id,
      slug: data.slug.present ? data.slug.value : this.slug,
      titleAr: data.titleAr.present ? data.titleAr.value : this.titleAr,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AdhkarCategoryRow(')
          ..write('id: $id, ')
          ..write('slug: $slug, ')
          ..write('titleAr: $titleAr, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, slug, titleAr, sortOrder);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AdhkarCategoryRow &&
          other.id == this.id &&
          other.slug == this.slug &&
          other.titleAr == this.titleAr &&
          other.sortOrder == this.sortOrder);
}

class AdhkarCategoriesCompanion extends UpdateCompanion<AdhkarCategoryRow> {
  final Value<int> id;
  final Value<String> slug;
  final Value<String> titleAr;
  final Value<int> sortOrder;
  const AdhkarCategoriesCompanion({
    this.id = const Value.absent(),
    this.slug = const Value.absent(),
    this.titleAr = const Value.absent(),
    this.sortOrder = const Value.absent(),
  });
  AdhkarCategoriesCompanion.insert({
    this.id = const Value.absent(),
    required String slug,
    required String titleAr,
    required int sortOrder,
  }) : slug = Value(slug),
       titleAr = Value(titleAr),
       sortOrder = Value(sortOrder);
  static Insertable<AdhkarCategoryRow> custom({
    Expression<int>? id,
    Expression<String>? slug,
    Expression<String>? titleAr,
    Expression<int>? sortOrder,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (slug != null) 'slug': slug,
      if (titleAr != null) 'title_ar': titleAr,
      if (sortOrder != null) 'sort_order': sortOrder,
    });
  }

  AdhkarCategoriesCompanion copyWith({
    Value<int>? id,
    Value<String>? slug,
    Value<String>? titleAr,
    Value<int>? sortOrder,
  }) {
    return AdhkarCategoriesCompanion(
      id: id ?? this.id,
      slug: slug ?? this.slug,
      titleAr: titleAr ?? this.titleAr,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (slug.present) {
      map['slug'] = Variable<String>(slug.value);
    }
    if (titleAr.present) {
      map['title_ar'] = Variable<String>(titleAr.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AdhkarCategoriesCompanion(')
          ..write('id: $id, ')
          ..write('slug: $slug, ')
          ..write('titleAr: $titleAr, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }
}

class $AdhkarItemsTable extends AdhkarItems
    with TableInfo<$AdhkarItemsTable, AdhkarItemRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AdhkarItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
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
      'REFERENCES adhkar_categories (id)',
    ),
  );
  static const VerificationMeta _titleArMeta = const VerificationMeta(
    'titleAr',
  );
  @override
  late final GeneratedColumn<String> titleAr = GeneratedColumn<String>(
    'title_ar',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _textArMeta = const VerificationMeta('textAr');
  @override
  late final GeneratedColumn<String> textAr = GeneratedColumn<String>(
    'text_ar',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _refSurahIdMeta = const VerificationMeta(
    'refSurahId',
  );
  @override
  late final GeneratedColumn<int> refSurahId = GeneratedColumn<int>(
    'ref_surah_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _refStartAyahMeta = const VerificationMeta(
    'refStartAyah',
  );
  @override
  late final GeneratedColumn<int> refStartAyah = GeneratedColumn<int>(
    'ref_start_ayah',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _refEndAyahMeta = const VerificationMeta(
    'refEndAyah',
  );
  @override
  late final GeneratedColumn<int> refEndAyah = GeneratedColumn<int>(
    'ref_end_ayah',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _referenceMeta = const VerificationMeta(
    'reference',
  );
  @override
  late final GeneratedColumn<String> reference = GeneratedColumn<String>(
    'reference',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _repeatTargetMeta = const VerificationMeta(
    'repeatTarget',
  );
  @override
  late final GeneratedColumn<int> repeatTarget = GeneratedColumn<int>(
    'repeat_target',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    categoryId,
    titleAr,
    textAr,
    refSurahId,
    refStartAyah,
    refEndAyah,
    reference,
    repeatTarget,
    sortOrder,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'adhkar_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<AdhkarItemRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryIdMeta);
    }
    if (data.containsKey('title_ar')) {
      context.handle(
        _titleArMeta,
        titleAr.isAcceptableOrUnknown(data['title_ar']!, _titleArMeta),
      );
    }
    if (data.containsKey('text_ar')) {
      context.handle(
        _textArMeta,
        textAr.isAcceptableOrUnknown(data['text_ar']!, _textArMeta),
      );
    }
    if (data.containsKey('ref_surah_id')) {
      context.handle(
        _refSurahIdMeta,
        refSurahId.isAcceptableOrUnknown(
          data['ref_surah_id']!,
          _refSurahIdMeta,
        ),
      );
    }
    if (data.containsKey('ref_start_ayah')) {
      context.handle(
        _refStartAyahMeta,
        refStartAyah.isAcceptableOrUnknown(
          data['ref_start_ayah']!,
          _refStartAyahMeta,
        ),
      );
    }
    if (data.containsKey('ref_end_ayah')) {
      context.handle(
        _refEndAyahMeta,
        refEndAyah.isAcceptableOrUnknown(
          data['ref_end_ayah']!,
          _refEndAyahMeta,
        ),
      );
    }
    if (data.containsKey('reference')) {
      context.handle(
        _referenceMeta,
        reference.isAcceptableOrUnknown(data['reference']!, _referenceMeta),
      );
    }
    if (data.containsKey('repeat_target')) {
      context.handle(
        _repeatTargetMeta,
        repeatTarget.isAcceptableOrUnknown(
          data['repeat_target']!,
          _repeatTargetMeta,
        ),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    } else if (isInserting) {
      context.missing(_sortOrderMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AdhkarItemRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AdhkarItemRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}category_id'],
      )!,
      titleAr: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title_ar'],
      ),
      textAr: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}text_ar'],
      ),
      refSurahId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ref_surah_id'],
      ),
      refStartAyah: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ref_start_ayah'],
      ),
      refEndAyah: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ref_end_ayah'],
      ),
      reference: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reference'],
      ),
      repeatTarget: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}repeat_target'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
    );
  }

  @override
  $AdhkarItemsTable createAlias(String alias) {
    return $AdhkarItemsTable(attachedDatabase, alias);
  }
}

class AdhkarItemRow extends DataClass implements Insertable<AdhkarItemRow> {
  final int id;
  final int categoryId;

  /// The occasion, or the name of the Quran passage.
  final String? titleAr;
  final String? textAr;

  /// A Quran passage instead of [textAr]: never store verse text here.
  final int? refSurahId;
  final int? refStartAyah;
  final int? refEndAyah;
  final String? reference;
  final int repeatTarget;
  final int sortOrder;
  const AdhkarItemRow({
    required this.id,
    required this.categoryId,
    this.titleAr,
    this.textAr,
    this.refSurahId,
    this.refStartAyah,
    this.refEndAyah,
    this.reference,
    required this.repeatTarget,
    required this.sortOrder,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['category_id'] = Variable<int>(categoryId);
    if (!nullToAbsent || titleAr != null) {
      map['title_ar'] = Variable<String>(titleAr);
    }
    if (!nullToAbsent || textAr != null) {
      map['text_ar'] = Variable<String>(textAr);
    }
    if (!nullToAbsent || refSurahId != null) {
      map['ref_surah_id'] = Variable<int>(refSurahId);
    }
    if (!nullToAbsent || refStartAyah != null) {
      map['ref_start_ayah'] = Variable<int>(refStartAyah);
    }
    if (!nullToAbsent || refEndAyah != null) {
      map['ref_end_ayah'] = Variable<int>(refEndAyah);
    }
    if (!nullToAbsent || reference != null) {
      map['reference'] = Variable<String>(reference);
    }
    map['repeat_target'] = Variable<int>(repeatTarget);
    map['sort_order'] = Variable<int>(sortOrder);
    return map;
  }

  AdhkarItemsCompanion toCompanion(bool nullToAbsent) {
    return AdhkarItemsCompanion(
      id: Value(id),
      categoryId: Value(categoryId),
      titleAr: titleAr == null && nullToAbsent
          ? const Value.absent()
          : Value(titleAr),
      textAr: textAr == null && nullToAbsent
          ? const Value.absent()
          : Value(textAr),
      refSurahId: refSurahId == null && nullToAbsent
          ? const Value.absent()
          : Value(refSurahId),
      refStartAyah: refStartAyah == null && nullToAbsent
          ? const Value.absent()
          : Value(refStartAyah),
      refEndAyah: refEndAyah == null && nullToAbsent
          ? const Value.absent()
          : Value(refEndAyah),
      reference: reference == null && nullToAbsent
          ? const Value.absent()
          : Value(reference),
      repeatTarget: Value(repeatTarget),
      sortOrder: Value(sortOrder),
    );
  }

  factory AdhkarItemRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AdhkarItemRow(
      id: serializer.fromJson<int>(json['id']),
      categoryId: serializer.fromJson<int>(json['categoryId']),
      titleAr: serializer.fromJson<String?>(json['titleAr']),
      textAr: serializer.fromJson<String?>(json['textAr']),
      refSurahId: serializer.fromJson<int?>(json['refSurahId']),
      refStartAyah: serializer.fromJson<int?>(json['refStartAyah']),
      refEndAyah: serializer.fromJson<int?>(json['refEndAyah']),
      reference: serializer.fromJson<String?>(json['reference']),
      repeatTarget: serializer.fromJson<int>(json['repeatTarget']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'categoryId': serializer.toJson<int>(categoryId),
      'titleAr': serializer.toJson<String?>(titleAr),
      'textAr': serializer.toJson<String?>(textAr),
      'refSurahId': serializer.toJson<int?>(refSurahId),
      'refStartAyah': serializer.toJson<int?>(refStartAyah),
      'refEndAyah': serializer.toJson<int?>(refEndAyah),
      'reference': serializer.toJson<String?>(reference),
      'repeatTarget': serializer.toJson<int>(repeatTarget),
      'sortOrder': serializer.toJson<int>(sortOrder),
    };
  }

  AdhkarItemRow copyWith({
    int? id,
    int? categoryId,
    Value<String?> titleAr = const Value.absent(),
    Value<String?> textAr = const Value.absent(),
    Value<int?> refSurahId = const Value.absent(),
    Value<int?> refStartAyah = const Value.absent(),
    Value<int?> refEndAyah = const Value.absent(),
    Value<String?> reference = const Value.absent(),
    int? repeatTarget,
    int? sortOrder,
  }) => AdhkarItemRow(
    id: id ?? this.id,
    categoryId: categoryId ?? this.categoryId,
    titleAr: titleAr.present ? titleAr.value : this.titleAr,
    textAr: textAr.present ? textAr.value : this.textAr,
    refSurahId: refSurahId.present ? refSurahId.value : this.refSurahId,
    refStartAyah: refStartAyah.present ? refStartAyah.value : this.refStartAyah,
    refEndAyah: refEndAyah.present ? refEndAyah.value : this.refEndAyah,
    reference: reference.present ? reference.value : this.reference,
    repeatTarget: repeatTarget ?? this.repeatTarget,
    sortOrder: sortOrder ?? this.sortOrder,
  );
  AdhkarItemRow copyWithCompanion(AdhkarItemsCompanion data) {
    return AdhkarItemRow(
      id: data.id.present ? data.id.value : this.id,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      titleAr: data.titleAr.present ? data.titleAr.value : this.titleAr,
      textAr: data.textAr.present ? data.textAr.value : this.textAr,
      refSurahId: data.refSurahId.present
          ? data.refSurahId.value
          : this.refSurahId,
      refStartAyah: data.refStartAyah.present
          ? data.refStartAyah.value
          : this.refStartAyah,
      refEndAyah: data.refEndAyah.present
          ? data.refEndAyah.value
          : this.refEndAyah,
      reference: data.reference.present ? data.reference.value : this.reference,
      repeatTarget: data.repeatTarget.present
          ? data.repeatTarget.value
          : this.repeatTarget,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AdhkarItemRow(')
          ..write('id: $id, ')
          ..write('categoryId: $categoryId, ')
          ..write('titleAr: $titleAr, ')
          ..write('textAr: $textAr, ')
          ..write('refSurahId: $refSurahId, ')
          ..write('refStartAyah: $refStartAyah, ')
          ..write('refEndAyah: $refEndAyah, ')
          ..write('reference: $reference, ')
          ..write('repeatTarget: $repeatTarget, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    categoryId,
    titleAr,
    textAr,
    refSurahId,
    refStartAyah,
    refEndAyah,
    reference,
    repeatTarget,
    sortOrder,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AdhkarItemRow &&
          other.id == this.id &&
          other.categoryId == this.categoryId &&
          other.titleAr == this.titleAr &&
          other.textAr == this.textAr &&
          other.refSurahId == this.refSurahId &&
          other.refStartAyah == this.refStartAyah &&
          other.refEndAyah == this.refEndAyah &&
          other.reference == this.reference &&
          other.repeatTarget == this.repeatTarget &&
          other.sortOrder == this.sortOrder);
}

class AdhkarItemsCompanion extends UpdateCompanion<AdhkarItemRow> {
  final Value<int> id;
  final Value<int> categoryId;
  final Value<String?> titleAr;
  final Value<String?> textAr;
  final Value<int?> refSurahId;
  final Value<int?> refStartAyah;
  final Value<int?> refEndAyah;
  final Value<String?> reference;
  final Value<int> repeatTarget;
  final Value<int> sortOrder;
  const AdhkarItemsCompanion({
    this.id = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.titleAr = const Value.absent(),
    this.textAr = const Value.absent(),
    this.refSurahId = const Value.absent(),
    this.refStartAyah = const Value.absent(),
    this.refEndAyah = const Value.absent(),
    this.reference = const Value.absent(),
    this.repeatTarget = const Value.absent(),
    this.sortOrder = const Value.absent(),
  });
  AdhkarItemsCompanion.insert({
    this.id = const Value.absent(),
    required int categoryId,
    this.titleAr = const Value.absent(),
    this.textAr = const Value.absent(),
    this.refSurahId = const Value.absent(),
    this.refStartAyah = const Value.absent(),
    this.refEndAyah = const Value.absent(),
    this.reference = const Value.absent(),
    this.repeatTarget = const Value.absent(),
    required int sortOrder,
  }) : categoryId = Value(categoryId),
       sortOrder = Value(sortOrder);
  static Insertable<AdhkarItemRow> custom({
    Expression<int>? id,
    Expression<int>? categoryId,
    Expression<String>? titleAr,
    Expression<String>? textAr,
    Expression<int>? refSurahId,
    Expression<int>? refStartAyah,
    Expression<int>? refEndAyah,
    Expression<String>? reference,
    Expression<int>? repeatTarget,
    Expression<int>? sortOrder,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (categoryId != null) 'category_id': categoryId,
      if (titleAr != null) 'title_ar': titleAr,
      if (textAr != null) 'text_ar': textAr,
      if (refSurahId != null) 'ref_surah_id': refSurahId,
      if (refStartAyah != null) 'ref_start_ayah': refStartAyah,
      if (refEndAyah != null) 'ref_end_ayah': refEndAyah,
      if (reference != null) 'reference': reference,
      if (repeatTarget != null) 'repeat_target': repeatTarget,
      if (sortOrder != null) 'sort_order': sortOrder,
    });
  }

  AdhkarItemsCompanion copyWith({
    Value<int>? id,
    Value<int>? categoryId,
    Value<String?>? titleAr,
    Value<String?>? textAr,
    Value<int?>? refSurahId,
    Value<int?>? refStartAyah,
    Value<int?>? refEndAyah,
    Value<String?>? reference,
    Value<int>? repeatTarget,
    Value<int>? sortOrder,
  }) {
    return AdhkarItemsCompanion(
      id: id ?? this.id,
      categoryId: categoryId ?? this.categoryId,
      titleAr: titleAr ?? this.titleAr,
      textAr: textAr ?? this.textAr,
      refSurahId: refSurahId ?? this.refSurahId,
      refStartAyah: refStartAyah ?? this.refStartAyah,
      refEndAyah: refEndAyah ?? this.refEndAyah,
      reference: reference ?? this.reference,
      repeatTarget: repeatTarget ?? this.repeatTarget,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<int>(categoryId.value);
    }
    if (titleAr.present) {
      map['title_ar'] = Variable<String>(titleAr.value);
    }
    if (textAr.present) {
      map['text_ar'] = Variable<String>(textAr.value);
    }
    if (refSurahId.present) {
      map['ref_surah_id'] = Variable<int>(refSurahId.value);
    }
    if (refStartAyah.present) {
      map['ref_start_ayah'] = Variable<int>(refStartAyah.value);
    }
    if (refEndAyah.present) {
      map['ref_end_ayah'] = Variable<int>(refEndAyah.value);
    }
    if (reference.present) {
      map['reference'] = Variable<String>(reference.value);
    }
    if (repeatTarget.present) {
      map['repeat_target'] = Variable<int>(repeatTarget.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AdhkarItemsCompanion(')
          ..write('id: $id, ')
          ..write('categoryId: $categoryId, ')
          ..write('titleAr: $titleAr, ')
          ..write('textAr: $textAr, ')
          ..write('refSurahId: $refSurahId, ')
          ..write('refStartAyah: $refStartAyah, ')
          ..write('refEndAyah: $refEndAyah, ')
          ..write('reference: $reference, ')
          ..write('repeatTarget: $repeatTarget, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }
}

class $AdhkarDailyProgressTable extends AdhkarDailyProgress
    with TableInfo<$AdhkarDailyProgressTable, AdhkarProgressRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AdhkarDailyProgressTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _dateKeyMeta = const VerificationMeta(
    'dateKey',
  );
  @override
  late final GeneratedColumn<String> dateKey = GeneratedColumn<String>(
    'date_key',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 10,
      maxTextLength: 10,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _itemIdMeta = const VerificationMeta('itemId');
  @override
  late final GeneratedColumn<int> itemId = GeneratedColumn<int>(
    'item_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _currentCountMeta = const VerificationMeta(
    'currentCount',
  );
  @override
  late final GeneratedColumn<int> currentCount = GeneratedColumn<int>(
    'current_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _completedMeta = const VerificationMeta(
    'completed',
  );
  @override
  late final GeneratedColumn<bool> completed = GeneratedColumn<bool>(
    'completed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("completed" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    dateKey,
    itemId,
    currentCount,
    completed,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'adhkar_daily_progress';
  @override
  VerificationContext validateIntegrity(
    Insertable<AdhkarProgressRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('date_key')) {
      context.handle(
        _dateKeyMeta,
        dateKey.isAcceptableOrUnknown(data['date_key']!, _dateKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_dateKeyMeta);
    }
    if (data.containsKey('item_id')) {
      context.handle(
        _itemIdMeta,
        itemId.isAcceptableOrUnknown(data['item_id']!, _itemIdMeta),
      );
    } else if (isInserting) {
      context.missing(_itemIdMeta);
    }
    if (data.containsKey('current_count')) {
      context.handle(
        _currentCountMeta,
        currentCount.isAcceptableOrUnknown(
          data['current_count']!,
          _currentCountMeta,
        ),
      );
    }
    if (data.containsKey('completed')) {
      context.handle(
        _completedMeta,
        completed.isAcceptableOrUnknown(data['completed']!, _completedMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {dateKey, itemId};
  @override
  AdhkarProgressRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AdhkarProgressRow(
      dateKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date_key'],
      )!,
      itemId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}item_id'],
      )!,
      currentCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}current_count'],
      )!,
      completed: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}completed'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $AdhkarDailyProgressTable createAlias(String alias) {
    return $AdhkarDailyProgressTable(attachedDatabase, alias);
  }
}

class AdhkarProgressRow extends DataClass
    implements Insertable<AdhkarProgressRow> {
  /// Local date as `YYYY-MM-DD`, see `dateKeyOf`.
  final String dateKey;

  /// An `AdhkarItems.id`. Not a foreign key: restoring a backup must work
  /// before the content has been imported.
  final int itemId;
  final int currentCount;
  final bool completed;
  final DateTime updatedAt;
  const AdhkarProgressRow({
    required this.dateKey,
    required this.itemId,
    required this.currentCount,
    required this.completed,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['date_key'] = Variable<String>(dateKey);
    map['item_id'] = Variable<int>(itemId);
    map['current_count'] = Variable<int>(currentCount);
    map['completed'] = Variable<bool>(completed);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  AdhkarDailyProgressCompanion toCompanion(bool nullToAbsent) {
    return AdhkarDailyProgressCompanion(
      dateKey: Value(dateKey),
      itemId: Value(itemId),
      currentCount: Value(currentCount),
      completed: Value(completed),
      updatedAt: Value(updatedAt),
    );
  }

  factory AdhkarProgressRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AdhkarProgressRow(
      dateKey: serializer.fromJson<String>(json['dateKey']),
      itemId: serializer.fromJson<int>(json['itemId']),
      currentCount: serializer.fromJson<int>(json['currentCount']),
      completed: serializer.fromJson<bool>(json['completed']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'dateKey': serializer.toJson<String>(dateKey),
      'itemId': serializer.toJson<int>(itemId),
      'currentCount': serializer.toJson<int>(currentCount),
      'completed': serializer.toJson<bool>(completed),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  AdhkarProgressRow copyWith({
    String? dateKey,
    int? itemId,
    int? currentCount,
    bool? completed,
    DateTime? updatedAt,
  }) => AdhkarProgressRow(
    dateKey: dateKey ?? this.dateKey,
    itemId: itemId ?? this.itemId,
    currentCount: currentCount ?? this.currentCount,
    completed: completed ?? this.completed,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  AdhkarProgressRow copyWithCompanion(AdhkarDailyProgressCompanion data) {
    return AdhkarProgressRow(
      dateKey: data.dateKey.present ? data.dateKey.value : this.dateKey,
      itemId: data.itemId.present ? data.itemId.value : this.itemId,
      currentCount: data.currentCount.present
          ? data.currentCount.value
          : this.currentCount,
      completed: data.completed.present ? data.completed.value : this.completed,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AdhkarProgressRow(')
          ..write('dateKey: $dateKey, ')
          ..write('itemId: $itemId, ')
          ..write('currentCount: $currentCount, ')
          ..write('completed: $completed, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(dateKey, itemId, currentCount, completed, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AdhkarProgressRow &&
          other.dateKey == this.dateKey &&
          other.itemId == this.itemId &&
          other.currentCount == this.currentCount &&
          other.completed == this.completed &&
          other.updatedAt == this.updatedAt);
}

class AdhkarDailyProgressCompanion extends UpdateCompanion<AdhkarProgressRow> {
  final Value<String> dateKey;
  final Value<int> itemId;
  final Value<int> currentCount;
  final Value<bool> completed;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const AdhkarDailyProgressCompanion({
    this.dateKey = const Value.absent(),
    this.itemId = const Value.absent(),
    this.currentCount = const Value.absent(),
    this.completed = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AdhkarDailyProgressCompanion.insert({
    required String dateKey,
    required int itemId,
    this.currentCount = const Value.absent(),
    this.completed = const Value.absent(),
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : dateKey = Value(dateKey),
       itemId = Value(itemId),
       updatedAt = Value(updatedAt);
  static Insertable<AdhkarProgressRow> custom({
    Expression<String>? dateKey,
    Expression<int>? itemId,
    Expression<int>? currentCount,
    Expression<bool>? completed,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (dateKey != null) 'date_key': dateKey,
      if (itemId != null) 'item_id': itemId,
      if (currentCount != null) 'current_count': currentCount,
      if (completed != null) 'completed': completed,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AdhkarDailyProgressCompanion copyWith({
    Value<String>? dateKey,
    Value<int>? itemId,
    Value<int>? currentCount,
    Value<bool>? completed,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return AdhkarDailyProgressCompanion(
      dateKey: dateKey ?? this.dateKey,
      itemId: itemId ?? this.itemId,
      currentCount: currentCount ?? this.currentCount,
      completed: completed ?? this.completed,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (dateKey.present) {
      map['date_key'] = Variable<String>(dateKey.value);
    }
    if (itemId.present) {
      map['item_id'] = Variable<int>(itemId.value);
    }
    if (currentCount.present) {
      map['current_count'] = Variable<int>(currentCount.value);
    }
    if (completed.present) {
      map['completed'] = Variable<bool>(completed.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AdhkarDailyProgressCompanion(')
          ..write('dateKey: $dateKey, ')
          ..write('itemId: $itemId, ')
          ..write('currentCount: $currentCount, ')
          ..write('completed: $completed, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TasbihSessionsTable extends TasbihSessions
    with TableInfo<$TasbihSessionsTable, TasbihSessionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TasbihSessionsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  @override
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
    'label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetMeta = const VerificationMeta('target');
  @override
  late final GeneratedColumn<int> target = GeneratedColumn<int>(
    'target',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(33),
  );
  static const VerificationMeta _currentCountMeta = const VerificationMeta(
    'currentCount',
  );
  @override
  late final GeneratedColumn<int> currentCount = GeneratedColumn<int>(
    'current_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _totalLifetimeCountMeta =
      const VerificationMeta('totalLifetimeCount');
  @override
  late final GeneratedColumn<int> totalLifetimeCount = GeneratedColumn<int>(
    'total_lifetime_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _isActiveMeta = const VerificationMeta(
    'isActive',
  );
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
    'is_active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_active" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    label,
    target,
    currentCount,
    totalLifetimeCount,
    isActive,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tasbih_sessions';
  @override
  VerificationContext validateIntegrity(
    Insertable<TasbihSessionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    } else if (isInserting) {
      context.missing(_labelMeta);
    }
    if (data.containsKey('target')) {
      context.handle(
        _targetMeta,
        target.isAcceptableOrUnknown(data['target']!, _targetMeta),
      );
    }
    if (data.containsKey('current_count')) {
      context.handle(
        _currentCountMeta,
        currentCount.isAcceptableOrUnknown(
          data['current_count']!,
          _currentCountMeta,
        ),
      );
    }
    if (data.containsKey('total_lifetime_count')) {
      context.handle(
        _totalLifetimeCountMeta,
        totalLifetimeCount.isAcceptableOrUnknown(
          data['total_lifetime_count']!,
          _totalLifetimeCountMeta,
        ),
      );
    }
    if (data.containsKey('is_active')) {
      context.handle(
        _isActiveMeta,
        isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TasbihSessionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TasbihSessionRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      )!,
      target: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target'],
      )!,
      currentCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}current_count'],
      )!,
      totalLifetimeCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_lifetime_count'],
      )!,
      isActive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_active'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $TasbihSessionsTable createAlias(String alias) {
    return $TasbihSessionsTable(attachedDatabase, alias);
  }
}

class TasbihSessionRow extends DataClass
    implements Insertable<TasbihSessionRow> {
  final int id;
  final String label;

  /// 33, 99, or 0 for an open count.
  final int target;
  final int currentCount;
  final int totalLifetimeCount;

  /// The phrase shown when the tasbih opens. At most one row.
  final bool isActive;
  final DateTime updatedAt;
  const TasbihSessionRow({
    required this.id,
    required this.label,
    required this.target,
    required this.currentCount,
    required this.totalLifetimeCount,
    required this.isActive,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['label'] = Variable<String>(label);
    map['target'] = Variable<int>(target);
    map['current_count'] = Variable<int>(currentCount);
    map['total_lifetime_count'] = Variable<int>(totalLifetimeCount);
    map['is_active'] = Variable<bool>(isActive);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  TasbihSessionsCompanion toCompanion(bool nullToAbsent) {
    return TasbihSessionsCompanion(
      id: Value(id),
      label: Value(label),
      target: Value(target),
      currentCount: Value(currentCount),
      totalLifetimeCount: Value(totalLifetimeCount),
      isActive: Value(isActive),
      updatedAt: Value(updatedAt),
    );
  }

  factory TasbihSessionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TasbihSessionRow(
      id: serializer.fromJson<int>(json['id']),
      label: serializer.fromJson<String>(json['label']),
      target: serializer.fromJson<int>(json['target']),
      currentCount: serializer.fromJson<int>(json['currentCount']),
      totalLifetimeCount: serializer.fromJson<int>(json['totalLifetimeCount']),
      isActive: serializer.fromJson<bool>(json['isActive']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'label': serializer.toJson<String>(label),
      'target': serializer.toJson<int>(target),
      'currentCount': serializer.toJson<int>(currentCount),
      'totalLifetimeCount': serializer.toJson<int>(totalLifetimeCount),
      'isActive': serializer.toJson<bool>(isActive),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  TasbihSessionRow copyWith({
    int? id,
    String? label,
    int? target,
    int? currentCount,
    int? totalLifetimeCount,
    bool? isActive,
    DateTime? updatedAt,
  }) => TasbihSessionRow(
    id: id ?? this.id,
    label: label ?? this.label,
    target: target ?? this.target,
    currentCount: currentCount ?? this.currentCount,
    totalLifetimeCount: totalLifetimeCount ?? this.totalLifetimeCount,
    isActive: isActive ?? this.isActive,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  TasbihSessionRow copyWithCompanion(TasbihSessionsCompanion data) {
    return TasbihSessionRow(
      id: data.id.present ? data.id.value : this.id,
      label: data.label.present ? data.label.value : this.label,
      target: data.target.present ? data.target.value : this.target,
      currentCount: data.currentCount.present
          ? data.currentCount.value
          : this.currentCount,
      totalLifetimeCount: data.totalLifetimeCount.present
          ? data.totalLifetimeCount.value
          : this.totalLifetimeCount,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TasbihSessionRow(')
          ..write('id: $id, ')
          ..write('label: $label, ')
          ..write('target: $target, ')
          ..write('currentCount: $currentCount, ')
          ..write('totalLifetimeCount: $totalLifetimeCount, ')
          ..write('isActive: $isActive, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    label,
    target,
    currentCount,
    totalLifetimeCount,
    isActive,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TasbihSessionRow &&
          other.id == this.id &&
          other.label == this.label &&
          other.target == this.target &&
          other.currentCount == this.currentCount &&
          other.totalLifetimeCount == this.totalLifetimeCount &&
          other.isActive == this.isActive &&
          other.updatedAt == this.updatedAt);
}

class TasbihSessionsCompanion extends UpdateCompanion<TasbihSessionRow> {
  final Value<int> id;
  final Value<String> label;
  final Value<int> target;
  final Value<int> currentCount;
  final Value<int> totalLifetimeCount;
  final Value<bool> isActive;
  final Value<DateTime> updatedAt;
  const TasbihSessionsCompanion({
    this.id = const Value.absent(),
    this.label = const Value.absent(),
    this.target = const Value.absent(),
    this.currentCount = const Value.absent(),
    this.totalLifetimeCount = const Value.absent(),
    this.isActive = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  TasbihSessionsCompanion.insert({
    this.id = const Value.absent(),
    required String label,
    this.target = const Value.absent(),
    this.currentCount = const Value.absent(),
    this.totalLifetimeCount = const Value.absent(),
    this.isActive = const Value.absent(),
    required DateTime updatedAt,
  }) : label = Value(label),
       updatedAt = Value(updatedAt);
  static Insertable<TasbihSessionRow> custom({
    Expression<int>? id,
    Expression<String>? label,
    Expression<int>? target,
    Expression<int>? currentCount,
    Expression<int>? totalLifetimeCount,
    Expression<bool>? isActive,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (label != null) 'label': label,
      if (target != null) 'target': target,
      if (currentCount != null) 'current_count': currentCount,
      if (totalLifetimeCount != null)
        'total_lifetime_count': totalLifetimeCount,
      if (isActive != null) 'is_active': isActive,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  TasbihSessionsCompanion copyWith({
    Value<int>? id,
    Value<String>? label,
    Value<int>? target,
    Value<int>? currentCount,
    Value<int>? totalLifetimeCount,
    Value<bool>? isActive,
    Value<DateTime>? updatedAt,
  }) {
    return TasbihSessionsCompanion(
      id: id ?? this.id,
      label: label ?? this.label,
      target: target ?? this.target,
      currentCount: currentCount ?? this.currentCount,
      totalLifetimeCount: totalLifetimeCount ?? this.totalLifetimeCount,
      isActive: isActive ?? this.isActive,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (target.present) {
      map['target'] = Variable<int>(target.value);
    }
    if (currentCount.present) {
      map['current_count'] = Variable<int>(currentCount.value);
    }
    if (totalLifetimeCount.present) {
      map['total_lifetime_count'] = Variable<int>(totalLifetimeCount.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TasbihSessionsCompanion(')
          ..write('id: $id, ')
          ..write('label: $label, ')
          ..write('target: $target, ')
          ..write('currentCount: $currentCount, ')
          ..write('totalLifetimeCount: $totalLifetimeCount, ')
          ..write('isActive: $isActive, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $DuasTable extends Duas with TableInfo<$DuasTable, DuaRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DuasTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleArMeta = const VerificationMeta(
    'titleAr',
  );
  @override
  late final GeneratedColumn<String> titleAr = GeneratedColumn<String>(
    'title_ar',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _textArMeta = const VerificationMeta('textAr');
  @override
  late final GeneratedColumn<String> textAr = GeneratedColumn<String>(
    'text_ar',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _refSurahIdMeta = const VerificationMeta(
    'refSurahId',
  );
  @override
  late final GeneratedColumn<int> refSurahId = GeneratedColumn<int>(
    'ref_surah_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _refStartAyahMeta = const VerificationMeta(
    'refStartAyah',
  );
  @override
  late final GeneratedColumn<int> refStartAyah = GeneratedColumn<int>(
    'ref_start_ayah',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _refEndAyahMeta = const VerificationMeta(
    'refEndAyah',
  );
  @override
  late final GeneratedColumn<int> refEndAyah = GeneratedColumn<int>(
    'ref_end_ayah',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _referenceMeta = const VerificationMeta(
    'reference',
  );
  @override
  late final GeneratedColumn<String> reference = GeneratedColumn<String>(
    'reference',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isFavoriteMeta = const VerificationMeta(
    'isFavorite',
  );
  @override
  late final GeneratedColumn<bool> isFavorite = GeneratedColumn<bool>(
    'is_favorite',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_favorite" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    category,
    titleAr,
    textAr,
    refSurahId,
    refStartAyah,
    refEndAyah,
    reference,
    isFavorite,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'duas';
  @override
  VerificationContext validateIntegrity(
    Insertable<DuaRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('title_ar')) {
      context.handle(
        _titleArMeta,
        titleAr.isAcceptableOrUnknown(data['title_ar']!, _titleArMeta),
      );
    }
    if (data.containsKey('text_ar')) {
      context.handle(
        _textArMeta,
        textAr.isAcceptableOrUnknown(data['text_ar']!, _textArMeta),
      );
    }
    if (data.containsKey('ref_surah_id')) {
      context.handle(
        _refSurahIdMeta,
        refSurahId.isAcceptableOrUnknown(
          data['ref_surah_id']!,
          _refSurahIdMeta,
        ),
      );
    }
    if (data.containsKey('ref_start_ayah')) {
      context.handle(
        _refStartAyahMeta,
        refStartAyah.isAcceptableOrUnknown(
          data['ref_start_ayah']!,
          _refStartAyahMeta,
        ),
      );
    }
    if (data.containsKey('ref_end_ayah')) {
      context.handle(
        _refEndAyahMeta,
        refEndAyah.isAcceptableOrUnknown(
          data['ref_end_ayah']!,
          _refEndAyahMeta,
        ),
      );
    }
    if (data.containsKey('reference')) {
      context.handle(
        _referenceMeta,
        reference.isAcceptableOrUnknown(data['reference']!, _referenceMeta),
      );
    }
    if (data.containsKey('is_favorite')) {
      context.handle(
        _isFavoriteMeta,
        isFavorite.isAcceptableOrUnknown(data['is_favorite']!, _isFavoriteMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DuaRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DuaRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      titleAr: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title_ar'],
      ),
      textAr: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}text_ar'],
      ),
      refSurahId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ref_surah_id'],
      ),
      refStartAyah: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ref_start_ayah'],
      ),
      refEndAyah: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ref_end_ayah'],
      ),
      reference: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reference'],
      ),
      isFavorite: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_favorite'],
      )!,
    );
  }

  @override
  $DuasTable createAlias(String alias) {
    return $DuasTable(attachedDatabase, alias);
  }
}

class DuaRow extends DataClass implements Insertable<DuaRow> {
  final int id;
  final String category;
  final String? titleAr;
  final String? textAr;

  /// A Quran passage instead of [textAr]: never store verse text here.
  final int? refSurahId;
  final int? refStartAyah;
  final int? refEndAyah;
  final String? reference;
  final bool isFavorite;
  const DuaRow({
    required this.id,
    required this.category,
    this.titleAr,
    this.textAr,
    this.refSurahId,
    this.refStartAyah,
    this.refEndAyah,
    this.reference,
    required this.isFavorite,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['category'] = Variable<String>(category);
    if (!nullToAbsent || titleAr != null) {
      map['title_ar'] = Variable<String>(titleAr);
    }
    if (!nullToAbsent || textAr != null) {
      map['text_ar'] = Variable<String>(textAr);
    }
    if (!nullToAbsent || refSurahId != null) {
      map['ref_surah_id'] = Variable<int>(refSurahId);
    }
    if (!nullToAbsent || refStartAyah != null) {
      map['ref_start_ayah'] = Variable<int>(refStartAyah);
    }
    if (!nullToAbsent || refEndAyah != null) {
      map['ref_end_ayah'] = Variable<int>(refEndAyah);
    }
    if (!nullToAbsent || reference != null) {
      map['reference'] = Variable<String>(reference);
    }
    map['is_favorite'] = Variable<bool>(isFavorite);
    return map;
  }

  DuasCompanion toCompanion(bool nullToAbsent) {
    return DuasCompanion(
      id: Value(id),
      category: Value(category),
      titleAr: titleAr == null && nullToAbsent
          ? const Value.absent()
          : Value(titleAr),
      textAr: textAr == null && nullToAbsent
          ? const Value.absent()
          : Value(textAr),
      refSurahId: refSurahId == null && nullToAbsent
          ? const Value.absent()
          : Value(refSurahId),
      refStartAyah: refStartAyah == null && nullToAbsent
          ? const Value.absent()
          : Value(refStartAyah),
      refEndAyah: refEndAyah == null && nullToAbsent
          ? const Value.absent()
          : Value(refEndAyah),
      reference: reference == null && nullToAbsent
          ? const Value.absent()
          : Value(reference),
      isFavorite: Value(isFavorite),
    );
  }

  factory DuaRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DuaRow(
      id: serializer.fromJson<int>(json['id']),
      category: serializer.fromJson<String>(json['category']),
      titleAr: serializer.fromJson<String?>(json['titleAr']),
      textAr: serializer.fromJson<String?>(json['textAr']),
      refSurahId: serializer.fromJson<int?>(json['refSurahId']),
      refStartAyah: serializer.fromJson<int?>(json['refStartAyah']),
      refEndAyah: serializer.fromJson<int?>(json['refEndAyah']),
      reference: serializer.fromJson<String?>(json['reference']),
      isFavorite: serializer.fromJson<bool>(json['isFavorite']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'category': serializer.toJson<String>(category),
      'titleAr': serializer.toJson<String?>(titleAr),
      'textAr': serializer.toJson<String?>(textAr),
      'refSurahId': serializer.toJson<int?>(refSurahId),
      'refStartAyah': serializer.toJson<int?>(refStartAyah),
      'refEndAyah': serializer.toJson<int?>(refEndAyah),
      'reference': serializer.toJson<String?>(reference),
      'isFavorite': serializer.toJson<bool>(isFavorite),
    };
  }

  DuaRow copyWith({
    int? id,
    String? category,
    Value<String?> titleAr = const Value.absent(),
    Value<String?> textAr = const Value.absent(),
    Value<int?> refSurahId = const Value.absent(),
    Value<int?> refStartAyah = const Value.absent(),
    Value<int?> refEndAyah = const Value.absent(),
    Value<String?> reference = const Value.absent(),
    bool? isFavorite,
  }) => DuaRow(
    id: id ?? this.id,
    category: category ?? this.category,
    titleAr: titleAr.present ? titleAr.value : this.titleAr,
    textAr: textAr.present ? textAr.value : this.textAr,
    refSurahId: refSurahId.present ? refSurahId.value : this.refSurahId,
    refStartAyah: refStartAyah.present ? refStartAyah.value : this.refStartAyah,
    refEndAyah: refEndAyah.present ? refEndAyah.value : this.refEndAyah,
    reference: reference.present ? reference.value : this.reference,
    isFavorite: isFavorite ?? this.isFavorite,
  );
  DuaRow copyWithCompanion(DuasCompanion data) {
    return DuaRow(
      id: data.id.present ? data.id.value : this.id,
      category: data.category.present ? data.category.value : this.category,
      titleAr: data.titleAr.present ? data.titleAr.value : this.titleAr,
      textAr: data.textAr.present ? data.textAr.value : this.textAr,
      refSurahId: data.refSurahId.present
          ? data.refSurahId.value
          : this.refSurahId,
      refStartAyah: data.refStartAyah.present
          ? data.refStartAyah.value
          : this.refStartAyah,
      refEndAyah: data.refEndAyah.present
          ? data.refEndAyah.value
          : this.refEndAyah,
      reference: data.reference.present ? data.reference.value : this.reference,
      isFavorite: data.isFavorite.present
          ? data.isFavorite.value
          : this.isFavorite,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DuaRow(')
          ..write('id: $id, ')
          ..write('category: $category, ')
          ..write('titleAr: $titleAr, ')
          ..write('textAr: $textAr, ')
          ..write('refSurahId: $refSurahId, ')
          ..write('refStartAyah: $refStartAyah, ')
          ..write('refEndAyah: $refEndAyah, ')
          ..write('reference: $reference, ')
          ..write('isFavorite: $isFavorite')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    category,
    titleAr,
    textAr,
    refSurahId,
    refStartAyah,
    refEndAyah,
    reference,
    isFavorite,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DuaRow &&
          other.id == this.id &&
          other.category == this.category &&
          other.titleAr == this.titleAr &&
          other.textAr == this.textAr &&
          other.refSurahId == this.refSurahId &&
          other.refStartAyah == this.refStartAyah &&
          other.refEndAyah == this.refEndAyah &&
          other.reference == this.reference &&
          other.isFavorite == this.isFavorite);
}

class DuasCompanion extends UpdateCompanion<DuaRow> {
  final Value<int> id;
  final Value<String> category;
  final Value<String?> titleAr;
  final Value<String?> textAr;
  final Value<int?> refSurahId;
  final Value<int?> refStartAyah;
  final Value<int?> refEndAyah;
  final Value<String?> reference;
  final Value<bool> isFavorite;
  const DuasCompanion({
    this.id = const Value.absent(),
    this.category = const Value.absent(),
    this.titleAr = const Value.absent(),
    this.textAr = const Value.absent(),
    this.refSurahId = const Value.absent(),
    this.refStartAyah = const Value.absent(),
    this.refEndAyah = const Value.absent(),
    this.reference = const Value.absent(),
    this.isFavorite = const Value.absent(),
  });
  DuasCompanion.insert({
    this.id = const Value.absent(),
    required String category,
    this.titleAr = const Value.absent(),
    this.textAr = const Value.absent(),
    this.refSurahId = const Value.absent(),
    this.refStartAyah = const Value.absent(),
    this.refEndAyah = const Value.absent(),
    this.reference = const Value.absent(),
    this.isFavorite = const Value.absent(),
  }) : category = Value(category);
  static Insertable<DuaRow> custom({
    Expression<int>? id,
    Expression<String>? category,
    Expression<String>? titleAr,
    Expression<String>? textAr,
    Expression<int>? refSurahId,
    Expression<int>? refStartAyah,
    Expression<int>? refEndAyah,
    Expression<String>? reference,
    Expression<bool>? isFavorite,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (category != null) 'category': category,
      if (titleAr != null) 'title_ar': titleAr,
      if (textAr != null) 'text_ar': textAr,
      if (refSurahId != null) 'ref_surah_id': refSurahId,
      if (refStartAyah != null) 'ref_start_ayah': refStartAyah,
      if (refEndAyah != null) 'ref_end_ayah': refEndAyah,
      if (reference != null) 'reference': reference,
      if (isFavorite != null) 'is_favorite': isFavorite,
    });
  }

  DuasCompanion copyWith({
    Value<int>? id,
    Value<String>? category,
    Value<String?>? titleAr,
    Value<String?>? textAr,
    Value<int?>? refSurahId,
    Value<int?>? refStartAyah,
    Value<int?>? refEndAyah,
    Value<String?>? reference,
    Value<bool>? isFavorite,
  }) {
    return DuasCompanion(
      id: id ?? this.id,
      category: category ?? this.category,
      titleAr: titleAr ?? this.titleAr,
      textAr: textAr ?? this.textAr,
      refSurahId: refSurahId ?? this.refSurahId,
      refStartAyah: refStartAyah ?? this.refStartAyah,
      refEndAyah: refEndAyah ?? this.refEndAyah,
      reference: reference ?? this.reference,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (titleAr.present) {
      map['title_ar'] = Variable<String>(titleAr.value);
    }
    if (textAr.present) {
      map['text_ar'] = Variable<String>(textAr.value);
    }
    if (refSurahId.present) {
      map['ref_surah_id'] = Variable<int>(refSurahId.value);
    }
    if (refStartAyah.present) {
      map['ref_start_ayah'] = Variable<int>(refStartAyah.value);
    }
    if (refEndAyah.present) {
      map['ref_end_ayah'] = Variable<int>(refEndAyah.value);
    }
    if (reference.present) {
      map['reference'] = Variable<String>(reference.value);
    }
    if (isFavorite.present) {
      map['is_favorite'] = Variable<bool>(isFavorite.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DuasCompanion(')
          ..write('id: $id, ')
          ..write('category: $category, ')
          ..write('titleAr: $titleAr, ')
          ..write('textAr: $textAr, ')
          ..write('refSurahId: $refSurahId, ')
          ..write('refStartAyah: $refStartAyah, ')
          ..write('refEndAyah: $refEndAyah, ')
          ..write('reference: $reference, ')
          ..write('isFavorite: $isFavorite')
          ..write(')'))
        .toString();
  }
}

class $FiqhEntriesTable extends FiqhEntries
    with TableInfo<$FiqhEntriesTable, FiqhEntryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FiqhEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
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
  static const VerificationMeta _contentMeta = const VerificationMeta(
    'content',
  );
  @override
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
    'content',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isFavoriteMeta = const VerificationMeta(
    'isFavorite',
  );
  @override
  late final GeneratedColumn<bool> isFavorite = GeneratedColumn<bool>(
    'is_favorite',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_favorite" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    category,
    title,
    content,
    isFavorite,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'fiqh_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<FiqhEntryRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('content')) {
      context.handle(
        _contentMeta,
        content.isAcceptableOrUnknown(data['content']!, _contentMeta),
      );
    } else if (isInserting) {
      context.missing(_contentMeta);
    }
    if (data.containsKey('is_favorite')) {
      context.handle(
        _isFavoriteMeta,
        isFavorite.isAcceptableOrUnknown(data['is_favorite']!, _isFavoriteMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FiqhEntryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FiqhEntryRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      content: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content'],
      )!,
      isFavorite: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_favorite'],
      )!,
    );
  }

  @override
  $FiqhEntriesTable createAlias(String alias) {
    return $FiqhEntriesTable(attachedDatabase, alias);
  }
}

class FiqhEntryRow extends DataClass implements Insertable<FiqhEntryRow> {
  final int id;
  final String category;
  final String title;
  final String content;
  final bool isFavorite;
  const FiqhEntryRow({
    required this.id,
    required this.category,
    required this.title,
    required this.content,
    required this.isFavorite,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['category'] = Variable<String>(category);
    map['title'] = Variable<String>(title);
    map['content'] = Variable<String>(content);
    map['is_favorite'] = Variable<bool>(isFavorite);
    return map;
  }

  FiqhEntriesCompanion toCompanion(bool nullToAbsent) {
    return FiqhEntriesCompanion(
      id: Value(id),
      category: Value(category),
      title: Value(title),
      content: Value(content),
      isFavorite: Value(isFavorite),
    );
  }

  factory FiqhEntryRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FiqhEntryRow(
      id: serializer.fromJson<int>(json['id']),
      category: serializer.fromJson<String>(json['category']),
      title: serializer.fromJson<String>(json['title']),
      content: serializer.fromJson<String>(json['content']),
      isFavorite: serializer.fromJson<bool>(json['isFavorite']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'category': serializer.toJson<String>(category),
      'title': serializer.toJson<String>(title),
      'content': serializer.toJson<String>(content),
      'isFavorite': serializer.toJson<bool>(isFavorite),
    };
  }

  FiqhEntryRow copyWith({
    int? id,
    String? category,
    String? title,
    String? content,
    bool? isFavorite,
  }) => FiqhEntryRow(
    id: id ?? this.id,
    category: category ?? this.category,
    title: title ?? this.title,
    content: content ?? this.content,
    isFavorite: isFavorite ?? this.isFavorite,
  );
  FiqhEntryRow copyWithCompanion(FiqhEntriesCompanion data) {
    return FiqhEntryRow(
      id: data.id.present ? data.id.value : this.id,
      category: data.category.present ? data.category.value : this.category,
      title: data.title.present ? data.title.value : this.title,
      content: data.content.present ? data.content.value : this.content,
      isFavorite: data.isFavorite.present
          ? data.isFavorite.value
          : this.isFavorite,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FiqhEntryRow(')
          ..write('id: $id, ')
          ..write('category: $category, ')
          ..write('title: $title, ')
          ..write('content: $content, ')
          ..write('isFavorite: $isFavorite')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, category, title, content, isFavorite);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FiqhEntryRow &&
          other.id == this.id &&
          other.category == this.category &&
          other.title == this.title &&
          other.content == this.content &&
          other.isFavorite == this.isFavorite);
}

class FiqhEntriesCompanion extends UpdateCompanion<FiqhEntryRow> {
  final Value<int> id;
  final Value<String> category;
  final Value<String> title;
  final Value<String> content;
  final Value<bool> isFavorite;
  const FiqhEntriesCompanion({
    this.id = const Value.absent(),
    this.category = const Value.absent(),
    this.title = const Value.absent(),
    this.content = const Value.absent(),
    this.isFavorite = const Value.absent(),
  });
  FiqhEntriesCompanion.insert({
    this.id = const Value.absent(),
    required String category,
    required String title,
    required String content,
    this.isFavorite = const Value.absent(),
  }) : category = Value(category),
       title = Value(title),
       content = Value(content);
  static Insertable<FiqhEntryRow> custom({
    Expression<int>? id,
    Expression<String>? category,
    Expression<String>? title,
    Expression<String>? content,
    Expression<bool>? isFavorite,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (category != null) 'category': category,
      if (title != null) 'title': title,
      if (content != null) 'content': content,
      if (isFavorite != null) 'is_favorite': isFavorite,
    });
  }

  FiqhEntriesCompanion copyWith({
    Value<int>? id,
    Value<String>? category,
    Value<String>? title,
    Value<String>? content,
    Value<bool>? isFavorite,
  }) {
    return FiqhEntriesCompanion(
      id: id ?? this.id,
      category: category ?? this.category,
      title: title ?? this.title,
      content: content ?? this.content,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    if (isFavorite.present) {
      map['is_favorite'] = Variable<bool>(isFavorite.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FiqhEntriesCompanion(')
          ..write('id: $id, ')
          ..write('category: $category, ')
          ..write('title: $title, ')
          ..write('content: $content, ')
          ..write('isFavorite: $isFavorite')
          ..write(')'))
        .toString();
  }
}

class $KhatmahPlansTable extends KhatmahPlans
    with TableInfo<$KhatmahPlansTable, KhatmahPlanRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $KhatmahPlansTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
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
  static const VerificationMeta _startDateMeta = const VerificationMeta(
    'startDate',
  );
  @override
  late final GeneratedColumn<DateTime> startDate = GeneratedColumn<DateTime>(
    'start_date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetDaysMeta = const VerificationMeta(
    'targetDays',
  );
  @override
  late final GeneratedColumn<int> targetDays = GeneratedColumn<int>(
    'target_days',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startJuzMeta = const VerificationMeta(
    'startJuz',
  );
  @override
  late final GeneratedColumn<int> startJuz = GeneratedColumn<int>(
    'start_juz',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _currentPageMeta = const VerificationMeta(
    'currentPage',
  );
  @override
  late final GeneratedColumn<int> currentPage = GeneratedColumn<int>(
    'current_page',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _isActiveMeta = const VerificationMeta(
    'isActive',
  );
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
    'is_active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_active" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _completedAtMeta = const VerificationMeta(
    'completedAt',
  );
  @override
  late final GeneratedColumn<DateTime> completedAt = GeneratedColumn<DateTime>(
    'completed_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    startDate,
    targetDays,
    startJuz,
    currentPage,
    isActive,
    completedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'khatmah_plans';
  @override
  VerificationContext validateIntegrity(
    Insertable<KhatmahPlanRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('start_date')) {
      context.handle(
        _startDateMeta,
        startDate.isAcceptableOrUnknown(data['start_date']!, _startDateMeta),
      );
    } else if (isInserting) {
      context.missing(_startDateMeta);
    }
    if (data.containsKey('target_days')) {
      context.handle(
        _targetDaysMeta,
        targetDays.isAcceptableOrUnknown(data['target_days']!, _targetDaysMeta),
      );
    } else if (isInserting) {
      context.missing(_targetDaysMeta);
    }
    if (data.containsKey('start_juz')) {
      context.handle(
        _startJuzMeta,
        startJuz.isAcceptableOrUnknown(data['start_juz']!, _startJuzMeta),
      );
    }
    if (data.containsKey('current_page')) {
      context.handle(
        _currentPageMeta,
        currentPage.isAcceptableOrUnknown(
          data['current_page']!,
          _currentPageMeta,
        ),
      );
    }
    if (data.containsKey('is_active')) {
      context.handle(
        _isActiveMeta,
        isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta),
      );
    }
    if (data.containsKey('completed_at')) {
      context.handle(
        _completedAtMeta,
        completedAt.isAcceptableOrUnknown(
          data['completed_at']!,
          _completedAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  KhatmahPlanRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return KhatmahPlanRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      startDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}start_date'],
      )!,
      targetDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target_days'],
      )!,
      startJuz: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}start_juz'],
      )!,
      currentPage: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}current_page'],
      )!,
      isActive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_active'],
      )!,
      completedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}completed_at'],
      ),
    );
  }

  @override
  $KhatmahPlansTable createAlias(String alias) {
    return $KhatmahPlansTable(attachedDatabase, alias);
  }
}

class KhatmahPlanRow extends DataClass implements Insertable<KhatmahPlanRow> {
  /// UUID, so that backups from two devices can be merged.
  final String id;
  final String title;
  final DateTime startDate;
  final int targetDays;
  final int startJuz;
  final int currentPage;
  final bool isActive;
  final DateTime? completedAt;
  const KhatmahPlanRow({
    required this.id,
    required this.title,
    required this.startDate,
    required this.targetDays,
    required this.startJuz,
    required this.currentPage,
    required this.isActive,
    this.completedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    map['start_date'] = Variable<DateTime>(startDate);
    map['target_days'] = Variable<int>(targetDays);
    map['start_juz'] = Variable<int>(startJuz);
    map['current_page'] = Variable<int>(currentPage);
    map['is_active'] = Variable<bool>(isActive);
    if (!nullToAbsent || completedAt != null) {
      map['completed_at'] = Variable<DateTime>(completedAt);
    }
    return map;
  }

  KhatmahPlansCompanion toCompanion(bool nullToAbsent) {
    return KhatmahPlansCompanion(
      id: Value(id),
      title: Value(title),
      startDate: Value(startDate),
      targetDays: Value(targetDays),
      startJuz: Value(startJuz),
      currentPage: Value(currentPage),
      isActive: Value(isActive),
      completedAt: completedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(completedAt),
    );
  }

  factory KhatmahPlanRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return KhatmahPlanRow(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      startDate: serializer.fromJson<DateTime>(json['startDate']),
      targetDays: serializer.fromJson<int>(json['targetDays']),
      startJuz: serializer.fromJson<int>(json['startJuz']),
      currentPage: serializer.fromJson<int>(json['currentPage']),
      isActive: serializer.fromJson<bool>(json['isActive']),
      completedAt: serializer.fromJson<DateTime?>(json['completedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'startDate': serializer.toJson<DateTime>(startDate),
      'targetDays': serializer.toJson<int>(targetDays),
      'startJuz': serializer.toJson<int>(startJuz),
      'currentPage': serializer.toJson<int>(currentPage),
      'isActive': serializer.toJson<bool>(isActive),
      'completedAt': serializer.toJson<DateTime?>(completedAt),
    };
  }

  KhatmahPlanRow copyWith({
    String? id,
    String? title,
    DateTime? startDate,
    int? targetDays,
    int? startJuz,
    int? currentPage,
    bool? isActive,
    Value<DateTime?> completedAt = const Value.absent(),
  }) => KhatmahPlanRow(
    id: id ?? this.id,
    title: title ?? this.title,
    startDate: startDate ?? this.startDate,
    targetDays: targetDays ?? this.targetDays,
    startJuz: startJuz ?? this.startJuz,
    currentPage: currentPage ?? this.currentPage,
    isActive: isActive ?? this.isActive,
    completedAt: completedAt.present ? completedAt.value : this.completedAt,
  );
  KhatmahPlanRow copyWithCompanion(KhatmahPlansCompanion data) {
    return KhatmahPlanRow(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      startDate: data.startDate.present ? data.startDate.value : this.startDate,
      targetDays: data.targetDays.present
          ? data.targetDays.value
          : this.targetDays,
      startJuz: data.startJuz.present ? data.startJuz.value : this.startJuz,
      currentPage: data.currentPage.present
          ? data.currentPage.value
          : this.currentPage,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      completedAt: data.completedAt.present
          ? data.completedAt.value
          : this.completedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('KhatmahPlanRow(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('startDate: $startDate, ')
          ..write('targetDays: $targetDays, ')
          ..write('startJuz: $startJuz, ')
          ..write('currentPage: $currentPage, ')
          ..write('isActive: $isActive, ')
          ..write('completedAt: $completedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    startDate,
    targetDays,
    startJuz,
    currentPage,
    isActive,
    completedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is KhatmahPlanRow &&
          other.id == this.id &&
          other.title == this.title &&
          other.startDate == this.startDate &&
          other.targetDays == this.targetDays &&
          other.startJuz == this.startJuz &&
          other.currentPage == this.currentPage &&
          other.isActive == this.isActive &&
          other.completedAt == this.completedAt);
}

class KhatmahPlansCompanion extends UpdateCompanion<KhatmahPlanRow> {
  final Value<String> id;
  final Value<String> title;
  final Value<DateTime> startDate;
  final Value<int> targetDays;
  final Value<int> startJuz;
  final Value<int> currentPage;
  final Value<bool> isActive;
  final Value<DateTime?> completedAt;
  final Value<int> rowid;
  const KhatmahPlansCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.startDate = const Value.absent(),
    this.targetDays = const Value.absent(),
    this.startJuz = const Value.absent(),
    this.currentPage = const Value.absent(),
    this.isActive = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  KhatmahPlansCompanion.insert({
    required String id,
    required String title,
    required DateTime startDate,
    required int targetDays,
    this.startJuz = const Value.absent(),
    this.currentPage = const Value.absent(),
    this.isActive = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title),
       startDate = Value(startDate),
       targetDays = Value(targetDays);
  static Insertable<KhatmahPlanRow> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<DateTime>? startDate,
    Expression<int>? targetDays,
    Expression<int>? startJuz,
    Expression<int>? currentPage,
    Expression<bool>? isActive,
    Expression<DateTime>? completedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (startDate != null) 'start_date': startDate,
      if (targetDays != null) 'target_days': targetDays,
      if (startJuz != null) 'start_juz': startJuz,
      if (currentPage != null) 'current_page': currentPage,
      if (isActive != null) 'is_active': isActive,
      if (completedAt != null) 'completed_at': completedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  KhatmahPlansCompanion copyWith({
    Value<String>? id,
    Value<String>? title,
    Value<DateTime>? startDate,
    Value<int>? targetDays,
    Value<int>? startJuz,
    Value<int>? currentPage,
    Value<bool>? isActive,
    Value<DateTime?>? completedAt,
    Value<int>? rowid,
  }) {
    return KhatmahPlansCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      startDate: startDate ?? this.startDate,
      targetDays: targetDays ?? this.targetDays,
      startJuz: startJuz ?? this.startJuz,
      currentPage: currentPage ?? this.currentPage,
      isActive: isActive ?? this.isActive,
      completedAt: completedAt ?? this.completedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (startDate.present) {
      map['start_date'] = Variable<DateTime>(startDate.value);
    }
    if (targetDays.present) {
      map['target_days'] = Variable<int>(targetDays.value);
    }
    if (startJuz.present) {
      map['start_juz'] = Variable<int>(startJuz.value);
    }
    if (currentPage.present) {
      map['current_page'] = Variable<int>(currentPage.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<DateTime>(completedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('KhatmahPlansCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('startDate: $startDate, ')
          ..write('targetDays: $targetDays, ')
          ..write('startJuz: $startJuz, ')
          ..write('currentPage: $currentPage, ')
          ..write('isActive: $isActive, ')
          ..write('completedAt: $completedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CitiesTable extends Cities with TableInfo<$CitiesTable, CityRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CitiesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameArMeta = const VerificationMeta('nameAr');
  @override
  late final GeneratedColumn<String> nameAr = GeneratedColumn<String>(
    'name_ar',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _regionArMeta = const VerificationMeta(
    'regionAr',
  );
  @override
  late final GeneratedColumn<String> regionAr = GeneratedColumn<String>(
    'region_ar',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameNormalizedMeta = const VerificationMeta(
    'nameNormalized',
  );
  @override
  late final GeneratedColumn<String> nameNormalized = GeneratedColumn<String>(
    'name_normalized',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _countryCodeMeta = const VerificationMeta(
    'countryCode',
  );
  @override
  late final GeneratedColumn<String> countryCode = GeneratedColumn<String>(
    'country_code',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 2,
      maxTextLength: 2,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _countryNameArMeta = const VerificationMeta(
    'countryNameAr',
  );
  @override
  late final GeneratedColumn<String> countryNameAr = GeneratedColumn<String>(
    'country_name_ar',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _latitudeMeta = const VerificationMeta(
    'latitude',
  );
  @override
  late final GeneratedColumn<double> latitude = GeneratedColumn<double>(
    'latitude',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _longitudeMeta = const VerificationMeta(
    'longitude',
  );
  @override
  late final GeneratedColumn<double> longitude = GeneratedColumn<double>(
    'longitude',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _timeZoneMeta = const VerificationMeta(
    'timeZone',
  );
  @override
  late final GeneratedColumn<String> timeZone = GeneratedColumn<String>(
    'time_zone',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<CalcMethod, String>
  defaultCalcMethod = GeneratedColumn<String>(
    'default_calc_method',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<CalcMethod>($CitiesTable.$converterdefaultCalcMethod);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    nameAr,
    regionAr,
    nameNormalized,
    countryCode,
    countryNameAr,
    latitude,
    longitude,
    timeZone,
    defaultCalcMethod,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cities';
  @override
  VerificationContext validateIntegrity(
    Insertable<CityRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name_ar')) {
      context.handle(
        _nameArMeta,
        nameAr.isAcceptableOrUnknown(data['name_ar']!, _nameArMeta),
      );
    } else if (isInserting) {
      context.missing(_nameArMeta);
    }
    if (data.containsKey('region_ar')) {
      context.handle(
        _regionArMeta,
        regionAr.isAcceptableOrUnknown(data['region_ar']!, _regionArMeta),
      );
    }
    if (data.containsKey('name_normalized')) {
      context.handle(
        _nameNormalizedMeta,
        nameNormalized.isAcceptableOrUnknown(
          data['name_normalized']!,
          _nameNormalizedMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_nameNormalizedMeta);
    }
    if (data.containsKey('country_code')) {
      context.handle(
        _countryCodeMeta,
        countryCode.isAcceptableOrUnknown(
          data['country_code']!,
          _countryCodeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_countryCodeMeta);
    }
    if (data.containsKey('country_name_ar')) {
      context.handle(
        _countryNameArMeta,
        countryNameAr.isAcceptableOrUnknown(
          data['country_name_ar']!,
          _countryNameArMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_countryNameArMeta);
    }
    if (data.containsKey('latitude')) {
      context.handle(
        _latitudeMeta,
        latitude.isAcceptableOrUnknown(data['latitude']!, _latitudeMeta),
      );
    } else if (isInserting) {
      context.missing(_latitudeMeta);
    }
    if (data.containsKey('longitude')) {
      context.handle(
        _longitudeMeta,
        longitude.isAcceptableOrUnknown(data['longitude']!, _longitudeMeta),
      );
    } else if (isInserting) {
      context.missing(_longitudeMeta);
    }
    if (data.containsKey('time_zone')) {
      context.handle(
        _timeZoneMeta,
        timeZone.isAcceptableOrUnknown(data['time_zone']!, _timeZoneMeta),
      );
    } else if (isInserting) {
      context.missing(_timeZoneMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CityRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CityRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      nameAr: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_ar'],
      )!,
      regionAr: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}region_ar'],
      ),
      nameNormalized: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_normalized'],
      )!,
      countryCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}country_code'],
      )!,
      countryNameAr: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}country_name_ar'],
      )!,
      latitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}latitude'],
      )!,
      longitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}longitude'],
      )!,
      timeZone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}time_zone'],
      )!,
      defaultCalcMethod: $CitiesTable.$converterdefaultCalcMethod.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}default_calc_method'],
        )!,
      ),
    );
  }

  @override
  $CitiesTable createAlias(String alias) {
    return $CitiesTable(attachedDatabase, alias);
  }

  static TypeConverter<CalcMethod, String> $converterdefaultCalcMethod =
      const StoredEnumConverter(CalcMethod.values);
}

class CityRow extends DataClass implements Insertable<CityRow> {
  final int id;
  final String nameAr;

  /// Governorate or emirate, when people know the place by that name.
  final String? regionAr;

  /// Normalized name and region, for searching.
  final String nameNormalized;
  final String countryCode;
  final String countryNameAr;
  final double latitude;
  final double longitude;

  /// IANA name such as `Africa/Cairo`: times are shown on the city's clock.
  final String timeZone;
  final CalcMethod defaultCalcMethod;
  const CityRow({
    required this.id,
    required this.nameAr,
    this.regionAr,
    required this.nameNormalized,
    required this.countryCode,
    required this.countryNameAr,
    required this.latitude,
    required this.longitude,
    required this.timeZone,
    required this.defaultCalcMethod,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name_ar'] = Variable<String>(nameAr);
    if (!nullToAbsent || regionAr != null) {
      map['region_ar'] = Variable<String>(regionAr);
    }
    map['name_normalized'] = Variable<String>(nameNormalized);
    map['country_code'] = Variable<String>(countryCode);
    map['country_name_ar'] = Variable<String>(countryNameAr);
    map['latitude'] = Variable<double>(latitude);
    map['longitude'] = Variable<double>(longitude);
    map['time_zone'] = Variable<String>(timeZone);
    {
      map['default_calc_method'] = Variable<String>(
        $CitiesTable.$converterdefaultCalcMethod.toSql(defaultCalcMethod),
      );
    }
    return map;
  }

  CitiesCompanion toCompanion(bool nullToAbsent) {
    return CitiesCompanion(
      id: Value(id),
      nameAr: Value(nameAr),
      regionAr: regionAr == null && nullToAbsent
          ? const Value.absent()
          : Value(regionAr),
      nameNormalized: Value(nameNormalized),
      countryCode: Value(countryCode),
      countryNameAr: Value(countryNameAr),
      latitude: Value(latitude),
      longitude: Value(longitude),
      timeZone: Value(timeZone),
      defaultCalcMethod: Value(defaultCalcMethod),
    );
  }

  factory CityRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CityRow(
      id: serializer.fromJson<int>(json['id']),
      nameAr: serializer.fromJson<String>(json['nameAr']),
      regionAr: serializer.fromJson<String?>(json['regionAr']),
      nameNormalized: serializer.fromJson<String>(json['nameNormalized']),
      countryCode: serializer.fromJson<String>(json['countryCode']),
      countryNameAr: serializer.fromJson<String>(json['countryNameAr']),
      latitude: serializer.fromJson<double>(json['latitude']),
      longitude: serializer.fromJson<double>(json['longitude']),
      timeZone: serializer.fromJson<String>(json['timeZone']),
      defaultCalcMethod: serializer.fromJson<CalcMethod>(
        json['defaultCalcMethod'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'nameAr': serializer.toJson<String>(nameAr),
      'regionAr': serializer.toJson<String?>(regionAr),
      'nameNormalized': serializer.toJson<String>(nameNormalized),
      'countryCode': serializer.toJson<String>(countryCode),
      'countryNameAr': serializer.toJson<String>(countryNameAr),
      'latitude': serializer.toJson<double>(latitude),
      'longitude': serializer.toJson<double>(longitude),
      'timeZone': serializer.toJson<String>(timeZone),
      'defaultCalcMethod': serializer.toJson<CalcMethod>(defaultCalcMethod),
    };
  }

  CityRow copyWith({
    int? id,
    String? nameAr,
    Value<String?> regionAr = const Value.absent(),
    String? nameNormalized,
    String? countryCode,
    String? countryNameAr,
    double? latitude,
    double? longitude,
    String? timeZone,
    CalcMethod? defaultCalcMethod,
  }) => CityRow(
    id: id ?? this.id,
    nameAr: nameAr ?? this.nameAr,
    regionAr: regionAr.present ? regionAr.value : this.regionAr,
    nameNormalized: nameNormalized ?? this.nameNormalized,
    countryCode: countryCode ?? this.countryCode,
    countryNameAr: countryNameAr ?? this.countryNameAr,
    latitude: latitude ?? this.latitude,
    longitude: longitude ?? this.longitude,
    timeZone: timeZone ?? this.timeZone,
    defaultCalcMethod: defaultCalcMethod ?? this.defaultCalcMethod,
  );
  CityRow copyWithCompanion(CitiesCompanion data) {
    return CityRow(
      id: data.id.present ? data.id.value : this.id,
      nameAr: data.nameAr.present ? data.nameAr.value : this.nameAr,
      regionAr: data.regionAr.present ? data.regionAr.value : this.regionAr,
      nameNormalized: data.nameNormalized.present
          ? data.nameNormalized.value
          : this.nameNormalized,
      countryCode: data.countryCode.present
          ? data.countryCode.value
          : this.countryCode,
      countryNameAr: data.countryNameAr.present
          ? data.countryNameAr.value
          : this.countryNameAr,
      latitude: data.latitude.present ? data.latitude.value : this.latitude,
      longitude: data.longitude.present ? data.longitude.value : this.longitude,
      timeZone: data.timeZone.present ? data.timeZone.value : this.timeZone,
      defaultCalcMethod: data.defaultCalcMethod.present
          ? data.defaultCalcMethod.value
          : this.defaultCalcMethod,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CityRow(')
          ..write('id: $id, ')
          ..write('nameAr: $nameAr, ')
          ..write('regionAr: $regionAr, ')
          ..write('nameNormalized: $nameNormalized, ')
          ..write('countryCode: $countryCode, ')
          ..write('countryNameAr: $countryNameAr, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('timeZone: $timeZone, ')
          ..write('defaultCalcMethod: $defaultCalcMethod')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    nameAr,
    regionAr,
    nameNormalized,
    countryCode,
    countryNameAr,
    latitude,
    longitude,
    timeZone,
    defaultCalcMethod,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CityRow &&
          other.id == this.id &&
          other.nameAr == this.nameAr &&
          other.regionAr == this.regionAr &&
          other.nameNormalized == this.nameNormalized &&
          other.countryCode == this.countryCode &&
          other.countryNameAr == this.countryNameAr &&
          other.latitude == this.latitude &&
          other.longitude == this.longitude &&
          other.timeZone == this.timeZone &&
          other.defaultCalcMethod == this.defaultCalcMethod);
}

class CitiesCompanion extends UpdateCompanion<CityRow> {
  final Value<int> id;
  final Value<String> nameAr;
  final Value<String?> regionAr;
  final Value<String> nameNormalized;
  final Value<String> countryCode;
  final Value<String> countryNameAr;
  final Value<double> latitude;
  final Value<double> longitude;
  final Value<String> timeZone;
  final Value<CalcMethod> defaultCalcMethod;
  const CitiesCompanion({
    this.id = const Value.absent(),
    this.nameAr = const Value.absent(),
    this.regionAr = const Value.absent(),
    this.nameNormalized = const Value.absent(),
    this.countryCode = const Value.absent(),
    this.countryNameAr = const Value.absent(),
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
    this.timeZone = const Value.absent(),
    this.defaultCalcMethod = const Value.absent(),
  });
  CitiesCompanion.insert({
    this.id = const Value.absent(),
    required String nameAr,
    this.regionAr = const Value.absent(),
    required String nameNormalized,
    required String countryCode,
    required String countryNameAr,
    required double latitude,
    required double longitude,
    required String timeZone,
    required CalcMethod defaultCalcMethod,
  }) : nameAr = Value(nameAr),
       nameNormalized = Value(nameNormalized),
       countryCode = Value(countryCode),
       countryNameAr = Value(countryNameAr),
       latitude = Value(latitude),
       longitude = Value(longitude),
       timeZone = Value(timeZone),
       defaultCalcMethod = Value(defaultCalcMethod);
  static Insertable<CityRow> custom({
    Expression<int>? id,
    Expression<String>? nameAr,
    Expression<String>? regionAr,
    Expression<String>? nameNormalized,
    Expression<String>? countryCode,
    Expression<String>? countryNameAr,
    Expression<double>? latitude,
    Expression<double>? longitude,
    Expression<String>? timeZone,
    Expression<String>? defaultCalcMethod,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nameAr != null) 'name_ar': nameAr,
      if (regionAr != null) 'region_ar': regionAr,
      if (nameNormalized != null) 'name_normalized': nameNormalized,
      if (countryCode != null) 'country_code': countryCode,
      if (countryNameAr != null) 'country_name_ar': countryNameAr,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (timeZone != null) 'time_zone': timeZone,
      if (defaultCalcMethod != null) 'default_calc_method': defaultCalcMethod,
    });
  }

  CitiesCompanion copyWith({
    Value<int>? id,
    Value<String>? nameAr,
    Value<String?>? regionAr,
    Value<String>? nameNormalized,
    Value<String>? countryCode,
    Value<String>? countryNameAr,
    Value<double>? latitude,
    Value<double>? longitude,
    Value<String>? timeZone,
    Value<CalcMethod>? defaultCalcMethod,
  }) {
    return CitiesCompanion(
      id: id ?? this.id,
      nameAr: nameAr ?? this.nameAr,
      regionAr: regionAr ?? this.regionAr,
      nameNormalized: nameNormalized ?? this.nameNormalized,
      countryCode: countryCode ?? this.countryCode,
      countryNameAr: countryNameAr ?? this.countryNameAr,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      timeZone: timeZone ?? this.timeZone,
      defaultCalcMethod: defaultCalcMethod ?? this.defaultCalcMethod,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (nameAr.present) {
      map['name_ar'] = Variable<String>(nameAr.value);
    }
    if (regionAr.present) {
      map['region_ar'] = Variable<String>(regionAr.value);
    }
    if (nameNormalized.present) {
      map['name_normalized'] = Variable<String>(nameNormalized.value);
    }
    if (countryCode.present) {
      map['country_code'] = Variable<String>(countryCode.value);
    }
    if (countryNameAr.present) {
      map['country_name_ar'] = Variable<String>(countryNameAr.value);
    }
    if (latitude.present) {
      map['latitude'] = Variable<double>(latitude.value);
    }
    if (longitude.present) {
      map['longitude'] = Variable<double>(longitude.value);
    }
    if (timeZone.present) {
      map['time_zone'] = Variable<String>(timeZone.value);
    }
    if (defaultCalcMethod.present) {
      map['default_calc_method'] = Variable<String>(
        $CitiesTable.$converterdefaultCalcMethod.toSql(defaultCalcMethod.value),
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CitiesCompanion(')
          ..write('id: $id, ')
          ..write('nameAr: $nameAr, ')
          ..write('regionAr: $regionAr, ')
          ..write('nameNormalized: $nameNormalized, ')
          ..write('countryCode: $countryCode, ')
          ..write('countryNameAr: $countryNameAr, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('timeZone: $timeZone, ')
          ..write('defaultCalcMethod: $defaultCalcMethod')
          ..write(')'))
        .toString();
  }
}

class $ContentVersionsTable extends ContentVersions
    with TableInfo<$ContentVersionsTable, ContentVersionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ContentVersionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _datasetMeta = const VerificationMeta(
    'dataset',
  );
  @override
  late final GeneratedColumn<String> dataset = GeneratedColumn<String>(
    'dataset',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _importedAtMeta = const VerificationMeta(
    'importedAt',
  );
  @override
  late final GeneratedColumn<DateTime> importedAt = GeneratedColumn<DateTime>(
    'imported_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [dataset, version, importedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'content_versions';
  @override
  VerificationContext validateIntegrity(
    Insertable<ContentVersionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('dataset')) {
      context.handle(
        _datasetMeta,
        dataset.isAcceptableOrUnknown(data['dataset']!, _datasetMeta),
      );
    } else if (isInserting) {
      context.missing(_datasetMeta);
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    } else if (isInserting) {
      context.missing(_versionMeta);
    }
    if (data.containsKey('imported_at')) {
      context.handle(
        _importedAtMeta,
        importedAt.isAcceptableOrUnknown(data['imported_at']!, _importedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_importedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {dataset};
  @override
  ContentVersionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ContentVersionRow(
      dataset: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dataset'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      importedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}imported_at'],
      )!,
    );
  }

  @override
  $ContentVersionsTable createAlias(String alias) {
    return $ContentVersionsTable(attachedDatabase, alias);
  }
}

class ContentVersionRow extends DataClass
    implements Insertable<ContentVersionRow> {
  final String dataset;
  final int version;
  final DateTime importedAt;
  const ContentVersionRow({
    required this.dataset,
    required this.version,
    required this.importedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['dataset'] = Variable<String>(dataset);
    map['version'] = Variable<int>(version);
    map['imported_at'] = Variable<DateTime>(importedAt);
    return map;
  }

  ContentVersionsCompanion toCompanion(bool nullToAbsent) {
    return ContentVersionsCompanion(
      dataset: Value(dataset),
      version: Value(version),
      importedAt: Value(importedAt),
    );
  }

  factory ContentVersionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ContentVersionRow(
      dataset: serializer.fromJson<String>(json['dataset']),
      version: serializer.fromJson<int>(json['version']),
      importedAt: serializer.fromJson<DateTime>(json['importedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'dataset': serializer.toJson<String>(dataset),
      'version': serializer.toJson<int>(version),
      'importedAt': serializer.toJson<DateTime>(importedAt),
    };
  }

  ContentVersionRow copyWith({
    String? dataset,
    int? version,
    DateTime? importedAt,
  }) => ContentVersionRow(
    dataset: dataset ?? this.dataset,
    version: version ?? this.version,
    importedAt: importedAt ?? this.importedAt,
  );
  ContentVersionRow copyWithCompanion(ContentVersionsCompanion data) {
    return ContentVersionRow(
      dataset: data.dataset.present ? data.dataset.value : this.dataset,
      version: data.version.present ? data.version.value : this.version,
      importedAt: data.importedAt.present
          ? data.importedAt.value
          : this.importedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ContentVersionRow(')
          ..write('dataset: $dataset, ')
          ..write('version: $version, ')
          ..write('importedAt: $importedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(dataset, version, importedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ContentVersionRow &&
          other.dataset == this.dataset &&
          other.version == this.version &&
          other.importedAt == this.importedAt);
}

class ContentVersionsCompanion extends UpdateCompanion<ContentVersionRow> {
  final Value<String> dataset;
  final Value<int> version;
  final Value<DateTime> importedAt;
  final Value<int> rowid;
  const ContentVersionsCompanion({
    this.dataset = const Value.absent(),
    this.version = const Value.absent(),
    this.importedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ContentVersionsCompanion.insert({
    required String dataset,
    required int version,
    required DateTime importedAt,
    this.rowid = const Value.absent(),
  }) : dataset = Value(dataset),
       version = Value(version),
       importedAt = Value(importedAt);
  static Insertable<ContentVersionRow> custom({
    Expression<String>? dataset,
    Expression<int>? version,
    Expression<DateTime>? importedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (dataset != null) 'dataset': dataset,
      if (version != null) 'version': version,
      if (importedAt != null) 'imported_at': importedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ContentVersionsCompanion copyWith({
    Value<String>? dataset,
    Value<int>? version,
    Value<DateTime>? importedAt,
    Value<int>? rowid,
  }) {
    return ContentVersionsCompanion(
      dataset: dataset ?? this.dataset,
      version: version ?? this.version,
      importedAt: importedAt ?? this.importedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (dataset.present) {
      map['dataset'] = Variable<String>(dataset.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (importedAt.present) {
      map['imported_at'] = Variable<DateTime>(importedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ContentVersionsCompanion(')
          ..write('dataset: $dataset, ')
          ..write('version: $version, ')
          ..write('importedAt: $importedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PrayerLogEntriesTable extends PrayerLogEntries
    with TableInfo<$PrayerLogEntriesTable, PrayerLogRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PrayerLogEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _dateKeyMeta = const VerificationMeta(
    'dateKey',
  );
  @override
  late final GeneratedColumn<String> dateKey = GeneratedColumn<String>(
    'date_key',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 10,
      maxTextLength: 10,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fajrMeta = const VerificationMeta('fajr');
  @override
  late final GeneratedColumn<bool> fajr = GeneratedColumn<bool>(
    'fajr',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("fajr" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _dhuhrMeta = const VerificationMeta('dhuhr');
  @override
  late final GeneratedColumn<bool> dhuhr = GeneratedColumn<bool>(
    'dhuhr',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("dhuhr" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _asrMeta = const VerificationMeta('asr');
  @override
  late final GeneratedColumn<bool> asr = GeneratedColumn<bool>(
    'asr',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("asr" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _maghribMeta = const VerificationMeta(
    'maghrib',
  );
  @override
  late final GeneratedColumn<bool> maghrib = GeneratedColumn<bool>(
    'maghrib',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("maghrib" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _ishaMeta = const VerificationMeta('isha');
  @override
  late final GeneratedColumn<bool> isha = GeneratedColumn<bool>(
    'isha',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("isha" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _adhkarMorningMeta = const VerificationMeta(
    'adhkarMorning',
  );
  @override
  late final GeneratedColumn<bool> adhkarMorning = GeneratedColumn<bool>(
    'adhkar_morning',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("adhkar_morning" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _adhkarEveningMeta = const VerificationMeta(
    'adhkarEvening',
  );
  @override
  late final GeneratedColumn<bool> adhkarEvening = GeneratedColumn<bool>(
    'adhkar_evening',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("adhkar_evening" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _wirdDoneMeta = const VerificationMeta(
    'wirdDone',
  );
  @override
  late final GeneratedColumn<bool> wirdDone = GeneratedColumn<bool>(
    'wird_done',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("wird_done" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    dateKey,
    fajr,
    dhuhr,
    asr,
    maghrib,
    isha,
    adhkarMorning,
    adhkarEvening,
    wirdDone,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'prayer_log_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<PrayerLogRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('date_key')) {
      context.handle(
        _dateKeyMeta,
        dateKey.isAcceptableOrUnknown(data['date_key']!, _dateKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_dateKeyMeta);
    }
    if (data.containsKey('fajr')) {
      context.handle(
        _fajrMeta,
        fajr.isAcceptableOrUnknown(data['fajr']!, _fajrMeta),
      );
    }
    if (data.containsKey('dhuhr')) {
      context.handle(
        _dhuhrMeta,
        dhuhr.isAcceptableOrUnknown(data['dhuhr']!, _dhuhrMeta),
      );
    }
    if (data.containsKey('asr')) {
      context.handle(
        _asrMeta,
        asr.isAcceptableOrUnknown(data['asr']!, _asrMeta),
      );
    }
    if (data.containsKey('maghrib')) {
      context.handle(
        _maghribMeta,
        maghrib.isAcceptableOrUnknown(data['maghrib']!, _maghribMeta),
      );
    }
    if (data.containsKey('isha')) {
      context.handle(
        _ishaMeta,
        isha.isAcceptableOrUnknown(data['isha']!, _ishaMeta),
      );
    }
    if (data.containsKey('adhkar_morning')) {
      context.handle(
        _adhkarMorningMeta,
        adhkarMorning.isAcceptableOrUnknown(
          data['adhkar_morning']!,
          _adhkarMorningMeta,
        ),
      );
    }
    if (data.containsKey('adhkar_evening')) {
      context.handle(
        _adhkarEveningMeta,
        adhkarEvening.isAcceptableOrUnknown(
          data['adhkar_evening']!,
          _adhkarEveningMeta,
        ),
      );
    }
    if (data.containsKey('wird_done')) {
      context.handle(
        _wirdDoneMeta,
        wirdDone.isAcceptableOrUnknown(data['wird_done']!, _wirdDoneMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {dateKey};
  @override
  PrayerLogRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PrayerLogRow(
      dateKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date_key'],
      )!,
      fajr: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}fajr'],
      )!,
      dhuhr: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}dhuhr'],
      )!,
      asr: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}asr'],
      )!,
      maghrib: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}maghrib'],
      )!,
      isha: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}isha'],
      )!,
      adhkarMorning: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}adhkar_morning'],
      )!,
      adhkarEvening: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}adhkar_evening'],
      )!,
      wirdDone: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}wird_done'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $PrayerLogEntriesTable createAlias(String alias) {
    return $PrayerLogEntriesTable(attachedDatabase, alias);
  }
}

class PrayerLogRow extends DataClass implements Insertable<PrayerLogRow> {
  /// Local date as `YYYY-MM-DD`, see `dateKeyOf`.
  final String dateKey;
  final bool fajr;
  final bool dhuhr;
  final bool asr;
  final bool maghrib;
  final bool isha;
  final bool adhkarMorning;
  final bool adhkarEvening;
  final bool wirdDone;
  final DateTime updatedAt;
  const PrayerLogRow({
    required this.dateKey,
    required this.fajr,
    required this.dhuhr,
    required this.asr,
    required this.maghrib,
    required this.isha,
    required this.adhkarMorning,
    required this.adhkarEvening,
    required this.wirdDone,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['date_key'] = Variable<String>(dateKey);
    map['fajr'] = Variable<bool>(fajr);
    map['dhuhr'] = Variable<bool>(dhuhr);
    map['asr'] = Variable<bool>(asr);
    map['maghrib'] = Variable<bool>(maghrib);
    map['isha'] = Variable<bool>(isha);
    map['adhkar_morning'] = Variable<bool>(adhkarMorning);
    map['adhkar_evening'] = Variable<bool>(adhkarEvening);
    map['wird_done'] = Variable<bool>(wirdDone);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  PrayerLogEntriesCompanion toCompanion(bool nullToAbsent) {
    return PrayerLogEntriesCompanion(
      dateKey: Value(dateKey),
      fajr: Value(fajr),
      dhuhr: Value(dhuhr),
      asr: Value(asr),
      maghrib: Value(maghrib),
      isha: Value(isha),
      adhkarMorning: Value(adhkarMorning),
      adhkarEvening: Value(adhkarEvening),
      wirdDone: Value(wirdDone),
      updatedAt: Value(updatedAt),
    );
  }

  factory PrayerLogRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PrayerLogRow(
      dateKey: serializer.fromJson<String>(json['dateKey']),
      fajr: serializer.fromJson<bool>(json['fajr']),
      dhuhr: serializer.fromJson<bool>(json['dhuhr']),
      asr: serializer.fromJson<bool>(json['asr']),
      maghrib: serializer.fromJson<bool>(json['maghrib']),
      isha: serializer.fromJson<bool>(json['isha']),
      adhkarMorning: serializer.fromJson<bool>(json['adhkarMorning']),
      adhkarEvening: serializer.fromJson<bool>(json['adhkarEvening']),
      wirdDone: serializer.fromJson<bool>(json['wirdDone']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'dateKey': serializer.toJson<String>(dateKey),
      'fajr': serializer.toJson<bool>(fajr),
      'dhuhr': serializer.toJson<bool>(dhuhr),
      'asr': serializer.toJson<bool>(asr),
      'maghrib': serializer.toJson<bool>(maghrib),
      'isha': serializer.toJson<bool>(isha),
      'adhkarMorning': serializer.toJson<bool>(adhkarMorning),
      'adhkarEvening': serializer.toJson<bool>(adhkarEvening),
      'wirdDone': serializer.toJson<bool>(wirdDone),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  PrayerLogRow copyWith({
    String? dateKey,
    bool? fajr,
    bool? dhuhr,
    bool? asr,
    bool? maghrib,
    bool? isha,
    bool? adhkarMorning,
    bool? adhkarEvening,
    bool? wirdDone,
    DateTime? updatedAt,
  }) => PrayerLogRow(
    dateKey: dateKey ?? this.dateKey,
    fajr: fajr ?? this.fajr,
    dhuhr: dhuhr ?? this.dhuhr,
    asr: asr ?? this.asr,
    maghrib: maghrib ?? this.maghrib,
    isha: isha ?? this.isha,
    adhkarMorning: adhkarMorning ?? this.adhkarMorning,
    adhkarEvening: adhkarEvening ?? this.adhkarEvening,
    wirdDone: wirdDone ?? this.wirdDone,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  PrayerLogRow copyWithCompanion(PrayerLogEntriesCompanion data) {
    return PrayerLogRow(
      dateKey: data.dateKey.present ? data.dateKey.value : this.dateKey,
      fajr: data.fajr.present ? data.fajr.value : this.fajr,
      dhuhr: data.dhuhr.present ? data.dhuhr.value : this.dhuhr,
      asr: data.asr.present ? data.asr.value : this.asr,
      maghrib: data.maghrib.present ? data.maghrib.value : this.maghrib,
      isha: data.isha.present ? data.isha.value : this.isha,
      adhkarMorning: data.adhkarMorning.present
          ? data.adhkarMorning.value
          : this.adhkarMorning,
      adhkarEvening: data.adhkarEvening.present
          ? data.adhkarEvening.value
          : this.adhkarEvening,
      wirdDone: data.wirdDone.present ? data.wirdDone.value : this.wirdDone,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PrayerLogRow(')
          ..write('dateKey: $dateKey, ')
          ..write('fajr: $fajr, ')
          ..write('dhuhr: $dhuhr, ')
          ..write('asr: $asr, ')
          ..write('maghrib: $maghrib, ')
          ..write('isha: $isha, ')
          ..write('adhkarMorning: $adhkarMorning, ')
          ..write('adhkarEvening: $adhkarEvening, ')
          ..write('wirdDone: $wirdDone, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    dateKey,
    fajr,
    dhuhr,
    asr,
    maghrib,
    isha,
    adhkarMorning,
    adhkarEvening,
    wirdDone,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PrayerLogRow &&
          other.dateKey == this.dateKey &&
          other.fajr == this.fajr &&
          other.dhuhr == this.dhuhr &&
          other.asr == this.asr &&
          other.maghrib == this.maghrib &&
          other.isha == this.isha &&
          other.adhkarMorning == this.adhkarMorning &&
          other.adhkarEvening == this.adhkarEvening &&
          other.wirdDone == this.wirdDone &&
          other.updatedAt == this.updatedAt);
}

class PrayerLogEntriesCompanion extends UpdateCompanion<PrayerLogRow> {
  final Value<String> dateKey;
  final Value<bool> fajr;
  final Value<bool> dhuhr;
  final Value<bool> asr;
  final Value<bool> maghrib;
  final Value<bool> isha;
  final Value<bool> adhkarMorning;
  final Value<bool> adhkarEvening;
  final Value<bool> wirdDone;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const PrayerLogEntriesCompanion({
    this.dateKey = const Value.absent(),
    this.fajr = const Value.absent(),
    this.dhuhr = const Value.absent(),
    this.asr = const Value.absent(),
    this.maghrib = const Value.absent(),
    this.isha = const Value.absent(),
    this.adhkarMorning = const Value.absent(),
    this.adhkarEvening = const Value.absent(),
    this.wirdDone = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PrayerLogEntriesCompanion.insert({
    required String dateKey,
    this.fajr = const Value.absent(),
    this.dhuhr = const Value.absent(),
    this.asr = const Value.absent(),
    this.maghrib = const Value.absent(),
    this.isha = const Value.absent(),
    this.adhkarMorning = const Value.absent(),
    this.adhkarEvening = const Value.absent(),
    this.wirdDone = const Value.absent(),
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : dateKey = Value(dateKey),
       updatedAt = Value(updatedAt);
  static Insertable<PrayerLogRow> custom({
    Expression<String>? dateKey,
    Expression<bool>? fajr,
    Expression<bool>? dhuhr,
    Expression<bool>? asr,
    Expression<bool>? maghrib,
    Expression<bool>? isha,
    Expression<bool>? adhkarMorning,
    Expression<bool>? adhkarEvening,
    Expression<bool>? wirdDone,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (dateKey != null) 'date_key': dateKey,
      if (fajr != null) 'fajr': fajr,
      if (dhuhr != null) 'dhuhr': dhuhr,
      if (asr != null) 'asr': asr,
      if (maghrib != null) 'maghrib': maghrib,
      if (isha != null) 'isha': isha,
      if (adhkarMorning != null) 'adhkar_morning': adhkarMorning,
      if (adhkarEvening != null) 'adhkar_evening': adhkarEvening,
      if (wirdDone != null) 'wird_done': wirdDone,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PrayerLogEntriesCompanion copyWith({
    Value<String>? dateKey,
    Value<bool>? fajr,
    Value<bool>? dhuhr,
    Value<bool>? asr,
    Value<bool>? maghrib,
    Value<bool>? isha,
    Value<bool>? adhkarMorning,
    Value<bool>? adhkarEvening,
    Value<bool>? wirdDone,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return PrayerLogEntriesCompanion(
      dateKey: dateKey ?? this.dateKey,
      fajr: fajr ?? this.fajr,
      dhuhr: dhuhr ?? this.dhuhr,
      asr: asr ?? this.asr,
      maghrib: maghrib ?? this.maghrib,
      isha: isha ?? this.isha,
      adhkarMorning: adhkarMorning ?? this.adhkarMorning,
      adhkarEvening: adhkarEvening ?? this.adhkarEvening,
      wirdDone: wirdDone ?? this.wirdDone,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (dateKey.present) {
      map['date_key'] = Variable<String>(dateKey.value);
    }
    if (fajr.present) {
      map['fajr'] = Variable<bool>(fajr.value);
    }
    if (dhuhr.present) {
      map['dhuhr'] = Variable<bool>(dhuhr.value);
    }
    if (asr.present) {
      map['asr'] = Variable<bool>(asr.value);
    }
    if (maghrib.present) {
      map['maghrib'] = Variable<bool>(maghrib.value);
    }
    if (isha.present) {
      map['isha'] = Variable<bool>(isha.value);
    }
    if (adhkarMorning.present) {
      map['adhkar_morning'] = Variable<bool>(adhkarMorning.value);
    }
    if (adhkarEvening.present) {
      map['adhkar_evening'] = Variable<bool>(adhkarEvening.value);
    }
    if (wirdDone.present) {
      map['wird_done'] = Variable<bool>(wirdDone.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PrayerLogEntriesCompanion(')
          ..write('dateKey: $dateKey, ')
          ..write('fajr: $fajr, ')
          ..write('dhuhr: $dhuhr, ')
          ..write('asr: $asr, ')
          ..write('maghrib: $maghrib, ')
          ..write('isha: $isha, ')
          ..write('adhkarMorning: $adhkarMorning, ')
          ..write('adhkarEvening: $adhkarEvening, ')
          ..write('wirdDone: $wirdDone, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final AyahsFts ayahsFts = AyahsFts(this);
  late final $SurahsTable surahs = $SurahsTable(this);
  late final $AyahsTable ayahs = $AyahsTable(this);
  late final $TafsirEntriesTable tafsirEntries = $TafsirEntriesTable(this);
  late final $AyahBookmarksTable ayahBookmarks = $AyahBookmarksTable(this);
  late final $TafsirPacksTable tafsirPacks = $TafsirPacksTable(this);
  late final Index ayahsPage = Index(
    'ayahs_page',
    'CREATE INDEX ayahs_page ON ayahs (page_number)',
  );
  late final Index ayahsJuz = Index(
    'ayahs_juz',
    'CREATE INDEX ayahs_juz ON ayahs (juz_number)',
  );
  late final $AdhkarCategoriesTable adhkarCategories = $AdhkarCategoriesTable(
    this,
  );
  late final $AdhkarItemsTable adhkarItems = $AdhkarItemsTable(this);
  late final $AdhkarDailyProgressTable adhkarDailyProgress =
      $AdhkarDailyProgressTable(this);
  late final $TasbihSessionsTable tasbihSessions = $TasbihSessionsTable(this);
  late final $DuasTable duas = $DuasTable(this);
  late final $FiqhEntriesTable fiqhEntries = $FiqhEntriesTable(this);
  late final $KhatmahPlansTable khatmahPlans = $KhatmahPlansTable(this);
  late final $CitiesTable cities = $CitiesTable(this);
  late final $ContentVersionsTable contentVersions = $ContentVersionsTable(
    this,
  );
  late final $PrayerLogEntriesTable prayerLogEntries = $PrayerLogEntriesTable(
    this,
  );
  late final Index adhkarItemsCategory = Index(
    'adhkar_items_category',
    'CREATE INDEX adhkar_items_category ON adhkar_items (category_id, sort_order)',
  );
  late final Index duasCategory = Index(
    'duas_category',
    'CREATE INDEX duas_category ON duas (category)',
  );
  late final Index fiqhEntriesCategory = Index(
    'fiqh_entries_category',
    'CREATE INDEX fiqh_entries_category ON fiqh_entries (category)',
  );
  late final QuranDao quranDao = QuranDao(this as AppDatabase);
  late final AdhkarDao adhkarDao = AdhkarDao(this as AppDatabase);
  late final FiqhDao fiqhDao = FiqhDao(this as AppDatabase);
  late final KhatmahDao khatmahDao = KhatmahDao(this as AppDatabase);
  late final CitiesDao citiesDao = CitiesDao(this as AppDatabase);
  late final TrackerDao trackerDao = TrackerDao(this as AppDatabase);
  Future<int> fillAyahsFts() {
    return customInsert(
      'INSERT INTO ayahs_fts ("rowid", text_normalized, surah_name_normalized) SELECT ayahs.id, ayahs.text_normalized, surahs.name_normalized FROM ayahs INNER JOIN surahs ON surahs.id = ayahs.surah_id',
      variables: [],
      updates: {this.ayahsFts},
    );
  }

  Selectable<SearchAyahsFtsResult> searchAyahsFts(
    String query,
    int maxResults,
  ) {
    return customSelect(
      'SELECT"ayahs"."id" AS "nested_0.id", "ayahs"."surah_id" AS "nested_0.surah_id", "ayahs"."ayah_number" AS "nested_0.ayah_number", "ayahs"."page_number" AS "nested_0.page_number", "ayahs"."juz_number" AS "nested_0.juz_number", "ayahs"."hizb_number" AS "nested_0.hizb_number", "ayahs"."text_uthmani" AS "nested_0.text_uthmani", "ayahs"."text_normalized" AS "nested_0.text_normalized", surahs.name_ar AS surah_name_ar FROM ayahs_fts INNER JOIN ayahs ON ayahs.id = ayahs_fts."rowid" INNER JOIN surahs ON surahs.id = ayahs.surah_id WHERE ayahs_fts MATCH ?1 ORDER BY bm25(ayahs_fts, 10.0, 1.0), ayahs.id LIMIT ?2',
      variables: [Variable<String>(query), Variable<int>(maxResults)],
      readsFrom: {this.surahs, this.ayahsFts, this.ayahs},
    ).asyncMap(
      (QueryRow row) async => SearchAyahsFtsResult(
        ayahs: await this.ayahs.mapFromRow(row, tablePrefix: 'nested_0'),
        surahNameAr: row.read<String>('surah_name_ar'),
      ),
    );
  }

  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    ayahsFts,
    surahs,
    ayahs,
    tafsirEntries,
    ayahBookmarks,
    tafsirPacks,
    ayahsPage,
    ayahsJuz,
    adhkarCategories,
    adhkarItems,
    adhkarDailyProgress,
    tasbihSessions,
    duas,
    fiqhEntries,
    khatmahPlans,
    cities,
    contentVersions,
    prayerLogEntries,
    adhkarItemsCategory,
    duasCategory,
    fiqhEntriesCategory,
  ];
  @override
  DriftDatabaseOptions get options =>
      const DriftDatabaseOptions(storeDateTimeAsText: true);
}

typedef $AyahsFtsCreateCompanionBuilder = AyahsFtsCompanion Function({
  required String textNormalized,
  required String surahNameNormalized,
  Value<int> rowid,
});
typedef $AyahsFtsUpdateCompanionBuilder = AyahsFtsCompanion Function({
  Value<String> textNormalized,
  Value<String> surahNameNormalized,
  Value<int> rowid,
});

class $AyahsFtsFilterComposer extends Composer<_$AppDatabase, AyahsFts> {
  $AyahsFtsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get textNormalized => $composableBuilder(
    column: $table.textNormalized,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get surahNameNormalized => $composableBuilder(
    column: $table.surahNameNormalized,
    builder: (column) => ColumnFilters(column),
  );
}

class $AyahsFtsOrderingComposer extends Composer<_$AppDatabase, AyahsFts> {
  $AyahsFtsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get textNormalized => $composableBuilder(
    column: $table.textNormalized,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get surahNameNormalized => $composableBuilder(
    column: $table.surahNameNormalized,
    builder: (column) => ColumnOrderings(column),
  );
}

class $AyahsFtsAnnotationComposer extends Composer<_$AppDatabase, AyahsFts> {
  $AyahsFtsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get textNormalized => $composableBuilder(
    column: $table.textNormalized,
    builder: (column) => column,
  );

  GeneratedColumn<String> get surahNameNormalized => $composableBuilder(
    column: $table.surahNameNormalized,
    builder: (column) => column,
  );
}

class $AyahsFtsTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          AyahsFts,
          AyahsFt,
          $AyahsFtsFilterComposer,
          $AyahsFtsOrderingComposer,
          $AyahsFtsAnnotationComposer,
          $AyahsFtsCreateCompanionBuilder,
          $AyahsFtsUpdateCompanionBuilder,
          (AyahsFt, BaseReferences<_$AppDatabase, AyahsFts, AyahsFt>),
          AyahsFt,
          PrefetchHooks Function()
        > {
  $AyahsFtsTableManager(_$AppDatabase db, AyahsFts table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $AyahsFtsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $AyahsFtsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $AyahsFtsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> textNormalized = const Value.absent(),
                Value<String> surahNameNormalized = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AyahsFtsCompanion(
                textNormalized: textNormalized,
                surahNameNormalized: surahNameNormalized,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String textNormalized,
                required String surahNameNormalized,
                Value<int> rowid = const Value.absent(),
              }) => AyahsFtsCompanion.insert(
                textNormalized: textNormalized,
                surahNameNormalized: surahNameNormalized,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<AyahsFts, AyahsFt>(table),
                  BaseReferences<_$AppDatabase, AyahsFts, AyahsFt>(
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

typedef $AyahsFtsProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      AyahsFts,
      AyahsFt,
      $AyahsFtsFilterComposer,
      $AyahsFtsOrderingComposer,
      $AyahsFtsAnnotationComposer,
      $AyahsFtsCreateCompanionBuilder,
      $AyahsFtsUpdateCompanionBuilder,
      (AyahsFt, BaseReferences<_$AppDatabase, AyahsFts, AyahsFt>),
      AyahsFt,
      PrefetchHooks Function()
    >;
typedef $$SurahsTableCreateCompanionBuilder = SurahsCompanion Function({
  Value<int> id,
  required String nameAr,
  required String nameNormalized,
  required String nameEn,
  required RevelationType revelationType,
  required int ayahCount,
  required int startPage,
});
typedef $$SurahsTableUpdateCompanionBuilder = SurahsCompanion Function({
  Value<int> id,
  Value<String> nameAr,
  Value<String> nameNormalized,
  Value<String> nameEn,
  Value<RevelationType> revelationType,
  Value<int> ayahCount,
  Value<int> startPage,
});

final class $$SurahsTableReferences
    extends BaseReferences<_$AppDatabase, $SurahsTable, SurahRow> {
  $$SurahsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$AyahsTable, List<AyahRow>> _ayahsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.ayahs,
    aliasName: 'surahs__id__ayahs__surah_id',
  );

  $$AyahsTableProcessedTableManager get ayahsRefs {
    final manager = $$AyahsTableTableManager(
      $_db,
      $_db.ayahs,
    ).filter((f) => f.surahId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_ayahsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$SurahsTableFilterComposer
    extends Composer<_$AppDatabase, $SurahsTable> {
  $$SurahsTableFilterComposer({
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

  ColumnFilters<String> get nameAr => $composableBuilder(
    column: $table.nameAr,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nameNormalized => $composableBuilder(
    column: $table.nameNormalized,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nameEn => $composableBuilder(
    column: $table.nameEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<RevelationType, RevelationType, String>
  get revelationType => $composableBuilder(
    column: $table.revelationType,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<int> get ayahCount => $composableBuilder(
    column: $table.ayahCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startPage => $composableBuilder(
    column: $table.startPage,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> ayahsRefs(
    Expression<bool> Function($$AyahsTableFilterComposer f) f,
  ) {
    final $$AyahsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.ayahs,
      getReferencedColumn: (t) => t.surahId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AyahsTableFilterComposer(
            $db: $db,
            $table: $db.ayahs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SurahsTableOrderingComposer
    extends Composer<_$AppDatabase, $SurahsTable> {
  $$SurahsTableOrderingComposer({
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

  ColumnOrderings<String> get nameAr => $composableBuilder(
    column: $table.nameAr,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nameNormalized => $composableBuilder(
    column: $table.nameNormalized,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nameEn => $composableBuilder(
    column: $table.nameEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get revelationType => $composableBuilder(
    column: $table.revelationType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ayahCount => $composableBuilder(
    column: $table.ayahCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startPage => $composableBuilder(
    column: $table.startPage,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SurahsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SurahsTable> {
  $$SurahsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nameAr =>
      $composableBuilder(column: $table.nameAr, builder: (column) => column);

  GeneratedColumn<String> get nameNormalized => $composableBuilder(
    column: $table.nameNormalized,
    builder: (column) => column,
  );

  GeneratedColumn<String> get nameEn =>
      $composableBuilder(column: $table.nameEn, builder: (column) => column);

  GeneratedColumnWithTypeConverter<RevelationType, String> get revelationType =>
      $composableBuilder(
        column: $table.revelationType,
        builder: (column) => column,
      );

  GeneratedColumn<int> get ayahCount =>
      $composableBuilder(column: $table.ayahCount, builder: (column) => column);

  GeneratedColumn<int> get startPage =>
      $composableBuilder(column: $table.startPage, builder: (column) => column);

  Expression<T> ayahsRefs<T extends Object>(
    Expression<T> Function($$AyahsTableAnnotationComposer a) f,
  ) {
    final $$AyahsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.ayahs,
      getReferencedColumn: (t) => t.surahId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AyahsTableAnnotationComposer(
            $db: $db,
            $table: $db.ayahs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SurahsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SurahsTable,
          SurahRow,
          $$SurahsTableFilterComposer,
          $$SurahsTableOrderingComposer,
          $$SurahsTableAnnotationComposer,
          $$SurahsTableCreateCompanionBuilder,
          $$SurahsTableUpdateCompanionBuilder,
          (SurahRow, $$SurahsTableReferences),
          SurahRow,
          PrefetchHooks Function({bool ayahsRefs})
        > {
  $$SurahsTableTableManager(_$AppDatabase db, $SurahsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SurahsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SurahsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SurahsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> nameAr = const Value.absent(),
                Value<String> nameNormalized = const Value.absent(),
                Value<String> nameEn = const Value.absent(),
                Value<RevelationType> revelationType = const Value.absent(),
                Value<int> ayahCount = const Value.absent(),
                Value<int> startPage = const Value.absent(),
              }) => SurahsCompanion(
                id: id,
                nameAr: nameAr,
                nameNormalized: nameNormalized,
                nameEn: nameEn,
                revelationType: revelationType,
                ayahCount: ayahCount,
                startPage: startPage,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String nameAr,
                required String nameNormalized,
                required String nameEn,
                required RevelationType revelationType,
                required int ayahCount,
                required int startPage,
              }) => SurahsCompanion.insert(
                id: id,
                nameAr: nameAr,
                nameNormalized: nameNormalized,
                nameEn: nameEn,
                revelationType: revelationType,
                ayahCount: ayahCount,
                startPage: startPage,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SurahsTable, SurahRow>(table),
                  $$SurahsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({ayahsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (ayahsRefs) db.ayahs],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (ayahsRefs)
                    await $_getPrefetchedDataByColumns<
                      SurahRow,
                      $SurahsTable,
                      AyahRow,
                      $AyahsTable
                    >(
                      currentTable: table,
                      referencedTable: $$SurahsTableReferences._ayahsRefsTable(
                        db,
                      ),
                      managerFromTypedResult: (p0) =>
                          $$SurahsTableReferences(db, table, p0).ayahsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'surah_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$SurahsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SurahsTable,
      SurahRow,
      $$SurahsTableFilterComposer,
      $$SurahsTableOrderingComposer,
      $$SurahsTableAnnotationComposer,
      $$SurahsTableCreateCompanionBuilder,
      $$SurahsTableUpdateCompanionBuilder,
      (SurahRow, $$SurahsTableReferences),
      SurahRow,
      PrefetchHooks Function({bool ayahsRefs})
    >;
typedef $$AyahsTableCreateCompanionBuilder = AyahsCompanion Function({
  Value<int> id,
  required int surahId,
  required int ayahNumber,
  required int pageNumber,
  required int juzNumber,
  required int hizbNumber,
  required String textUthmani,
  required String textNormalized,
});
typedef $$AyahsTableUpdateCompanionBuilder = AyahsCompanion Function({
  Value<int> id,
  Value<int> surahId,
  Value<int> ayahNumber,
  Value<int> pageNumber,
  Value<int> juzNumber,
  Value<int> hizbNumber,
  Value<String> textUthmani,
  Value<String> textNormalized,
});

final class $$AyahsTableReferences
    extends BaseReferences<_$AppDatabase, $AyahsTable, AyahRow> {
  $$AyahsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $SurahsTable _surahIdTable(_$AppDatabase db) =>
      db.surahs.createAlias('ayahs__surah_id__surahs__id');

  $$SurahsTableProcessedTableManager get surahId {
    final $_column = $_itemColumn<int>('surah_id')!;

    final manager = $$SurahsTableTableManager(
      $_db,
      $_db.surahs,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_surahIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$AyahsTableFilterComposer extends Composer<_$AppDatabase, $AyahsTable> {
  $$AyahsTableFilterComposer({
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

  ColumnFilters<int> get ayahNumber => $composableBuilder(
    column: $table.ayahNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pageNumber => $composableBuilder(
    column: $table.pageNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get juzNumber => $composableBuilder(
    column: $table.juzNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get hizbNumber => $composableBuilder(
    column: $table.hizbNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get textUthmani => $composableBuilder(
    column: $table.textUthmani,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get textNormalized => $composableBuilder(
    column: $table.textNormalized,
    builder: (column) => ColumnFilters(column),
  );

  $$SurahsTableFilterComposer get surahId {
    final $$SurahsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.surahId,
      referencedTable: $db.surahs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SurahsTableFilterComposer(
            $db: $db,
            $table: $db.surahs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AyahsTableOrderingComposer
    extends Composer<_$AppDatabase, $AyahsTable> {
  $$AyahsTableOrderingComposer({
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

  ColumnOrderings<int> get ayahNumber => $composableBuilder(
    column: $table.ayahNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pageNumber => $composableBuilder(
    column: $table.pageNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get juzNumber => $composableBuilder(
    column: $table.juzNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get hizbNumber => $composableBuilder(
    column: $table.hizbNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get textUthmani => $composableBuilder(
    column: $table.textUthmani,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get textNormalized => $composableBuilder(
    column: $table.textNormalized,
    builder: (column) => ColumnOrderings(column),
  );

  $$SurahsTableOrderingComposer get surahId {
    final $$SurahsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.surahId,
      referencedTable: $db.surahs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SurahsTableOrderingComposer(
            $db: $db,
            $table: $db.surahs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AyahsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AyahsTable> {
  $$AyahsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get ayahNumber => $composableBuilder(
    column: $table.ayahNumber,
    builder: (column) => column,
  );

  GeneratedColumn<int> get pageNumber => $composableBuilder(
    column: $table.pageNumber,
    builder: (column) => column,
  );

  GeneratedColumn<int> get juzNumber =>
      $composableBuilder(column: $table.juzNumber, builder: (column) => column);

  GeneratedColumn<int> get hizbNumber => $composableBuilder(
    column: $table.hizbNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get textUthmani => $composableBuilder(
    column: $table.textUthmani,
    builder: (column) => column,
  );

  GeneratedColumn<String> get textNormalized => $composableBuilder(
    column: $table.textNormalized,
    builder: (column) => column,
  );

  $$SurahsTableAnnotationComposer get surahId {
    final $$SurahsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.surahId,
      referencedTable: $db.surahs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SurahsTableAnnotationComposer(
            $db: $db,
            $table: $db.surahs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AyahsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AyahsTable,
          AyahRow,
          $$AyahsTableFilterComposer,
          $$AyahsTableOrderingComposer,
          $$AyahsTableAnnotationComposer,
          $$AyahsTableCreateCompanionBuilder,
          $$AyahsTableUpdateCompanionBuilder,
          (AyahRow, $$AyahsTableReferences),
          AyahRow,
          PrefetchHooks Function({bool surahId})
        > {
  $$AyahsTableTableManager(_$AppDatabase db, $AyahsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AyahsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AyahsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AyahsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> surahId = const Value.absent(),
                Value<int> ayahNumber = const Value.absent(),
                Value<int> pageNumber = const Value.absent(),
                Value<int> juzNumber = const Value.absent(),
                Value<int> hizbNumber = const Value.absent(),
                Value<String> textUthmani = const Value.absent(),
                Value<String> textNormalized = const Value.absent(),
              }) => AyahsCompanion(
                id: id,
                surahId: surahId,
                ayahNumber: ayahNumber,
                pageNumber: pageNumber,
                juzNumber: juzNumber,
                hizbNumber: hizbNumber,
                textUthmani: textUthmani,
                textNormalized: textNormalized,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int surahId,
                required int ayahNumber,
                required int pageNumber,
                required int juzNumber,
                required int hizbNumber,
                required String textUthmani,
                required String textNormalized,
              }) => AyahsCompanion.insert(
                id: id,
                surahId: surahId,
                ayahNumber: ayahNumber,
                pageNumber: pageNumber,
                juzNumber: juzNumber,
                hizbNumber: hizbNumber,
                textUthmani: textUthmani,
                textNormalized: textNormalized,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AyahsTable, AyahRow>(table),
                  $$AyahsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({surahId = false}) {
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
                    if (surahId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.surahId,
                        referencedTable: $$AyahsTableReferences._surahIdTable(
                          db,
                        ),
                        referencedColumn: $$AyahsTableReferences
                            ._surahIdTable(db)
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

typedef $$AyahsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AyahsTable,
      AyahRow,
      $$AyahsTableFilterComposer,
      $$AyahsTableOrderingComposer,
      $$AyahsTableAnnotationComposer,
      $$AyahsTableCreateCompanionBuilder,
      $$AyahsTableUpdateCompanionBuilder,
      (AyahRow, $$AyahsTableReferences),
      AyahRow,
      PrefetchHooks Function({bool surahId})
    >;
typedef $$TafsirEntriesTableCreateCompanionBuilder =
    TafsirEntriesCompanion Function({
      Value<int> id,
      required String sourceId,
      required int ayahId,
      required String textContent,
      required String textNormalized,
      Value<int?> sameAsAyahId,
    });
typedef $$TafsirEntriesTableUpdateCompanionBuilder =
    TafsirEntriesCompanion Function({
      Value<int> id,
      Value<String> sourceId,
      Value<int> ayahId,
      Value<String> textContent,
      Value<String> textNormalized,
      Value<int?> sameAsAyahId,
    });

class $$TafsirEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $TafsirEntriesTable> {
  $$TafsirEntriesTableFilterComposer({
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

  ColumnFilters<String> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ayahId => $composableBuilder(
    column: $table.ayahId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get textContent => $composableBuilder(
    column: $table.textContent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get textNormalized => $composableBuilder(
    column: $table.textNormalized,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sameAsAyahId => $composableBuilder(
    column: $table.sameAsAyahId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TafsirEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $TafsirEntriesTable> {
  $$TafsirEntriesTableOrderingComposer({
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

  ColumnOrderings<String> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ayahId => $composableBuilder(
    column: $table.ayahId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get textContent => $composableBuilder(
    column: $table.textContent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get textNormalized => $composableBuilder(
    column: $table.textNormalized,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sameAsAyahId => $composableBuilder(
    column: $table.sameAsAyahId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TafsirEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $TafsirEntriesTable> {
  $$TafsirEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get sourceId =>
      $composableBuilder(column: $table.sourceId, builder: (column) => column);

  GeneratedColumn<int> get ayahId =>
      $composableBuilder(column: $table.ayahId, builder: (column) => column);

  GeneratedColumn<String> get textContent => $composableBuilder(
    column: $table.textContent,
    builder: (column) => column,
  );

  GeneratedColumn<String> get textNormalized => $composableBuilder(
    column: $table.textNormalized,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sameAsAyahId => $composableBuilder(
    column: $table.sameAsAyahId,
    builder: (column) => column,
  );
}

class $$TafsirEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TafsirEntriesTable,
          TafsirRow,
          $$TafsirEntriesTableFilterComposer,
          $$TafsirEntriesTableOrderingComposer,
          $$TafsirEntriesTableAnnotationComposer,
          $$TafsirEntriesTableCreateCompanionBuilder,
          $$TafsirEntriesTableUpdateCompanionBuilder,
          (
            TafsirRow,
            BaseReferences<_$AppDatabase, $TafsirEntriesTable, TafsirRow>,
          ),
          TafsirRow,
          PrefetchHooks Function()
        > {
  $$TafsirEntriesTableTableManager(_$AppDatabase db, $TafsirEntriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TafsirEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TafsirEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TafsirEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> sourceId = const Value.absent(),
                Value<int> ayahId = const Value.absent(),
                Value<String> textContent = const Value.absent(),
                Value<String> textNormalized = const Value.absent(),
                Value<int?> sameAsAyahId = const Value.absent(),
              }) => TafsirEntriesCompanion(
                id: id,
                sourceId: sourceId,
                ayahId: ayahId,
                textContent: textContent,
                textNormalized: textNormalized,
                sameAsAyahId: sameAsAyahId,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String sourceId,
                required int ayahId,
                required String textContent,
                required String textNormalized,
                Value<int?> sameAsAyahId = const Value.absent(),
              }) => TafsirEntriesCompanion.insert(
                id: id,
                sourceId: sourceId,
                ayahId: ayahId,
                textContent: textContent,
                textNormalized: textNormalized,
                sameAsAyahId: sameAsAyahId,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TafsirEntriesTable, TafsirRow>(table),
                  BaseReferences<_$AppDatabase, $TafsirEntriesTable, TafsirRow>(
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

typedef $$TafsirEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TafsirEntriesTable,
      TafsirRow,
      $$TafsirEntriesTableFilterComposer,
      $$TafsirEntriesTableOrderingComposer,
      $$TafsirEntriesTableAnnotationComposer,
      $$TafsirEntriesTableCreateCompanionBuilder,
      $$TafsirEntriesTableUpdateCompanionBuilder,
      (
        TafsirRow,
        BaseReferences<_$AppDatabase, $TafsirEntriesTable, TafsirRow>,
      ),
      TafsirRow,
      PrefetchHooks Function()
    >;
typedef $$AyahBookmarksTableCreateCompanionBuilder =
    AyahBookmarksCompanion Function({
      required String id,
      required int ayahId,
      required int surahId,
      required int pageNumber,
      Value<String?> colorTag,
      Value<String?> note,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$AyahBookmarksTableUpdateCompanionBuilder =
    AyahBookmarksCompanion Function({
      Value<String> id,
      Value<int> ayahId,
      Value<int> surahId,
      Value<int> pageNumber,
      Value<String?> colorTag,
      Value<String?> note,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$AyahBookmarksTableFilterComposer
    extends Composer<_$AppDatabase, $AyahBookmarksTable> {
  $$AyahBookmarksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ayahId => $composableBuilder(
    column: $table.ayahId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get surahId => $composableBuilder(
    column: $table.surahId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pageNumber => $composableBuilder(
    column: $table.pageNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get colorTag => $composableBuilder(
    column: $table.colorTag,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AyahBookmarksTableOrderingComposer
    extends Composer<_$AppDatabase, $AyahBookmarksTable> {
  $$AyahBookmarksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ayahId => $composableBuilder(
    column: $table.ayahId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get surahId => $composableBuilder(
    column: $table.surahId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pageNumber => $composableBuilder(
    column: $table.pageNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get colorTag => $composableBuilder(
    column: $table.colorTag,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AyahBookmarksTableAnnotationComposer
    extends Composer<_$AppDatabase, $AyahBookmarksTable> {
  $$AyahBookmarksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get ayahId =>
      $composableBuilder(column: $table.ayahId, builder: (column) => column);

  GeneratedColumn<int> get surahId =>
      $composableBuilder(column: $table.surahId, builder: (column) => column);

  GeneratedColumn<int> get pageNumber => $composableBuilder(
    column: $table.pageNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get colorTag =>
      $composableBuilder(column: $table.colorTag, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$AyahBookmarksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AyahBookmarksTable,
          AyahBookmarkRow,
          $$AyahBookmarksTableFilterComposer,
          $$AyahBookmarksTableOrderingComposer,
          $$AyahBookmarksTableAnnotationComposer,
          $$AyahBookmarksTableCreateCompanionBuilder,
          $$AyahBookmarksTableUpdateCompanionBuilder,
          (
            AyahBookmarkRow,
            BaseReferences<_$AppDatabase, $AyahBookmarksTable, AyahBookmarkRow>,
          ),
          AyahBookmarkRow,
          PrefetchHooks Function()
        > {
  $$AyahBookmarksTableTableManager(_$AppDatabase db, $AyahBookmarksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AyahBookmarksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AyahBookmarksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AyahBookmarksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> ayahId = const Value.absent(),
                Value<int> surahId = const Value.absent(),
                Value<int> pageNumber = const Value.absent(),
                Value<String?> colorTag = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AyahBookmarksCompanion(
                id: id,
                ayahId: ayahId,
                surahId: surahId,
                pageNumber: pageNumber,
                colorTag: colorTag,
                note: note,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int ayahId,
                required int surahId,
                required int pageNumber,
                Value<String?> colorTag = const Value.absent(),
                Value<String?> note = const Value.absent(),
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => AyahBookmarksCompanion.insert(
                id: id,
                ayahId: ayahId,
                surahId: surahId,
                pageNumber: pageNumber,
                colorTag: colorTag,
                note: note,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AyahBookmarksTable, AyahBookmarkRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $AyahBookmarksTable,
                    AyahBookmarkRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AyahBookmarksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AyahBookmarksTable,
      AyahBookmarkRow,
      $$AyahBookmarksTableFilterComposer,
      $$AyahBookmarksTableOrderingComposer,
      $$AyahBookmarksTableAnnotationComposer,
      $$AyahBookmarksTableCreateCompanionBuilder,
      $$AyahBookmarksTableUpdateCompanionBuilder,
      (
        AyahBookmarkRow,
        BaseReferences<_$AppDatabase, $AyahBookmarksTable, AyahBookmarkRow>,
      ),
      AyahBookmarkRow,
      PrefetchHooks Function()
    >;
typedef $$TafsirPacksTableCreateCompanionBuilder =
    TafsirPacksCompanion Function({
      required String sourceId,
      required String nameAr,
      required int storedBytes,
      required DateTime installedAt,
      Value<int> rowid,
    });
typedef $$TafsirPacksTableUpdateCompanionBuilder =
    TafsirPacksCompanion Function({
      Value<String> sourceId,
      Value<String> nameAr,
      Value<int> storedBytes,
      Value<DateTime> installedAt,
      Value<int> rowid,
    });

class $$TafsirPacksTableFilterComposer
    extends Composer<_$AppDatabase, $TafsirPacksTable> {
  $$TafsirPacksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nameAr => $composableBuilder(
    column: $table.nameAr,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get storedBytes => $composableBuilder(
    column: $table.storedBytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get installedAt => $composableBuilder(
    column: $table.installedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TafsirPacksTableOrderingComposer
    extends Composer<_$AppDatabase, $TafsirPacksTable> {
  $$TafsirPacksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nameAr => $composableBuilder(
    column: $table.nameAr,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get storedBytes => $composableBuilder(
    column: $table.storedBytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get installedAt => $composableBuilder(
    column: $table.installedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TafsirPacksTableAnnotationComposer
    extends Composer<_$AppDatabase, $TafsirPacksTable> {
  $$TafsirPacksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get sourceId =>
      $composableBuilder(column: $table.sourceId, builder: (column) => column);

  GeneratedColumn<String> get nameAr =>
      $composableBuilder(column: $table.nameAr, builder: (column) => column);

  GeneratedColumn<int> get storedBytes => $composableBuilder(
    column: $table.storedBytes,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get installedAt => $composableBuilder(
    column: $table.installedAt,
    builder: (column) => column,
  );
}

class $$TafsirPacksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TafsirPacksTable,
          TafsirPackRow,
          $$TafsirPacksTableFilterComposer,
          $$TafsirPacksTableOrderingComposer,
          $$TafsirPacksTableAnnotationComposer,
          $$TafsirPacksTableCreateCompanionBuilder,
          $$TafsirPacksTableUpdateCompanionBuilder,
          (
            TafsirPackRow,
            BaseReferences<_$AppDatabase, $TafsirPacksTable, TafsirPackRow>,
          ),
          TafsirPackRow,
          PrefetchHooks Function()
        > {
  $$TafsirPacksTableTableManager(_$AppDatabase db, $TafsirPacksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TafsirPacksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TafsirPacksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TafsirPacksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> sourceId = const Value.absent(),
                Value<String> nameAr = const Value.absent(),
                Value<int> storedBytes = const Value.absent(),
                Value<DateTime> installedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TafsirPacksCompanion(
                sourceId: sourceId,
                nameAr: nameAr,
                storedBytes: storedBytes,
                installedAt: installedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String sourceId,
                required String nameAr,
                required int storedBytes,
                required DateTime installedAt,
                Value<int> rowid = const Value.absent(),
              }) => TafsirPacksCompanion.insert(
                sourceId: sourceId,
                nameAr: nameAr,
                storedBytes: storedBytes,
                installedAt: installedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TafsirPacksTable, TafsirPackRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $TafsirPacksTable,
                    TafsirPackRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TafsirPacksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TafsirPacksTable,
      TafsirPackRow,
      $$TafsirPacksTableFilterComposer,
      $$TafsirPacksTableOrderingComposer,
      $$TafsirPacksTableAnnotationComposer,
      $$TafsirPacksTableCreateCompanionBuilder,
      $$TafsirPacksTableUpdateCompanionBuilder,
      (
        TafsirPackRow,
        BaseReferences<_$AppDatabase, $TafsirPacksTable, TafsirPackRow>,
      ),
      TafsirPackRow,
      PrefetchHooks Function()
    >;
typedef $$AdhkarCategoriesTableCreateCompanionBuilder =
    AdhkarCategoriesCompanion Function({
      Value<int> id,
      required String slug,
      required String titleAr,
      required int sortOrder,
    });
typedef $$AdhkarCategoriesTableUpdateCompanionBuilder =
    AdhkarCategoriesCompanion Function({
      Value<int> id,
      Value<String> slug,
      Value<String> titleAr,
      Value<int> sortOrder,
    });

final class $$AdhkarCategoriesTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $AdhkarCategoriesTable,
          AdhkarCategoryRow
        > {
  $$AdhkarCategoriesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$AdhkarItemsTable, List<AdhkarItemRow>>
  _adhkarItemsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.adhkarItems,
    aliasName: 'adhkar_categories__id__adhkar_items__category_id',
  );

  $$AdhkarItemsTableProcessedTableManager get adhkarItemsRefs {
    final manager = $$AdhkarItemsTableTableManager(
      $_db,
      $_db.adhkarItems,
    ).filter((f) => f.categoryId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_adhkarItemsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$AdhkarCategoriesTableFilterComposer
    extends Composer<_$AppDatabase, $AdhkarCategoriesTable> {
  $$AdhkarCategoriesTableFilterComposer({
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

  ColumnFilters<String> get slug => $composableBuilder(
    column: $table.slug,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get titleAr => $composableBuilder(
    column: $table.titleAr,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> adhkarItemsRefs(
    Expression<bool> Function($$AdhkarItemsTableFilterComposer f) f,
  ) {
    final $$AdhkarItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.adhkarItems,
      getReferencedColumn: (t) => t.categoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AdhkarItemsTableFilterComposer(
            $db: $db,
            $table: $db.adhkarItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$AdhkarCategoriesTableOrderingComposer
    extends Composer<_$AppDatabase, $AdhkarCategoriesTable> {
  $$AdhkarCategoriesTableOrderingComposer({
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

  ColumnOrderings<String> get slug => $composableBuilder(
    column: $table.slug,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get titleAr => $composableBuilder(
    column: $table.titleAr,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AdhkarCategoriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $AdhkarCategoriesTable> {
  $$AdhkarCategoriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get slug =>
      $composableBuilder(column: $table.slug, builder: (column) => column);

  GeneratedColumn<String> get titleAr =>
      $composableBuilder(column: $table.titleAr, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  Expression<T> adhkarItemsRefs<T extends Object>(
    Expression<T> Function($$AdhkarItemsTableAnnotationComposer a) f,
  ) {
    final $$AdhkarItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.adhkarItems,
      getReferencedColumn: (t) => t.categoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AdhkarItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.adhkarItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$AdhkarCategoriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AdhkarCategoriesTable,
          AdhkarCategoryRow,
          $$AdhkarCategoriesTableFilterComposer,
          $$AdhkarCategoriesTableOrderingComposer,
          $$AdhkarCategoriesTableAnnotationComposer,
          $$AdhkarCategoriesTableCreateCompanionBuilder,
          $$AdhkarCategoriesTableUpdateCompanionBuilder,
          (AdhkarCategoryRow, $$AdhkarCategoriesTableReferences),
          AdhkarCategoryRow,
          PrefetchHooks Function({bool adhkarItemsRefs})
        > {
  $$AdhkarCategoriesTableTableManager(
    _$AppDatabase db,
    $AdhkarCategoriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AdhkarCategoriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AdhkarCategoriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AdhkarCategoriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> slug = const Value.absent(),
                Value<String> titleAr = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
              }) => AdhkarCategoriesCompanion(
                id: id,
                slug: slug,
                titleAr: titleAr,
                sortOrder: sortOrder,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String slug,
                required String titleAr,
                required int sortOrder,
              }) => AdhkarCategoriesCompanion.insert(
                id: id,
                slug: slug,
                titleAr: titleAr,
                sortOrder: sortOrder,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AdhkarCategoriesTable, AdhkarCategoryRow>(table),
                  $$AdhkarCategoriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({adhkarItemsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (adhkarItemsRefs) db.adhkarItems],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (adhkarItemsRefs)
                    await $_getPrefetchedDataByColumns<
                      AdhkarCategoryRow,
                      $AdhkarCategoriesTable,
                      AdhkarItemRow,
                      $AdhkarItemsTable
                    >(
                      currentTable: table,
                      referencedTable: $$AdhkarCategoriesTableReferences
                          ._adhkarItemsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$AdhkarCategoriesTableReferences(
                            db,
                            table,
                            p0,
                          ).adhkarItemsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'category_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$AdhkarCategoriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AdhkarCategoriesTable,
      AdhkarCategoryRow,
      $$AdhkarCategoriesTableFilterComposer,
      $$AdhkarCategoriesTableOrderingComposer,
      $$AdhkarCategoriesTableAnnotationComposer,
      $$AdhkarCategoriesTableCreateCompanionBuilder,
      $$AdhkarCategoriesTableUpdateCompanionBuilder,
      (AdhkarCategoryRow, $$AdhkarCategoriesTableReferences),
      AdhkarCategoryRow,
      PrefetchHooks Function({bool adhkarItemsRefs})
    >;
typedef $$AdhkarItemsTableCreateCompanionBuilder =
    AdhkarItemsCompanion Function({
      Value<int> id,
      required int categoryId,
      Value<String?> titleAr,
      Value<String?> textAr,
      Value<int?> refSurahId,
      Value<int?> refStartAyah,
      Value<int?> refEndAyah,
      Value<String?> reference,
      Value<int> repeatTarget,
      required int sortOrder,
    });
typedef $$AdhkarItemsTableUpdateCompanionBuilder =
    AdhkarItemsCompanion Function({
      Value<int> id,
      Value<int> categoryId,
      Value<String?> titleAr,
      Value<String?> textAr,
      Value<int?> refSurahId,
      Value<int?> refStartAyah,
      Value<int?> refEndAyah,
      Value<String?> reference,
      Value<int> repeatTarget,
      Value<int> sortOrder,
    });

final class $$AdhkarItemsTableReferences
    extends BaseReferences<_$AppDatabase, $AdhkarItemsTable, AdhkarItemRow> {
  $$AdhkarItemsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $AdhkarCategoriesTable _categoryIdTable(_$AppDatabase db) => db
      .adhkarCategories
      .createAlias('adhkar_items__category_id__adhkar_categories__id');

  $$AdhkarCategoriesTableProcessedTableManager get categoryId {
    final $_column = $_itemColumn<int>('category_id')!;

    final manager = $$AdhkarCategoriesTableTableManager(
      $_db,
      $_db.adhkarCategories,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_categoryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$AdhkarItemsTableFilterComposer
    extends Composer<_$AppDatabase, $AdhkarItemsTable> {
  $$AdhkarItemsTableFilterComposer({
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

  ColumnFilters<String> get titleAr => $composableBuilder(
    column: $table.titleAr,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get textAr => $composableBuilder(
    column: $table.textAr,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get refSurahId => $composableBuilder(
    column: $table.refSurahId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get refStartAyah => $composableBuilder(
    column: $table.refStartAyah,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get refEndAyah => $composableBuilder(
    column: $table.refEndAyah,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reference => $composableBuilder(
    column: $table.reference,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get repeatTarget => $composableBuilder(
    column: $table.repeatTarget,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  $$AdhkarCategoriesTableFilterComposer get categoryId {
    final $$AdhkarCategoriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.adhkarCategories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AdhkarCategoriesTableFilterComposer(
            $db: $db,
            $table: $db.adhkarCategories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AdhkarItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $AdhkarItemsTable> {
  $$AdhkarItemsTableOrderingComposer({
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

  ColumnOrderings<String> get titleAr => $composableBuilder(
    column: $table.titleAr,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get textAr => $composableBuilder(
    column: $table.textAr,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get refSurahId => $composableBuilder(
    column: $table.refSurahId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get refStartAyah => $composableBuilder(
    column: $table.refStartAyah,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get refEndAyah => $composableBuilder(
    column: $table.refEndAyah,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reference => $composableBuilder(
    column: $table.reference,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get repeatTarget => $composableBuilder(
    column: $table.repeatTarget,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  $$AdhkarCategoriesTableOrderingComposer get categoryId {
    final $$AdhkarCategoriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.adhkarCategories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AdhkarCategoriesTableOrderingComposer(
            $db: $db,
            $table: $db.adhkarCategories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AdhkarItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AdhkarItemsTable> {
  $$AdhkarItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get titleAr =>
      $composableBuilder(column: $table.titleAr, builder: (column) => column);

  GeneratedColumn<String> get textAr =>
      $composableBuilder(column: $table.textAr, builder: (column) => column);

  GeneratedColumn<int> get refSurahId => $composableBuilder(
    column: $table.refSurahId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get refStartAyah => $composableBuilder(
    column: $table.refStartAyah,
    builder: (column) => column,
  );

  GeneratedColumn<int> get refEndAyah => $composableBuilder(
    column: $table.refEndAyah,
    builder: (column) => column,
  );

  GeneratedColumn<String> get reference =>
      $composableBuilder(column: $table.reference, builder: (column) => column);

  GeneratedColumn<int> get repeatTarget => $composableBuilder(
    column: $table.repeatTarget,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  $$AdhkarCategoriesTableAnnotationComposer get categoryId {
    final $$AdhkarCategoriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.adhkarCategories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AdhkarCategoriesTableAnnotationComposer(
            $db: $db,
            $table: $db.adhkarCategories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AdhkarItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AdhkarItemsTable,
          AdhkarItemRow,
          $$AdhkarItemsTableFilterComposer,
          $$AdhkarItemsTableOrderingComposer,
          $$AdhkarItemsTableAnnotationComposer,
          $$AdhkarItemsTableCreateCompanionBuilder,
          $$AdhkarItemsTableUpdateCompanionBuilder,
          (AdhkarItemRow, $$AdhkarItemsTableReferences),
          AdhkarItemRow,
          PrefetchHooks Function({bool categoryId})
        > {
  $$AdhkarItemsTableTableManager(_$AppDatabase db, $AdhkarItemsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AdhkarItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AdhkarItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AdhkarItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> categoryId = const Value.absent(),
                Value<String?> titleAr = const Value.absent(),
                Value<String?> textAr = const Value.absent(),
                Value<int?> refSurahId = const Value.absent(),
                Value<int?> refStartAyah = const Value.absent(),
                Value<int?> refEndAyah = const Value.absent(),
                Value<String?> reference = const Value.absent(),
                Value<int> repeatTarget = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
              }) => AdhkarItemsCompanion(
                id: id,
                categoryId: categoryId,
                titleAr: titleAr,
                textAr: textAr,
                refSurahId: refSurahId,
                refStartAyah: refStartAyah,
                refEndAyah: refEndAyah,
                reference: reference,
                repeatTarget: repeatTarget,
                sortOrder: sortOrder,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int categoryId,
                Value<String?> titleAr = const Value.absent(),
                Value<String?> textAr = const Value.absent(),
                Value<int?> refSurahId = const Value.absent(),
                Value<int?> refStartAyah = const Value.absent(),
                Value<int?> refEndAyah = const Value.absent(),
                Value<String?> reference = const Value.absent(),
                Value<int> repeatTarget = const Value.absent(),
                required int sortOrder,
              }) => AdhkarItemsCompanion.insert(
                id: id,
                categoryId: categoryId,
                titleAr: titleAr,
                textAr: textAr,
                refSurahId: refSurahId,
                refStartAyah: refStartAyah,
                refEndAyah: refEndAyah,
                reference: reference,
                repeatTarget: repeatTarget,
                sortOrder: sortOrder,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AdhkarItemsTable, AdhkarItemRow>(table),
                  $$AdhkarItemsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({categoryId = false}) {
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
                    if (categoryId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.categoryId,
                        referencedTable: $$AdhkarItemsTableReferences
                            ._categoryIdTable(db),
                        referencedColumn: $$AdhkarItemsTableReferences
                            ._categoryIdTable(db)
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

typedef $$AdhkarItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AdhkarItemsTable,
      AdhkarItemRow,
      $$AdhkarItemsTableFilterComposer,
      $$AdhkarItemsTableOrderingComposer,
      $$AdhkarItemsTableAnnotationComposer,
      $$AdhkarItemsTableCreateCompanionBuilder,
      $$AdhkarItemsTableUpdateCompanionBuilder,
      (AdhkarItemRow, $$AdhkarItemsTableReferences),
      AdhkarItemRow,
      PrefetchHooks Function({bool categoryId})
    >;
typedef $$AdhkarDailyProgressTableCreateCompanionBuilder =
    AdhkarDailyProgressCompanion Function({
      required String dateKey,
      required int itemId,
      Value<int> currentCount,
      Value<bool> completed,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$AdhkarDailyProgressTableUpdateCompanionBuilder =
    AdhkarDailyProgressCompanion Function({
      Value<String> dateKey,
      Value<int> itemId,
      Value<int> currentCount,
      Value<bool> completed,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$AdhkarDailyProgressTableFilterComposer
    extends Composer<_$AppDatabase, $AdhkarDailyProgressTable> {
  $$AdhkarDailyProgressTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get dateKey => $composableBuilder(
    column: $table.dateKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get currentCount => $composableBuilder(
    column: $table.currentCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get completed => $composableBuilder(
    column: $table.completed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AdhkarDailyProgressTableOrderingComposer
    extends Composer<_$AppDatabase, $AdhkarDailyProgressTable> {
  $$AdhkarDailyProgressTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get dateKey => $composableBuilder(
    column: $table.dateKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get currentCount => $composableBuilder(
    column: $table.currentCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get completed => $composableBuilder(
    column: $table.completed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AdhkarDailyProgressTableAnnotationComposer
    extends Composer<_$AppDatabase, $AdhkarDailyProgressTable> {
  $$AdhkarDailyProgressTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get dateKey =>
      $composableBuilder(column: $table.dateKey, builder: (column) => column);

  GeneratedColumn<int> get itemId =>
      $composableBuilder(column: $table.itemId, builder: (column) => column);

  GeneratedColumn<int> get currentCount => $composableBuilder(
    column: $table.currentCount,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get completed =>
      $composableBuilder(column: $table.completed, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$AdhkarDailyProgressTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AdhkarDailyProgressTable,
          AdhkarProgressRow,
          $$AdhkarDailyProgressTableFilterComposer,
          $$AdhkarDailyProgressTableOrderingComposer,
          $$AdhkarDailyProgressTableAnnotationComposer,
          $$AdhkarDailyProgressTableCreateCompanionBuilder,
          $$AdhkarDailyProgressTableUpdateCompanionBuilder,
          (
            AdhkarProgressRow,
            BaseReferences<
              _$AppDatabase,
              $AdhkarDailyProgressTable,
              AdhkarProgressRow
            >,
          ),
          AdhkarProgressRow,
          PrefetchHooks Function()
        > {
  $$AdhkarDailyProgressTableTableManager(
    _$AppDatabase db,
    $AdhkarDailyProgressTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AdhkarDailyProgressTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AdhkarDailyProgressTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$AdhkarDailyProgressTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> dateKey = const Value.absent(),
                Value<int> itemId = const Value.absent(),
                Value<int> currentCount = const Value.absent(),
                Value<bool> completed = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AdhkarDailyProgressCompanion(
                dateKey: dateKey,
                itemId: itemId,
                currentCount: currentCount,
                completed: completed,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String dateKey,
                required int itemId,
                Value<int> currentCount = const Value.absent(),
                Value<bool> completed = const Value.absent(),
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => AdhkarDailyProgressCompanion.insert(
                dateKey: dateKey,
                itemId: itemId,
                currentCount: currentCount,
                completed: completed,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AdhkarDailyProgressTable, AdhkarProgressRow>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $AdhkarDailyProgressTable,
                    AdhkarProgressRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AdhkarDailyProgressTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AdhkarDailyProgressTable,
      AdhkarProgressRow,
      $$AdhkarDailyProgressTableFilterComposer,
      $$AdhkarDailyProgressTableOrderingComposer,
      $$AdhkarDailyProgressTableAnnotationComposer,
      $$AdhkarDailyProgressTableCreateCompanionBuilder,
      $$AdhkarDailyProgressTableUpdateCompanionBuilder,
      (
        AdhkarProgressRow,
        BaseReferences<
          _$AppDatabase,
          $AdhkarDailyProgressTable,
          AdhkarProgressRow
        >,
      ),
      AdhkarProgressRow,
      PrefetchHooks Function()
    >;
typedef $$TasbihSessionsTableCreateCompanionBuilder =
    TasbihSessionsCompanion Function({
      Value<int> id,
      required String label,
      Value<int> target,
      Value<int> currentCount,
      Value<int> totalLifetimeCount,
      Value<bool> isActive,
      required DateTime updatedAt,
    });
typedef $$TasbihSessionsTableUpdateCompanionBuilder =
    TasbihSessionsCompanion Function({
      Value<int> id,
      Value<String> label,
      Value<int> target,
      Value<int> currentCount,
      Value<int> totalLifetimeCount,
      Value<bool> isActive,
      Value<DateTime> updatedAt,
    });

class $$TasbihSessionsTableFilterComposer
    extends Composer<_$AppDatabase, $TasbihSessionsTable> {
  $$TasbihSessionsTableFilterComposer({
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

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get target => $composableBuilder(
    column: $table.target,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get currentCount => $composableBuilder(
    column: $table.currentCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalLifetimeCount => $composableBuilder(
    column: $table.totalLifetimeCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TasbihSessionsTableOrderingComposer
    extends Composer<_$AppDatabase, $TasbihSessionsTable> {
  $$TasbihSessionsTableOrderingComposer({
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

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get target => $composableBuilder(
    column: $table.target,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get currentCount => $composableBuilder(
    column: $table.currentCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalLifetimeCount => $composableBuilder(
    column: $table.totalLifetimeCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TasbihSessionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TasbihSessionsTable> {
  $$TasbihSessionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<int> get target =>
      $composableBuilder(column: $table.target, builder: (column) => column);

  GeneratedColumn<int> get currentCount => $composableBuilder(
    column: $table.currentCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get totalLifetimeCount => $composableBuilder(
    column: $table.totalLifetimeCount,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$TasbihSessionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TasbihSessionsTable,
          TasbihSessionRow,
          $$TasbihSessionsTableFilterComposer,
          $$TasbihSessionsTableOrderingComposer,
          $$TasbihSessionsTableAnnotationComposer,
          $$TasbihSessionsTableCreateCompanionBuilder,
          $$TasbihSessionsTableUpdateCompanionBuilder,
          (
            TasbihSessionRow,
            BaseReferences<
              _$AppDatabase,
              $TasbihSessionsTable,
              TasbihSessionRow
            >,
          ),
          TasbihSessionRow,
          PrefetchHooks Function()
        > {
  $$TasbihSessionsTableTableManager(
    _$AppDatabase db,
    $TasbihSessionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TasbihSessionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TasbihSessionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TasbihSessionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> label = const Value.absent(),
                Value<int> target = const Value.absent(),
                Value<int> currentCount = const Value.absent(),
                Value<int> totalLifetimeCount = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => TasbihSessionsCompanion(
                id: id,
                label: label,
                target: target,
                currentCount: currentCount,
                totalLifetimeCount: totalLifetimeCount,
                isActive: isActive,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String label,
                Value<int> target = const Value.absent(),
                Value<int> currentCount = const Value.absent(),
                Value<int> totalLifetimeCount = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                required DateTime updatedAt,
              }) => TasbihSessionsCompanion.insert(
                id: id,
                label: label,
                target: target,
                currentCount: currentCount,
                totalLifetimeCount: totalLifetimeCount,
                isActive: isActive,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TasbihSessionsTable, TasbihSessionRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $TasbihSessionsTable,
                    TasbihSessionRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TasbihSessionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TasbihSessionsTable,
      TasbihSessionRow,
      $$TasbihSessionsTableFilterComposer,
      $$TasbihSessionsTableOrderingComposer,
      $$TasbihSessionsTableAnnotationComposer,
      $$TasbihSessionsTableCreateCompanionBuilder,
      $$TasbihSessionsTableUpdateCompanionBuilder,
      (
        TasbihSessionRow,
        BaseReferences<_$AppDatabase, $TasbihSessionsTable, TasbihSessionRow>,
      ),
      TasbihSessionRow,
      PrefetchHooks Function()
    >;
typedef $$DuasTableCreateCompanionBuilder = DuasCompanion Function({
  Value<int> id,
  required String category,
  Value<String?> titleAr,
  Value<String?> textAr,
  Value<int?> refSurahId,
  Value<int?> refStartAyah,
  Value<int?> refEndAyah,
  Value<String?> reference,
  Value<bool> isFavorite,
});
typedef $$DuasTableUpdateCompanionBuilder = DuasCompanion Function({
  Value<int> id,
  Value<String> category,
  Value<String?> titleAr,
  Value<String?> textAr,
  Value<int?> refSurahId,
  Value<int?> refStartAyah,
  Value<int?> refEndAyah,
  Value<String?> reference,
  Value<bool> isFavorite,
});

class $$DuasTableFilterComposer extends Composer<_$AppDatabase, $DuasTable> {
  $$DuasTableFilterComposer({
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

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get titleAr => $composableBuilder(
    column: $table.titleAr,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get textAr => $composableBuilder(
    column: $table.textAr,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get refSurahId => $composableBuilder(
    column: $table.refSurahId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get refStartAyah => $composableBuilder(
    column: $table.refStartAyah,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get refEndAyah => $composableBuilder(
    column: $table.refEndAyah,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reference => $composableBuilder(
    column: $table.reference,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DuasTableOrderingComposer extends Composer<_$AppDatabase, $DuasTable> {
  $$DuasTableOrderingComposer({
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

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get titleAr => $composableBuilder(
    column: $table.titleAr,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get textAr => $composableBuilder(
    column: $table.textAr,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get refSurahId => $composableBuilder(
    column: $table.refSurahId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get refStartAyah => $composableBuilder(
    column: $table.refStartAyah,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get refEndAyah => $composableBuilder(
    column: $table.refEndAyah,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reference => $composableBuilder(
    column: $table.reference,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DuasTableAnnotationComposer
    extends Composer<_$AppDatabase, $DuasTable> {
  $$DuasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get titleAr =>
      $composableBuilder(column: $table.titleAr, builder: (column) => column);

  GeneratedColumn<String> get textAr =>
      $composableBuilder(column: $table.textAr, builder: (column) => column);

  GeneratedColumn<int> get refSurahId => $composableBuilder(
    column: $table.refSurahId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get refStartAyah => $composableBuilder(
    column: $table.refStartAyah,
    builder: (column) => column,
  );

  GeneratedColumn<int> get refEndAyah => $composableBuilder(
    column: $table.refEndAyah,
    builder: (column) => column,
  );

  GeneratedColumn<String> get reference =>
      $composableBuilder(column: $table.reference, builder: (column) => column);

  GeneratedColumn<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => column,
  );
}

class $$DuasTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DuasTable,
          DuaRow,
          $$DuasTableFilterComposer,
          $$DuasTableOrderingComposer,
          $$DuasTableAnnotationComposer,
          $$DuasTableCreateCompanionBuilder,
          $$DuasTableUpdateCompanionBuilder,
          (DuaRow, BaseReferences<_$AppDatabase, $DuasTable, DuaRow>),
          DuaRow,
          PrefetchHooks Function()
        > {
  $$DuasTableTableManager(_$AppDatabase db, $DuasTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DuasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DuasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DuasTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<String?> titleAr = const Value.absent(),
                Value<String?> textAr = const Value.absent(),
                Value<int?> refSurahId = const Value.absent(),
                Value<int?> refStartAyah = const Value.absent(),
                Value<int?> refEndAyah = const Value.absent(),
                Value<String?> reference = const Value.absent(),
                Value<bool> isFavorite = const Value.absent(),
              }) => DuasCompanion(
                id: id,
                category: category,
                titleAr: titleAr,
                textAr: textAr,
                refSurahId: refSurahId,
                refStartAyah: refStartAyah,
                refEndAyah: refEndAyah,
                reference: reference,
                isFavorite: isFavorite,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String category,
                Value<String?> titleAr = const Value.absent(),
                Value<String?> textAr = const Value.absent(),
                Value<int?> refSurahId = const Value.absent(),
                Value<int?> refStartAyah = const Value.absent(),
                Value<int?> refEndAyah = const Value.absent(),
                Value<String?> reference = const Value.absent(),
                Value<bool> isFavorite = const Value.absent(),
              }) => DuasCompanion.insert(
                id: id,
                category: category,
                titleAr: titleAr,
                textAr: textAr,
                refSurahId: refSurahId,
                refStartAyah: refStartAyah,
                refEndAyah: refEndAyah,
                reference: reference,
                isFavorite: isFavorite,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DuasTable, DuaRow>(table),
                  BaseReferences<_$AppDatabase, $DuasTable, DuaRow>(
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

typedef $$DuasTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DuasTable,
      DuaRow,
      $$DuasTableFilterComposer,
      $$DuasTableOrderingComposer,
      $$DuasTableAnnotationComposer,
      $$DuasTableCreateCompanionBuilder,
      $$DuasTableUpdateCompanionBuilder,
      (DuaRow, BaseReferences<_$AppDatabase, $DuasTable, DuaRow>),
      DuaRow,
      PrefetchHooks Function()
    >;
typedef $$FiqhEntriesTableCreateCompanionBuilder =
    FiqhEntriesCompanion Function({
      Value<int> id,
      required String category,
      required String title,
      required String content,
      Value<bool> isFavorite,
    });
typedef $$FiqhEntriesTableUpdateCompanionBuilder =
    FiqhEntriesCompanion Function({
      Value<int> id,
      Value<String> category,
      Value<String> title,
      Value<String> content,
      Value<bool> isFavorite,
    });

class $$FiqhEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $FiqhEntriesTable> {
  $$FiqhEntriesTableFilterComposer({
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

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => ColumnFilters(column),
  );
}

class $$FiqhEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $FiqhEntriesTable> {
  $$FiqhEntriesTableOrderingComposer({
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

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FiqhEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $FiqhEntriesTable> {
  $$FiqhEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  GeneratedColumn<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => column,
  );
}

class $$FiqhEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FiqhEntriesTable,
          FiqhEntryRow,
          $$FiqhEntriesTableFilterComposer,
          $$FiqhEntriesTableOrderingComposer,
          $$FiqhEntriesTableAnnotationComposer,
          $$FiqhEntriesTableCreateCompanionBuilder,
          $$FiqhEntriesTableUpdateCompanionBuilder,
          (
            FiqhEntryRow,
            BaseReferences<_$AppDatabase, $FiqhEntriesTable, FiqhEntryRow>,
          ),
          FiqhEntryRow,
          PrefetchHooks Function()
        > {
  $$FiqhEntriesTableTableManager(_$AppDatabase db, $FiqhEntriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FiqhEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FiqhEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FiqhEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> content = const Value.absent(),
                Value<bool> isFavorite = const Value.absent(),
              }) => FiqhEntriesCompanion(
                id: id,
                category: category,
                title: title,
                content: content,
                isFavorite: isFavorite,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String category,
                required String title,
                required String content,
                Value<bool> isFavorite = const Value.absent(),
              }) => FiqhEntriesCompanion.insert(
                id: id,
                category: category,
                title: title,
                content: content,
                isFavorite: isFavorite,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FiqhEntriesTable, FiqhEntryRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $FiqhEntriesTable,
                    FiqhEntryRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$FiqhEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FiqhEntriesTable,
      FiqhEntryRow,
      $$FiqhEntriesTableFilterComposer,
      $$FiqhEntriesTableOrderingComposer,
      $$FiqhEntriesTableAnnotationComposer,
      $$FiqhEntriesTableCreateCompanionBuilder,
      $$FiqhEntriesTableUpdateCompanionBuilder,
      (
        FiqhEntryRow,
        BaseReferences<_$AppDatabase, $FiqhEntriesTable, FiqhEntryRow>,
      ),
      FiqhEntryRow,
      PrefetchHooks Function()
    >;
typedef $$KhatmahPlansTableCreateCompanionBuilder =
    KhatmahPlansCompanion Function({
      required String id,
      required String title,
      required DateTime startDate,
      required int targetDays,
      Value<int> startJuz,
      Value<int> currentPage,
      Value<bool> isActive,
      Value<DateTime?> completedAt,
      Value<int> rowid,
    });
typedef $$KhatmahPlansTableUpdateCompanionBuilder =
    KhatmahPlansCompanion Function({
      Value<String> id,
      Value<String> title,
      Value<DateTime> startDate,
      Value<int> targetDays,
      Value<int> startJuz,
      Value<int> currentPage,
      Value<bool> isActive,
      Value<DateTime?> completedAt,
      Value<int> rowid,
    });

class $$KhatmahPlansTableFilterComposer
    extends Composer<_$AppDatabase, $KhatmahPlansTable> {
  $$KhatmahPlansTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get targetDays => $composableBuilder(
    column: $table.targetDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startJuz => $composableBuilder(
    column: $table.startJuz,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get currentPage => $composableBuilder(
    column: $table.currentPage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$KhatmahPlansTableOrderingComposer
    extends Composer<_$AppDatabase, $KhatmahPlansTable> {
  $$KhatmahPlansTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get targetDays => $composableBuilder(
    column: $table.targetDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startJuz => $composableBuilder(
    column: $table.startJuz,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get currentPage => $composableBuilder(
    column: $table.currentPage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$KhatmahPlansTableAnnotationComposer
    extends Composer<_$AppDatabase, $KhatmahPlansTable> {
  $$KhatmahPlansTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<DateTime> get startDate =>
      $composableBuilder(column: $table.startDate, builder: (column) => column);

  GeneratedColumn<int> get targetDays => $composableBuilder(
    column: $table.targetDays,
    builder: (column) => column,
  );

  GeneratedColumn<int> get startJuz =>
      $composableBuilder(column: $table.startJuz, builder: (column) => column);

  GeneratedColumn<int> get currentPage => $composableBuilder(
    column: $table.currentPage,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  GeneratedColumn<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => column,
  );
}

class $$KhatmahPlansTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $KhatmahPlansTable,
          KhatmahPlanRow,
          $$KhatmahPlansTableFilterComposer,
          $$KhatmahPlansTableOrderingComposer,
          $$KhatmahPlansTableAnnotationComposer,
          $$KhatmahPlansTableCreateCompanionBuilder,
          $$KhatmahPlansTableUpdateCompanionBuilder,
          (
            KhatmahPlanRow,
            BaseReferences<_$AppDatabase, $KhatmahPlansTable, KhatmahPlanRow>,
          ),
          KhatmahPlanRow,
          PrefetchHooks Function()
        > {
  $$KhatmahPlansTableTableManager(_$AppDatabase db, $KhatmahPlansTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$KhatmahPlansTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$KhatmahPlansTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$KhatmahPlansTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<DateTime> startDate = const Value.absent(),
                Value<int> targetDays = const Value.absent(),
                Value<int> startJuz = const Value.absent(),
                Value<int> currentPage = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<DateTime?> completedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => KhatmahPlansCompanion(
                id: id,
                title: title,
                startDate: startDate,
                targetDays: targetDays,
                startJuz: startJuz,
                currentPage: currentPage,
                isActive: isActive,
                completedAt: completedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String title,
                required DateTime startDate,
                required int targetDays,
                Value<int> startJuz = const Value.absent(),
                Value<int> currentPage = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<DateTime?> completedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => KhatmahPlansCompanion.insert(
                id: id,
                title: title,
                startDate: startDate,
                targetDays: targetDays,
                startJuz: startJuz,
                currentPage: currentPage,
                isActive: isActive,
                completedAt: completedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$KhatmahPlansTable, KhatmahPlanRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $KhatmahPlansTable,
                    KhatmahPlanRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$KhatmahPlansTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $KhatmahPlansTable,
      KhatmahPlanRow,
      $$KhatmahPlansTableFilterComposer,
      $$KhatmahPlansTableOrderingComposer,
      $$KhatmahPlansTableAnnotationComposer,
      $$KhatmahPlansTableCreateCompanionBuilder,
      $$KhatmahPlansTableUpdateCompanionBuilder,
      (
        KhatmahPlanRow,
        BaseReferences<_$AppDatabase, $KhatmahPlansTable, KhatmahPlanRow>,
      ),
      KhatmahPlanRow,
      PrefetchHooks Function()
    >;
typedef $$CitiesTableCreateCompanionBuilder = CitiesCompanion Function({
  Value<int> id,
  required String nameAr,
  Value<String?> regionAr,
  required String nameNormalized,
  required String countryCode,
  required String countryNameAr,
  required double latitude,
  required double longitude,
  required String timeZone,
  required CalcMethod defaultCalcMethod,
});
typedef $$CitiesTableUpdateCompanionBuilder = CitiesCompanion Function({
  Value<int> id,
  Value<String> nameAr,
  Value<String?> regionAr,
  Value<String> nameNormalized,
  Value<String> countryCode,
  Value<String> countryNameAr,
  Value<double> latitude,
  Value<double> longitude,
  Value<String> timeZone,
  Value<CalcMethod> defaultCalcMethod,
});

class $$CitiesTableFilterComposer
    extends Composer<_$AppDatabase, $CitiesTable> {
  $$CitiesTableFilterComposer({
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

  ColumnFilters<String> get nameAr => $composableBuilder(
    column: $table.nameAr,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get regionAr => $composableBuilder(
    column: $table.regionAr,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nameNormalized => $composableBuilder(
    column: $table.nameNormalized,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get countryCode => $composableBuilder(
    column: $table.countryCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get countryNameAr => $composableBuilder(
    column: $table.countryNameAr,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get latitude => $composableBuilder(
    column: $table.latitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get longitude => $composableBuilder(
    column: $table.longitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get timeZone => $composableBuilder(
    column: $table.timeZone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<CalcMethod, CalcMethod, String>
  get defaultCalcMethod => $composableBuilder(
    column: $table.defaultCalcMethod,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );
}

class $$CitiesTableOrderingComposer
    extends Composer<_$AppDatabase, $CitiesTable> {
  $$CitiesTableOrderingComposer({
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

  ColumnOrderings<String> get nameAr => $composableBuilder(
    column: $table.nameAr,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get regionAr => $composableBuilder(
    column: $table.regionAr,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nameNormalized => $composableBuilder(
    column: $table.nameNormalized,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get countryCode => $composableBuilder(
    column: $table.countryCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get countryNameAr => $composableBuilder(
    column: $table.countryNameAr,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get latitude => $composableBuilder(
    column: $table.latitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get longitude => $composableBuilder(
    column: $table.longitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get timeZone => $composableBuilder(
    column: $table.timeZone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get defaultCalcMethod => $composableBuilder(
    column: $table.defaultCalcMethod,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CitiesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CitiesTable> {
  $$CitiesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nameAr =>
      $composableBuilder(column: $table.nameAr, builder: (column) => column);

  GeneratedColumn<String> get regionAr =>
      $composableBuilder(column: $table.regionAr, builder: (column) => column);

  GeneratedColumn<String> get nameNormalized => $composableBuilder(
    column: $table.nameNormalized,
    builder: (column) => column,
  );

  GeneratedColumn<String> get countryCode => $composableBuilder(
    column: $table.countryCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get countryNameAr => $composableBuilder(
    column: $table.countryNameAr,
    builder: (column) => column,
  );

  GeneratedColumn<double> get latitude =>
      $composableBuilder(column: $table.latitude, builder: (column) => column);

  GeneratedColumn<double> get longitude =>
      $composableBuilder(column: $table.longitude, builder: (column) => column);

  GeneratedColumn<String> get timeZone =>
      $composableBuilder(column: $table.timeZone, builder: (column) => column);

  GeneratedColumnWithTypeConverter<CalcMethod, String> get defaultCalcMethod =>
      $composableBuilder(
        column: $table.defaultCalcMethod,
        builder: (column) => column,
      );
}

class $$CitiesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CitiesTable,
          CityRow,
          $$CitiesTableFilterComposer,
          $$CitiesTableOrderingComposer,
          $$CitiesTableAnnotationComposer,
          $$CitiesTableCreateCompanionBuilder,
          $$CitiesTableUpdateCompanionBuilder,
          (CityRow, BaseReferences<_$AppDatabase, $CitiesTable, CityRow>),
          CityRow,
          PrefetchHooks Function()
        > {
  $$CitiesTableTableManager(_$AppDatabase db, $CitiesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CitiesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CitiesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CitiesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> nameAr = const Value.absent(),
                Value<String?> regionAr = const Value.absent(),
                Value<String> nameNormalized = const Value.absent(),
                Value<String> countryCode = const Value.absent(),
                Value<String> countryNameAr = const Value.absent(),
                Value<double> latitude = const Value.absent(),
                Value<double> longitude = const Value.absent(),
                Value<String> timeZone = const Value.absent(),
                Value<CalcMethod> defaultCalcMethod = const Value.absent(),
              }) => CitiesCompanion(
                id: id,
                nameAr: nameAr,
                regionAr: regionAr,
                nameNormalized: nameNormalized,
                countryCode: countryCode,
                countryNameAr: countryNameAr,
                latitude: latitude,
                longitude: longitude,
                timeZone: timeZone,
                defaultCalcMethod: defaultCalcMethod,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String nameAr,
                Value<String?> regionAr = const Value.absent(),
                required String nameNormalized,
                required String countryCode,
                required String countryNameAr,
                required double latitude,
                required double longitude,
                required String timeZone,
                required CalcMethod defaultCalcMethod,
              }) => CitiesCompanion.insert(
                id: id,
                nameAr: nameAr,
                regionAr: regionAr,
                nameNormalized: nameNormalized,
                countryCode: countryCode,
                countryNameAr: countryNameAr,
                latitude: latitude,
                longitude: longitude,
                timeZone: timeZone,
                defaultCalcMethod: defaultCalcMethod,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CitiesTable, CityRow>(table),
                  BaseReferences<_$AppDatabase, $CitiesTable, CityRow>(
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

typedef $$CitiesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CitiesTable,
      CityRow,
      $$CitiesTableFilterComposer,
      $$CitiesTableOrderingComposer,
      $$CitiesTableAnnotationComposer,
      $$CitiesTableCreateCompanionBuilder,
      $$CitiesTableUpdateCompanionBuilder,
      (CityRow, BaseReferences<_$AppDatabase, $CitiesTable, CityRow>),
      CityRow,
      PrefetchHooks Function()
    >;
typedef $$ContentVersionsTableCreateCompanionBuilder =
    ContentVersionsCompanion Function({
      required String dataset,
      required int version,
      required DateTime importedAt,
      Value<int> rowid,
    });
typedef $$ContentVersionsTableUpdateCompanionBuilder =
    ContentVersionsCompanion Function({
      Value<String> dataset,
      Value<int> version,
      Value<DateTime> importedAt,
      Value<int> rowid,
    });

class $$ContentVersionsTableFilterComposer
    extends Composer<_$AppDatabase, $ContentVersionsTable> {
  $$ContentVersionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get dataset => $composableBuilder(
    column: $table.dataset,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get importedAt => $composableBuilder(
    column: $table.importedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ContentVersionsTableOrderingComposer
    extends Composer<_$AppDatabase, $ContentVersionsTable> {
  $$ContentVersionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get dataset => $composableBuilder(
    column: $table.dataset,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get importedAt => $composableBuilder(
    column: $table.importedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ContentVersionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ContentVersionsTable> {
  $$ContentVersionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get dataset =>
      $composableBuilder(column: $table.dataset, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<DateTime> get importedAt => $composableBuilder(
    column: $table.importedAt,
    builder: (column) => column,
  );
}

class $$ContentVersionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ContentVersionsTable,
          ContentVersionRow,
          $$ContentVersionsTableFilterComposer,
          $$ContentVersionsTableOrderingComposer,
          $$ContentVersionsTableAnnotationComposer,
          $$ContentVersionsTableCreateCompanionBuilder,
          $$ContentVersionsTableUpdateCompanionBuilder,
          (
            ContentVersionRow,
            BaseReferences<
              _$AppDatabase,
              $ContentVersionsTable,
              ContentVersionRow
            >,
          ),
          ContentVersionRow,
          PrefetchHooks Function()
        > {
  $$ContentVersionsTableTableManager(
    _$AppDatabase db,
    $ContentVersionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ContentVersionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ContentVersionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ContentVersionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> dataset = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<DateTime> importedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ContentVersionsCompanion(
                dataset: dataset,
                version: version,
                importedAt: importedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String dataset,
                required int version,
                required DateTime importedAt,
                Value<int> rowid = const Value.absent(),
              }) => ContentVersionsCompanion.insert(
                dataset: dataset,
                version: version,
                importedAt: importedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ContentVersionsTable, ContentVersionRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ContentVersionsTable,
                    ContentVersionRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ContentVersionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ContentVersionsTable,
      ContentVersionRow,
      $$ContentVersionsTableFilterComposer,
      $$ContentVersionsTableOrderingComposer,
      $$ContentVersionsTableAnnotationComposer,
      $$ContentVersionsTableCreateCompanionBuilder,
      $$ContentVersionsTableUpdateCompanionBuilder,
      (
        ContentVersionRow,
        BaseReferences<_$AppDatabase, $ContentVersionsTable, ContentVersionRow>,
      ),
      ContentVersionRow,
      PrefetchHooks Function()
    >;
typedef $$PrayerLogEntriesTableCreateCompanionBuilder =
    PrayerLogEntriesCompanion Function({
      required String dateKey,
      Value<bool> fajr,
      Value<bool> dhuhr,
      Value<bool> asr,
      Value<bool> maghrib,
      Value<bool> isha,
      Value<bool> adhkarMorning,
      Value<bool> adhkarEvening,
      Value<bool> wirdDone,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$PrayerLogEntriesTableUpdateCompanionBuilder =
    PrayerLogEntriesCompanion Function({
      Value<String> dateKey,
      Value<bool> fajr,
      Value<bool> dhuhr,
      Value<bool> asr,
      Value<bool> maghrib,
      Value<bool> isha,
      Value<bool> adhkarMorning,
      Value<bool> adhkarEvening,
      Value<bool> wirdDone,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$PrayerLogEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $PrayerLogEntriesTable> {
  $$PrayerLogEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get dateKey => $composableBuilder(
    column: $table.dateKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get fajr => $composableBuilder(
    column: $table.fajr,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get dhuhr => $composableBuilder(
    column: $table.dhuhr,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get asr => $composableBuilder(
    column: $table.asr,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get maghrib => $composableBuilder(
    column: $table.maghrib,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isha => $composableBuilder(
    column: $table.isha,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get adhkarMorning => $composableBuilder(
    column: $table.adhkarMorning,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get adhkarEvening => $composableBuilder(
    column: $table.adhkarEvening,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get wirdDone => $composableBuilder(
    column: $table.wirdDone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PrayerLogEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $PrayerLogEntriesTable> {
  $$PrayerLogEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get dateKey => $composableBuilder(
    column: $table.dateKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get fajr => $composableBuilder(
    column: $table.fajr,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get dhuhr => $composableBuilder(
    column: $table.dhuhr,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get asr => $composableBuilder(
    column: $table.asr,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get maghrib => $composableBuilder(
    column: $table.maghrib,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isha => $composableBuilder(
    column: $table.isha,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get adhkarMorning => $composableBuilder(
    column: $table.adhkarMorning,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get adhkarEvening => $composableBuilder(
    column: $table.adhkarEvening,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get wirdDone => $composableBuilder(
    column: $table.wirdDone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PrayerLogEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $PrayerLogEntriesTable> {
  $$PrayerLogEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get dateKey =>
      $composableBuilder(column: $table.dateKey, builder: (column) => column);

  GeneratedColumn<bool> get fajr =>
      $composableBuilder(column: $table.fajr, builder: (column) => column);

  GeneratedColumn<bool> get dhuhr =>
      $composableBuilder(column: $table.dhuhr, builder: (column) => column);

  GeneratedColumn<bool> get asr =>
      $composableBuilder(column: $table.asr, builder: (column) => column);

  GeneratedColumn<bool> get maghrib =>
      $composableBuilder(column: $table.maghrib, builder: (column) => column);

  GeneratedColumn<bool> get isha =>
      $composableBuilder(column: $table.isha, builder: (column) => column);

  GeneratedColumn<bool> get adhkarMorning => $composableBuilder(
    column: $table.adhkarMorning,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get adhkarEvening => $composableBuilder(
    column: $table.adhkarEvening,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get wirdDone =>
      $composableBuilder(column: $table.wirdDone, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$PrayerLogEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PrayerLogEntriesTable,
          PrayerLogRow,
          $$PrayerLogEntriesTableFilterComposer,
          $$PrayerLogEntriesTableOrderingComposer,
          $$PrayerLogEntriesTableAnnotationComposer,
          $$PrayerLogEntriesTableCreateCompanionBuilder,
          $$PrayerLogEntriesTableUpdateCompanionBuilder,
          (
            PrayerLogRow,
            BaseReferences<_$AppDatabase, $PrayerLogEntriesTable, PrayerLogRow>,
          ),
          PrayerLogRow,
          PrefetchHooks Function()
        > {
  $$PrayerLogEntriesTableTableManager(
    _$AppDatabase db,
    $PrayerLogEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PrayerLogEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PrayerLogEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PrayerLogEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> dateKey = const Value.absent(),
                Value<bool> fajr = const Value.absent(),
                Value<bool> dhuhr = const Value.absent(),
                Value<bool> asr = const Value.absent(),
                Value<bool> maghrib = const Value.absent(),
                Value<bool> isha = const Value.absent(),
                Value<bool> adhkarMorning = const Value.absent(),
                Value<bool> adhkarEvening = const Value.absent(),
                Value<bool> wirdDone = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PrayerLogEntriesCompanion(
                dateKey: dateKey,
                fajr: fajr,
                dhuhr: dhuhr,
                asr: asr,
                maghrib: maghrib,
                isha: isha,
                adhkarMorning: adhkarMorning,
                adhkarEvening: adhkarEvening,
                wirdDone: wirdDone,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String dateKey,
                Value<bool> fajr = const Value.absent(),
                Value<bool> dhuhr = const Value.absent(),
                Value<bool> asr = const Value.absent(),
                Value<bool> maghrib = const Value.absent(),
                Value<bool> isha = const Value.absent(),
                Value<bool> adhkarMorning = const Value.absent(),
                Value<bool> adhkarEvening = const Value.absent(),
                Value<bool> wirdDone = const Value.absent(),
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => PrayerLogEntriesCompanion.insert(
                dateKey: dateKey,
                fajr: fajr,
                dhuhr: dhuhr,
                asr: asr,
                maghrib: maghrib,
                isha: isha,
                adhkarMorning: adhkarMorning,
                adhkarEvening: adhkarEvening,
                wirdDone: wirdDone,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PrayerLogEntriesTable, PrayerLogRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $PrayerLogEntriesTable,
                    PrayerLogRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PrayerLogEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PrayerLogEntriesTable,
      PrayerLogRow,
      $$PrayerLogEntriesTableFilterComposer,
      $$PrayerLogEntriesTableOrderingComposer,
      $$PrayerLogEntriesTableAnnotationComposer,
      $$PrayerLogEntriesTableCreateCompanionBuilder,
      $$PrayerLogEntriesTableUpdateCompanionBuilder,
      (
        PrayerLogRow,
        BaseReferences<_$AppDatabase, $PrayerLogEntriesTable, PrayerLogRow>,
      ),
      PrayerLogRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $AyahsFtsTableManager get ayahsFts =>
      $AyahsFtsTableManager(_db, _db.ayahsFts);
  $$SurahsTableTableManager get surahs =>
      $$SurahsTableTableManager(_db, _db.surahs);
  $$AyahsTableTableManager get ayahs =>
      $$AyahsTableTableManager(_db, _db.ayahs);
  $$TafsirEntriesTableTableManager get tafsirEntries =>
      $$TafsirEntriesTableTableManager(_db, _db.tafsirEntries);
  $$AyahBookmarksTableTableManager get ayahBookmarks =>
      $$AyahBookmarksTableTableManager(_db, _db.ayahBookmarks);
  $$TafsirPacksTableTableManager get tafsirPacks =>
      $$TafsirPacksTableTableManager(_db, _db.tafsirPacks);
  $$AdhkarCategoriesTableTableManager get adhkarCategories =>
      $$AdhkarCategoriesTableTableManager(_db, _db.adhkarCategories);
  $$AdhkarItemsTableTableManager get adhkarItems =>
      $$AdhkarItemsTableTableManager(_db, _db.adhkarItems);
  $$AdhkarDailyProgressTableTableManager get adhkarDailyProgress =>
      $$AdhkarDailyProgressTableTableManager(_db, _db.adhkarDailyProgress);
  $$TasbihSessionsTableTableManager get tasbihSessions =>
      $$TasbihSessionsTableTableManager(_db, _db.tasbihSessions);
  $$DuasTableTableManager get duas => $$DuasTableTableManager(_db, _db.duas);
  $$FiqhEntriesTableTableManager get fiqhEntries =>
      $$FiqhEntriesTableTableManager(_db, _db.fiqhEntries);
  $$KhatmahPlansTableTableManager get khatmahPlans =>
      $$KhatmahPlansTableTableManager(_db, _db.khatmahPlans);
  $$CitiesTableTableManager get cities =>
      $$CitiesTableTableManager(_db, _db.cities);
  $$ContentVersionsTableTableManager get contentVersions =>
      $$ContentVersionsTableTableManager(_db, _db.contentVersions);
  $$PrayerLogEntriesTableTableManager get prayerLogEntries =>
      $$PrayerLogEntriesTableTableManager(_db, _db.prayerLogEntries);
}

class SearchAyahsFtsResult {
  final AyahRow ayahs;
  final String surahNameAr;
  SearchAyahsFtsResult({required this.ayahs, required this.surahNameAr});
}
