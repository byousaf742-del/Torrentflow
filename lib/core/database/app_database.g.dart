// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $TorrentsTable extends Torrents with TableInfo<$TorrentsTable, Torrent> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TorrentsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _infoHashMeta = const VerificationMeta(
    'infoHash',
  );
  @override
  late final GeneratedColumn<String> infoHash = GeneratedColumn<String>(
    'info_hash',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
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
  static const VerificationMeta _magnetLinkMeta = const VerificationMeta(
    'magnetLink',
  );
  @override
  late final GeneratedColumn<String> magnetLink = GeneratedColumn<String>(
    'magnet_link',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _torrentFilePathMeta = const VerificationMeta(
    'torrentFilePath',
  );
  @override
  late final GeneratedColumn<String> torrentFilePath = GeneratedColumn<String>(
    'torrent_file_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _downloadPathMeta = const VerificationMeta(
    'downloadPath',
  );
  @override
  late final GeneratedColumn<String> downloadPath = GeneratedColumn<String>(
    'download_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _totalSizeMeta = const VerificationMeta(
    'totalSize',
  );
  @override
  late final GeneratedColumn<int> totalSize = GeneratedColumn<int>(
    'total_size',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _progressMeta = const VerificationMeta(
    'progress',
  );
  @override
  late final GeneratedColumn<double> progress = GeneratedColumn<double>(
    'progress',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _downloadRateMeta = const VerificationMeta(
    'downloadRate',
  );
  @override
  late final GeneratedColumn<int> downloadRate = GeneratedColumn<int>(
    'download_rate',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _uploadRateMeta = const VerificationMeta(
    'uploadRate',
  );
  @override
  late final GeneratedColumn<int> uploadRate = GeneratedColumn<int>(
    'upload_rate',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('queued'),
  );
  static const VerificationMeta _isPublishedMeta = const VerificationMeta(
    'isPublished',
  );
  @override
  late final GeneratedColumn<bool> isPublished = GeneratedColumn<bool>(
    'is_published',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_published" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _publishedPathMeta = const VerificationMeta(
    'publishedPath',
  );
  @override
  late final GeneratedColumn<String> publishedPath = GeneratedColumn<String>(
    'published_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _addedAtMeta = const VerificationMeta(
    'addedAt',
  );
  @override
  late final GeneratedColumn<DateTime> addedAt = GeneratedColumn<DateTime>(
    'added_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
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
    infoHash,
    name,
    magnetLink,
    torrentFilePath,
    downloadPath,
    totalSize,
    progress,
    downloadRate,
    uploadRate,
    status,
    isPublished,
    publishedPath,
    addedAt,
    completedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'torrents';
  @override
  VerificationContext validateIntegrity(
    Insertable<Torrent> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('info_hash')) {
      context.handle(
        _infoHashMeta,
        infoHash.isAcceptableOrUnknown(data['info_hash']!, _infoHashMeta),
      );
    } else if (isInserting) {
      context.missing(_infoHashMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('magnet_link')) {
      context.handle(
        _magnetLinkMeta,
        magnetLink.isAcceptableOrUnknown(data['magnet_link']!, _magnetLinkMeta),
      );
    }
    if (data.containsKey('torrent_file_path')) {
      context.handle(
        _torrentFilePathMeta,
        torrentFilePath.isAcceptableOrUnknown(
          data['torrent_file_path']!,
          _torrentFilePathMeta,
        ),
      );
    }
    if (data.containsKey('download_path')) {
      context.handle(
        _downloadPathMeta,
        downloadPath.isAcceptableOrUnknown(
          data['download_path']!,
          _downloadPathMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_downloadPathMeta);
    }
    if (data.containsKey('total_size')) {
      context.handle(
        _totalSizeMeta,
        totalSize.isAcceptableOrUnknown(data['total_size']!, _totalSizeMeta),
      );
    }
    if (data.containsKey('progress')) {
      context.handle(
        _progressMeta,
        progress.isAcceptableOrUnknown(data['progress']!, _progressMeta),
      );
    }
    if (data.containsKey('download_rate')) {
      context.handle(
        _downloadRateMeta,
        downloadRate.isAcceptableOrUnknown(
          data['download_rate']!,
          _downloadRateMeta,
        ),
      );
    }
    if (data.containsKey('upload_rate')) {
      context.handle(
        _uploadRateMeta,
        uploadRate.isAcceptableOrUnknown(data['upload_rate']!, _uploadRateMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('is_published')) {
      context.handle(
        _isPublishedMeta,
        isPublished.isAcceptableOrUnknown(
          data['is_published']!,
          _isPublishedMeta,
        ),
      );
    }
    if (data.containsKey('published_path')) {
      context.handle(
        _publishedPathMeta,
        publishedPath.isAcceptableOrUnknown(
          data['published_path']!,
          _publishedPathMeta,
        ),
      );
    }
    if (data.containsKey('added_at')) {
      context.handle(
        _addedAtMeta,
        addedAt.isAcceptableOrUnknown(data['added_at']!, _addedAtMeta),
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
  Torrent map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Torrent(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      infoHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}info_hash'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      magnetLink: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}magnet_link'],
      ),
      torrentFilePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}torrent_file_path'],
      ),
      downloadPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}download_path'],
      )!,
      totalSize: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_size'],
      )!,
      progress: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}progress'],
      )!,
      downloadRate: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}download_rate'],
      )!,
      uploadRate: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}upload_rate'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      isPublished: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_published'],
      )!,
      publishedPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}published_path'],
      ),
      addedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}added_at'],
      )!,
      completedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}completed_at'],
      ),
    );
  }

  @override
  $TorrentsTable createAlias(String alias) {
    return $TorrentsTable(attachedDatabase, alias);
  }
}

