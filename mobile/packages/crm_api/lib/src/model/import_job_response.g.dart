// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'import_job_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ImportJobResponse extends ImportJobResponse {
  @override
  final String id;
  @override
  final ImportJobStatus status;
  @override
  final BuiltMap<String, String?>? columnMapping;
  @override
  final int? totalRows;
  @override
  final int? validRows;
  @override
  final int? errorRows;
  @override
  final int? duplicateRows;
  @override
  final int? importedRows;
  @override
  final String? failureReason;
  @override
  final String? errorFileAttachmentId;
  @override
  final DateTime createdAt;
  @override
  final DateTime? startedAt;
  @override
  final DateTime? finishedAt;
  @override
  final int version;

  factory _$ImportJobResponse([
    void Function(ImportJobResponseBuilder)? updates,
  ]) => (ImportJobResponseBuilder()..update(updates))._build();

  _$ImportJobResponse._({
    required this.id,
    required this.status,
    this.columnMapping,
    this.totalRows,
    this.validRows,
    this.errorRows,
    this.duplicateRows,
    this.importedRows,
    this.failureReason,
    this.errorFileAttachmentId,
    required this.createdAt,
    this.startedAt,
    this.finishedAt,
    required this.version,
  }) : super._();
  @override
  ImportJobResponse rebuild(void Function(ImportJobResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ImportJobResponseBuilder toBuilder() =>
      ImportJobResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ImportJobResponse &&
        id == other.id &&
        status == other.status &&
        columnMapping == other.columnMapping &&
        totalRows == other.totalRows &&
        validRows == other.validRows &&
        errorRows == other.errorRows &&
        duplicateRows == other.duplicateRows &&
        importedRows == other.importedRows &&
        failureReason == other.failureReason &&
        errorFileAttachmentId == other.errorFileAttachmentId &&
        createdAt == other.createdAt &&
        startedAt == other.startedAt &&
        finishedAt == other.finishedAt &&
        version == other.version;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, status.hashCode);
    _$hash = $jc(_$hash, columnMapping.hashCode);
    _$hash = $jc(_$hash, totalRows.hashCode);
    _$hash = $jc(_$hash, validRows.hashCode);
    _$hash = $jc(_$hash, errorRows.hashCode);
    _$hash = $jc(_$hash, duplicateRows.hashCode);
    _$hash = $jc(_$hash, importedRows.hashCode);
    _$hash = $jc(_$hash, failureReason.hashCode);
    _$hash = $jc(_$hash, errorFileAttachmentId.hashCode);
    _$hash = $jc(_$hash, createdAt.hashCode);
    _$hash = $jc(_$hash, startedAt.hashCode);
    _$hash = $jc(_$hash, finishedAt.hashCode);
    _$hash = $jc(_$hash, version.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ImportJobResponse')
          ..add('id', id)
          ..add('status', status)
          ..add('columnMapping', columnMapping)
          ..add('totalRows', totalRows)
          ..add('validRows', validRows)
          ..add('errorRows', errorRows)
          ..add('duplicateRows', duplicateRows)
          ..add('importedRows', importedRows)
          ..add('failureReason', failureReason)
          ..add('errorFileAttachmentId', errorFileAttachmentId)
          ..add('createdAt', createdAt)
          ..add('startedAt', startedAt)
          ..add('finishedAt', finishedAt)
          ..add('version', version))
        .toString();
  }
}