class Torrent extends DataClass implements Insertable<Torrent> {
  final int id;
  final String infoHash;
  final String name;
  final String? magnetLink;
  final String? torrentFilePath;
  final String downloadPath;
  final int totalSize;
  final double progress;
  final int downloadRate;
  final int uploadRate;
  final String status;
  final bool isPublished;
  final String? publishedPath;
  final DateTime addedAt;
  final DateTime? completedAt;
  const Torrent({
    required this.id,
    required this.infoHash,
    required this.name,
    this.magnetLink,
    this.torrentFilePath,
    required this.downloadPath,
    required this.totalSize,
    required this.progress,
    required this.downloadRate,
    required this.uploadRate,
    required this.status,
    required this.isPublished,
    this.publishedPath,
    required this.addedAt,
    this.completedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['info_hash'] = Variable<String>(infoHash);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || magnetLink != null) {
      map['magnet_link'] = Variable<String>(magnetLink);
    }
    if (!nullToAbsent || torrentFilePath != null) {
      map['torrent_file_path'] = Variable<String>(torrentFilePath);
    }
    map['download_path'] = Variable<String>(downloadPath);
    map['total_size'] = Variable<int>(totalSize);
    map['progress'] = Variable<double>(progress);
    map['download_rate'] = Variable<int>(downloadRate);
    map['upload_rate'] = Variable<int>(uploadRate);
    map['status'] = Variable<String>(status);
    map['is_published'] = Variable<bool>(isPublished);
    if (!nullToAbsent || publishedPath != null) {
      map['published_path'] = Variable<String>(publishedPath);
    }
    map['added_at'] = Variable<DateTime>(addedAt);
    if (!nullToAbsent || completedAt != null) {
      map['completed_at'] = Variable<DateTime>(completedAt);
    }
    return map;
  }

  TorrentsCompanion toCompanion(bool nullToAbsent) {
    return TorrentsCompanion(
      id: Value(id),
      infoHash: Value(infoHash),
      name: Value(name),
      magnetLink: magnetLink == null && nullToAbsent
          ? const Value.absent()
          : Value(magnetLink),
      torrentFilePath: torrentFilePath == null && nullToAbsent
          ? const Value.absent()
          : Value(torrentFilePath),
      downloadPath: Value(downloadPath),
      totalSize: Value(totalSize),
      progress: Value(progress),
      downloadRate: Value(downloadRate),
      uploadRate: Value(uploadRate),
      status: Value(status),
      isPublished: Value(isPublished),
      publishedPath: publishedPath == null && nullToAbsent
          ? const Value.absent()
          : Value(publishedPath),
      addedAt: Value(addedAt),
      completedAt: completedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(completedAt),
    );
  }

  factory Torrent.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Torrent(
      id: serializer.fromJson<int>(json['id']),
      infoHash: serializer.fromJson<String>(json['infoHash']),
      name: serializer.fromJson<String>(json['name']),
      magnetLink: serializer.fromJson<String?>(json['magnetLink']),
      torrentFilePath: serializer.fromJson<String?>(json['torrentFilePath']),
      downloadPath: serializer.fromJson<String>(json['downloadPath']),
      totalSize: serializer.fromJson<int>(json['totalSize']),
      progress: serializer.fromJson<double>(json['progress']),
      downloadRate: serializer.fromJson<int>(json['downloadRate']),
      uploadRate: serializer.fromJson<int>(json['uploadRate']),
      status: serializer.fromJson<String>(json['status']),
      isPublished: serializer.fromJson<bool>(json['isPublished']),
      publishedPath: serializer.fromJson<String?>(json['publishedPath']),
      addedAt: serializer.fromJson<DateTime>(json['addedAt']),
      completedAt: serializer.fromJson<DateTime?>(json['completedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'infoHash': serializer.toJson<String>(infoHash),
      'name': serializer.toJson<String>(name),
      'magnetLink': serializer.toJson<String?>(magnetLink),
      'torrentFilePath': serializer.toJson<String?>(torrentFilePath),
      'downloadPath': serializer.toJson<String>(downloadPath),
      'totalSize': serializer.toJson<int>(totalSize),
      'progress': serializer.toJson<double>(progress),
      'downloadRate': serializer.toJson<int>(downloadRate),
      'uploadRate': serializer.toJson<int>(uploadRate),
      'status': serializer.toJson<String>(status),
      'isPublished': serializer.toJson<bool>(isPublished),
      'publishedPath': serializer.toJson<String?>(publishedPath),
      'addedAt': serializer.toJson<DateTime>(addedAt),
      'completedAt': serializer.toJson<DateTime?>(completedAt),
    };
  }

  Torrent copyWith({
    int? id,
    String? infoHash,
    String? name,
    Value<String?> magnetLink = const Value.absent(),
    Value<String?> torrentFilePath = const Value.absent(),
    String? downloadPath,
    int? totalSize,
    double? progress,
    int? downloadRate,
    int? uploadRate,
    String? status,
    bool? isPublished,
    Value<String?> publishedPath = const Value.absent(),
    DateTime? addedAt,
    Value<DateTime?> completedAt = const Value.absent(),
  }) => Torrent(
    id: id ?? this.id,
    infoHash: infoHash ?? this.infoHash,
    name: name ?? this.name,
    magnetLink: magnetLink.present ? magnetLink.value : this.magnetLink,
    torrentFilePath: torrentFilePath.present
        ? torrentFilePath.value
        : this.torrentFilePath,
    downloadPath: downloadPath ?? this.downloadPath,
    totalSize: totalSize ?? this.totalSize,
    progress: progress ?? this.progress,
    downloadRate: downloadRate ?? this.downloadRate,
    uploadRate: uploadRate ?? this.uploadRate,
    status: status ?? this.status,
    isPublished: isPublished ?? this.isPublished,
    publishedPath: publishedPath.present
        ? publishedPath.value
        : this.publishedPath,
    addedAt: addedAt ?? this.addedAt,
    completedAt: completedAt.present ? completedAt.value : this.completedAt,
  );
  Torrent copyWithCompanion(TorrentsCompanion data) {
    return Torrent(
      id: data.id.present ? data.id.value : this.id,
      infoHash: data.infoHash.present ? data.infoHash.value : this.infoHash,
      name: data.name.present ? data.name.value : this.name,
      magnetLink: data.magnetLink.present
          ? data.magnetLink.value
          : this.magnetLink,
      torrentFilePath: data.torrentFilePath.present
          ? data.torrentFilePath.value
          : this.torrentFilePath,
      downloadPath: data.downloadPath.present
          ? data.downloadPath.value
          : this.downloadPath,
      totalSize: data.totalSize.present ? data.totalSize.value : this.totalSize,
      progress: data.progress.present ? data.progress.value : this.progress,
      downloadRate: data.downloadRate.present
          ? data.downloadRate.value
          : this.downloadRate,
      uploadRate: data.uploadRate.present
          ? data.uploadRate.value
          : this.uploadRate,
      status: data.status.present ? data.status.value : this.status,
      isPublished: data.isPublished.present
          ? data.isPublished.value
          : this.isPublished,
      publishedPath: data.publishedPath.present
          ? data.publishedPath.value
          : this.publishedPath,
      addedAt: data.addedAt.present ? data.addedAt.value : this.addedAt,
      completedAt: data.completedAt.present
          ? data.completedAt.value
          : this.completedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Torrent(')
          ..write('id: $id, ')
          ..write('infoHash: $infoHash, ')
          ..write('name: $name, ')
          ..write('magnetLink: $magnetLink, ')
          ..write('torrentFilePath: $torrentFilePath, ')
          ..write('downloadPath: $downloadPath, ')
          ..write('totalSize: $totalSize, ')
          ..write('progress: $progress, ')
          ..write('downloadRate: $downloadRate, ')
          ..write('uploadRate: $uploadRate, ')
          ..write('status: $status, ')
          ..write('isPublished: $isPublished, ')
          ..write('publishedPath: $publishedPath, ')
          ..write('addedAt: $addedAt, ')
          ..write('completedAt: $completedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    infoHash,
    name,
    magnetLink,
    torrentFilePath,
    downloadPath,
    totalSize,
    progress,
    downloadRate,
    uploadRate,
    status,
    isPublished,
    publishedPath,
    addedAt,
    completedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Torrent &&
          other.id == this.id &&
          other.infoHash == this.infoHash &&
          other.name == this.name &&
          other.magnetLink == this.magnetLink &&
          other.torrentFilePath == this.torrentFilePath &&
          other.downloadPath == this.downloadPath &&
          other.totalSize == this.totalSize &&
          other.progress == this.progress &&
          other.downloadRate == this.downloadRate &&
          other.uploadRate == this.uploadRate &&
          other.status == this.status &&
          other.isPublished == this.isPublished &&
          other.publishedPath == this.publishedPath &&
          other.addedAt == this.addedAt &&
          other.completedAt == this.completedAt);
}

class TorrentsCompanion extends UpdateCompanion<Torrent> {
  final Value<int> id;
  final Value<String> infoHash;
  final Value<String> name;
  final Value<String?> magnetLink;
  final Value<String?> torrentFilePath;
  final Value<String> downloadPath;
  final Value<int> totalSize;
  final Value<double> progress;
  final Value<int> downloadRate;
  final Value<int> uploadRate;
  final Value<String> status;
  final Value<bool> isPublished;
  final Value<String?> publishedPath;
  final Value<DateTime> addedAt;
  final Value<DateTime?> completedAt;
  const TorrentsCompanion({
    this.id = const Value.absent(),
    this.infoHash = const Value.absent(),
    this.name = const Value.absent(),
    this.magnetLink = const Value.absent(),
    this.torrentFilePath = const Value.absent(),
    this.downloadPath = const Value.absent(),
    this.totalSize = const Value.absent(),
    this.progress = const Value.absent(),
    this.downloadRate = const Value.absent(),
    this.uploadRate = const Value.absent(),
    this.status = const Value.absent(),
    this.isPublished = const Value.absent(),
    this.publishedPath = const Value.absent(),
    this.addedAt = const Value.absent(),
    this.completedAt = const Value.absent(),
  });
  TorrentsCompanion.insert({
    this.id = const Value.absent(),
    required String infoHash,
    required String name,
    this.magnetLink = const Value.absent(),
    this.torrentFilePath = const Value.absent(),
    required String downloadPath,
    this.totalSize = const Value.absent(),
    this.progress = const Value.absent(),
    this.downloadRate = const Value.absent(),
    this.uploadRate = const Value.absent(),
    this.status = const Value.absent(),
    this.isPublished = const Value.absent(),
    this.publishedPath = const Value.absent(),
    this.addedAt = const Value.absent(),
    this.completedAt = const Value.absent(),
  }) : infoHash = Value(infoHash),
       name = Value(name),
       downloadPath = Value(downloadPath);
  static Insertable<Torrent> custom({
    Expression<int>? id,
    Expression<String>? infoHash,
    Expression<String>? name,
    Expression<String>? magnetLink,
    Expression<String>? torrentFilePath,
    Expression<String>? downloadPath,
    Expression<int>? totalSize,
    Expression<double>? progress,
    Expression<int>? downloadRate,
    Expression<int>? uploadRate,
    Expression<String>? status,
    Expression<bool>? isPublished,
    Expression<String>? publishedPath,
    Expression<DateTime>? addedAt,
    Expression<DateTime>? completedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (infoHash != null) 'info_hash': infoHash,
      if (name != null) 'name': name,
      if (magnetLink != null) 'magnet_link': magnetLink,
      if (torrentFilePath != null) 'torrent_file_path': torrentFilePath,
      if (downloadPath != null) 'download_path': downloadPath,
      if (totalSize != null) 'total_size': totalSize,
      if (progress != null) 'progress': progress,
      if (downloadRate != null) 'download_rate': downloadRate,
      if (uploadRate != null) 'upload_rate': uploadRate,
      if (status != null) 'status': status,
      if (isPublished != null) 'is_published': isPublished,
      if (publishedPath != null) 'published_path': publishedPath,
      if (addedAt != null) 'added_at': addedAt,
      if (completedAt != null) 'completed_at': completedAt,
    });
  }

  TorrentsCompanion copyWith({
    Value<int>? id,
    Value<String>? infoHash,
    Value<String>? name,
    Value<String?>? magnetLink,
    Value<String?>? torrentFilePath,
    Value<String>? downloadPath,
    Value<int>? totalSize,
    Value<double>? progress,
    Value<int>? downloadRate,
    Value<int>? uploadRate,
    Value<String>? status,
    Value<bool>? isPublished,
    Value<String?>? publishedPath,
    Value<DateTime>? addedAt,
    Value<DateTime?>? completedAt,
  }) {
    return TorrentsCompanion(
      id: id ?? this.id,
      infoHash: infoHash ?? this.infoHash,
      name: name ?? this.name,
      magnetLink: magnetLink ?? this.magnetLink,
      torrentFilePath: torrentFilePath ?? this.torrentFilePath,
      downloadPath: downloadPath ?? this.downloadPath,
      totalSize: totalSize ?? this.totalSize,
      progress: progress ?? this.progress,
      downloadRate: downloadRate ?? this.downloadRate,
      uploadRate: uploadRate ?? this.uploadRate,
      status: status ?? this.status,
      isPublished: isPublished ?? this.isPublished,
      publishedPath: publishedPath ?? this.publishedPath,
      addedAt: addedAt ?? this.addedAt,
      completedAt: completedAt ?? this.completedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (infoHash.present) {
      map['info_hash'] = Variable<String>(infoHash.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (magnetLink.present) {
      map['magnet_link'] = Variable<String>(magnetLink.value);
    }
    if (torrentFilePath.present) {
      map['torrent_file_path'] = Variable<String>(torrentFilePath.value);
    }
    if (downloadPath.present) {
      map['download_path'] = Variable<String>(downloadPath.value);
    }
    if (totalSize.present) {
      map['total_size'] = Variable<int>(totalSize.value);
    }
    if (progress.present) {
      map['progress'] = Variable<double>(progress.value);
    }
    if (downloadRate.present) {
      map['download_rate'] = Variable<int>(downloadRate.value);
    }
    if (uploadRate.present) {
      map['upload_rate'] = Variable<int>(uploadRate.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (isPublished.present) {
      map['is_published'] = Variable<bool>(isPublished.value);
    }
    if (publishedPath.present) {
      map['published_path'] = Variable<String>(publishedPath.value);
    }
    if (addedAt.present) {
      map['added_at'] = Variable<DateTime>(addedAt.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<DateTime>(completedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TorrentsCompanion(')
          ..write('id: $id, ')
          ..write('infoHash: $infoHash, ')
          ..write('name: $name, ')
          ..write('magnetLink: $magnetLink, ')
          ..write('torrentFilePath: $torrentFilePath, ')
          ..write('downloadPath: $downloadPath, ')
          ..write('totalSize: $totalSize, ')
          ..write('progress: $progress, ')
          ..write('downloadRate: $downloadRate, ')
          ..write('uploadRate: $uploadRate, ')
          ..write('status: $status, ')
          ..write('isPublished: $isPublished, ')
          ..write('publishedPath: $publishedPath, ')
          ..write('addedAt: $addedAt, ')
          ..write('completedAt: $completedAt')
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
  late final $TorrentsTable torrents = $TorrentsTable(this);
  late final $AppSettingsTable appSettings = $AppSettingsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [torrents, appSettings];
}

typedef $$TorrentsTableCreateCompanionBuilder =
    TorrentsCompanion Function({
      Value<int> id,
      required String infoHash,
      required String name,
      Value<String?> magnetLink,
      Value<String?> torrentFilePath,
      required String downloadPath,
      Value<int> totalSize,
      Value<double> progress,
      Value<int> downloadRate,
      Value<int> uploadRate,
      Value<String> status,
      Value<bool> isPublished,
      Value<String?> publishedPath,
      Value<DateTime> addedAt,
      Value<DateTime?> completedAt,
    });
typedef $$TorrentsTableUpdateCompanionBuilder =
    TorrentsCompanion Function({
      Value<int> id,
      Value<String> infoHash,
      Value<String> name,
      Value<String?> magnetLink,
      Value<String?> torrentFilePath,
      Value<String> downloadPath,
      Value<int> totalSize,
      Value<double> progress,
      Value<int> downloadRate,
      Value<int> uploadRate,
      Value<String> status,
      Value<bool> isPublished,
      Value<String?> publishedPath,
      Value<DateTime> addedAt,
      Value<DateTime?> completedAt,
    });

class $$TorrentsTableFilterComposer
    extends Composer<_$AppDatabase, $TorrentsTable> {
  $$TorrentsTableFilterComposer({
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

  ColumnFilters<String> get infoHash => $composableBuilder(
    column: $table.infoHash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get magnetLink => $composableBuilder(
    column: $table.magnetLink,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get torrentFilePath => $composableBuilder(
    column: $table.torrentFilePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get downloadPath => $composableBuilder(
    column: $table.downloadPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalSize => $composableBuilder(
    column: $table.totalSize,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get progress => $composableBuilder(
    column: $table.progress,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get downloadRate => $composableBuilder(
    column: $table.downloadRate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get uploadRate => $composableBuilder(
    column: $table.uploadRate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isPublished => $composableBuilder(
    column: $table.isPublished,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get publishedPath => $composableBuilder(
    column: $table.publishedPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TorrentsTableOrderingComposer
    extends Composer<_$AppDatabase, $TorrentsTable> {
  $$TorrentsTableOrderingComposer({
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

  ColumnOrderings<String> get infoHash => $composableBuilder(
    column: $table.infoHash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get magnetLink => $composableBuilder(
    column: $table.magnetLink,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get torrentFilePath => $composableBuilder(
    column: $table.torrentFilePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get downloadPath => $composableBuilder(
    column: $table.downloadPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalSize => $composableBuilder(
    column: $table.totalSize,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get progress => $composableBuilder(
    column: $table.progress,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get downloadRate => $composableBuilder(
    column: $table.downloadRate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get uploadRate => $composableBuilder(
    column: $table.uploadRate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isPublished => $composableBuilder(
    column: $table.isPublished,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get publishedPath => $composableBuilder(
    column: $table.publishedPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TorrentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TorrentsTable> {
  $$TorrentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get infoHash =>
      $composableBuilder(column: $table.infoHash, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get magnetLink => $composableBuilder(
    column: $table.magnetLink,
    builder: (column) => column,
  );

  GeneratedColumn<String> get torrentFilePath => $composableBuilder(
    column: $table.torrentFilePath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get downloadPath => $composableBuilder(
    column: $table.downloadPath,
    builder: (column) => column,
  );

  GeneratedColumn<int> get totalSize =>
      $composableBuilder(column: $table.totalSize, builder: (column) => column);

  GeneratedColumn<double> get progress =>
      $composableBuilder(column: $table.progress, builder: (column) => column);

  GeneratedColumn<int> get downloadRate => $composableBuilder(
    column: $table.downloadRate,
    builder: (column) => column,
  );

  GeneratedColumn<int> get uploadRate => $composableBuilder(
    column: $table.uploadRate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<bool> get isPublished => $composableBuilder(
    column: $table.isPublished,
    builder: (column) => column,
  );

  GeneratedColumn<String> get publishedPath => $composableBuilder(
    column: $table.publishedPath,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get addedAt =>
      $composableBuilder(column: $table.addedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => column,
  );
}

class $$TorrentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TorrentsTable,
          Torrent,
          $$TorrentsTableFilterComposer,
          $$TorrentsTableOrderingComposer,
          $$TorrentsTableAnnotationComposer,
          $$TorrentsTableCreateCompanionBuilder,
          $$TorrentsTableUpdateCompanionBuilder,
          (Torrent, BaseReferences<_$AppDatabase, $TorrentsTable, Torrent>),
          Torrent,
          PrefetchHooks Function()
        > {
  $$TorrentsTableTableManager(_$AppDatabase db, $TorrentsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TorrentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TorrentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TorrentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> infoHash = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> magnetLink = const Value.absent(),
                Value<String?> torrentFilePath = const Value.absent(),
                Value<String> downloadPath = const Value.absent(),
                Value<int> totalSize = const Value.absent(),
                Value<double> progress = const Value.absent(),
                Value<int> downloadRate = const Value.absent(),
                Value<int> uploadRate = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<bool> isPublished = const Value.absent(),
                Value<String?> publishedPath = const Value.absent(),
                Value<DateTime> addedAt = const Value.absent(),
                Value<DateTime?> completedAt = const Value.absent(),
              }) => TorrentsCompanion(
                id: id,
                infoHash: infoHash,
                name: name,
                magnetLink: magnetLink,
                torrentFilePath: torrentFilePath,
                downloadPath: downloadPath,
                totalSize: totalSize,
                progress: progress,
                downloadRate: downloadRate,
                uploadRate: uploadRate,
                status: status,
                isPublished: isPublished,
                publishedPath: publishedPath,
                addedAt: addedAt,
                completedAt: completedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String infoHash,
                required String name,
                Value<String?> magnetLink = const Value.absent(),
                Value<String?> torrentFilePath = const Value.absent(),
                required String downloadPath,
                Value<int> totalSize = const Value.absent(),
                Value<double> progress = const Value.absent(),
                Value<int> downloadRate = const Value.absent(),
                Value<int> uploadRate = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<bool> isPublished = const Value.absent(),
                Value<String?> publishedPath = const Value.absent(),
                Value<DateTime> addedAt = const Value.absent(),
                Value<DateTime?> completedAt = const Value.absent(),
              }) => TorrentsCompanion.insert(
                id: id,
                infoHash: infoHash,
                name: name,
                magnetLink: magnetLink,
                torrentFilePath: torrentFilePath,
                downloadPath: downloadPath,
                totalSize: totalSize,
                progress: progress,
                downloadRate: downloadRate,
                uploadRate: uploadRate,
                status: status,
                isPublished: isPublished,
                publishedPath: publishedPath,
                addedAt: addedAt,
                completedAt: completedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TorrentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TorrentsTable,
      Torrent,
      $$TorrentsTableFilterComposer,
      $$TorrentsTableOrderingComposer,
      $$TorrentsTableAnnotationComposer,
      $$TorrentsTableCreateCompanionBuilder,
      $$TorrentsTableUpdateCompanionBuilder,
      (Torrent, BaseReferences<_$AppDatabase, $TorrentsTable, Torrent>),
      Torrent,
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
          updateCompanionCallback:
              ({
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
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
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
  $$TorrentsTableTableManager get torrents =>
      $$TorrentsTableTableManager(_db, _db.torrents);
  $$AppSettingsTableTableManager get appSettings =>
      $$AppSettingsTableTableManager(_db, _db.appSettings);
}