class ImportJobResponseBuilder
    implements Builder<ImportJobResponse, ImportJobResponseBuilder> {
  _$ImportJobResponse? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  ImportJobStatus? _status;
  ImportJobStatus? get status => _$this._status;
  set status(ImportJobStatus? status) => _$this._status = status;

  MapBuilder<String, String?>? _columnMapping;
  MapBuilder<String, String?> get columnMapping =>
      _$this._columnMapping ??= MapBuilder<String, String?>();
  set columnMapping(MapBuilder<String, String?>? columnMapping) =>
      _$this._columnMapping = columnMapping;

  int? _totalRows;
  int? get totalRows => _$this._totalRows;
  set totalRows(int? totalRows) => _$this._totalRows = totalRows;

  int? _validRows;
  int? get validRows => _$this._validRows;
  set validRows(int? validRows) => _$this._validRows = validRows;

  int? _errorRows;
  int? get errorRows => _$this._errorRows;
  set errorRows(int? errorRows) => _$this._errorRows = errorRows;

  int? _duplicateRows;
  int? get duplicateRows => _$this._duplicateRows;
  set duplicateRows(int? duplicateRows) =>
      _$this._duplicateRows = duplicateRows;

  int? _importedRows;
  int? get importedRows => _$this._importedRows;
  set importedRows(int? importedRows) => _$this._importedRows = importedRows;

  String? _failureReason;
  String? get failureReason => _$this._failureReason;
  set failureReason(String? failureReason) =>
      _$this._failureReason = failureReason;

  String? _errorFileAttachmentId;
  String? get errorFileAttachmentId => _$this._errorFileAttachmentId;
  set errorFileAttachmentId(String? errorFileAttachmentId) =>
      _$this._errorFileAttachmentId = errorFileAttachmentId;

  DateTime? _createdAt;
  DateTime? get createdAt => _$this._createdAt;
  set createdAt(DateTime? createdAt) => _$this._createdAt = createdAt;

  DateTime? _startedAt;
  DateTime? get startedAt => _$this._startedAt;
  set startedAt(DateTime? startedAt) => _$this._startedAt = startedAt;

  DateTime? _finishedAt;
  DateTime? get finishedAt => _$this._finishedAt;
  set finishedAt(DateTime? finishedAt) => _$this._finishedAt = finishedAt;

  int? _version;
  int? get version => _$this._version;
  set version(int? version) => _$this._version = version;

  ImportJobResponseBuilder() {
    ImportJobResponse._defaults(this);
  }

  ImportJobResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _status = $v.status;
      _columnMapping = $v.columnMapping?.toBuilder();
      _totalRows = $v.totalRows;
      _validRows = $v.validRows;
      _errorRows = $v.errorRows;
      _duplicateRows = $v.duplicateRows;
      _importedRows = $v.importedRows;
      _failureReason = $v.failureReason;
      _errorFileAttachmentId = $v.errorFileAttachmentId;
      _createdAt = $v.createdAt;
      _startedAt = $v.startedAt;
      _finishedAt = $v.finishedAt;
      _version = $v.version;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ImportJobResponse other) {
    _$v = other as _$ImportJobResponse;
  }

  @override
  void update(void Function(ImportJobResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ImportJobResponse build() => _build();

  _$ImportJobResponse _build() {
    _$ImportJobResponse _$result;
    try {
      _$result =
          _$v ??
          _$ImportJobResponse._(
            id: BuiltValueNullFieldError.checkNotNull(
              id,
              r'ImportJobResponse',
              'id',
            ),
            status: BuiltValueNullFieldError.checkNotNull(
              status,
              r'ImportJobResponse',
              'status',
            ),
            columnMapping: _columnMapping?.build(),
            totalRows: totalRows,
            validRows: validRows,
            errorRows: errorRows,
            duplicateRows: duplicateRows,
            importedRows: importedRows,
            failureReason: failureReason,
            errorFileAttachmentId: errorFileAttachmentId,
            createdAt: BuiltValueNullFieldError.checkNotNull(
              createdAt,
              r'ImportJobResponse',
              'createdAt',
            ),
            startedAt: startedAt,
            finishedAt: finishedAt,
            version: BuiltValueNullFieldError.checkNotNull(
              version,
              r'ImportJobResponse',
              'version',
            ),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'columnMapping';
        _columnMapping?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
          r'ImportJobResponse',
          _$failedField,
          e.toString(),
        );
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
