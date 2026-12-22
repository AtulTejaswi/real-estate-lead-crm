// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'export_job_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ExportJobResponse extends ExportJobResponse {
  @override
  final String id;
  @override
  final ExportResource resource;
  @override
  final ExportJobStatus status;
  @override
  final int? rowCount;
  @override
  final String? downloadUrl;
  @override
  final DateTime? downloadExpiresAt;
  @override
  final String? failureReason;
  @override
  final DateTime createdAt;
  @override
  final DateTime? startedAt;
  @override
  final DateTime? finishedAt;

  factory _$ExportJobResponse([
    void Function(ExportJobResponseBuilder)? updates,
  ]) => (ExportJobResponseBuilder()..update(updates))._build();

  _$ExportJobResponse._({
    required this.id,
    required this.resource,
    required this.status,
    this.rowCount,
    this.downloadUrl,
    this.downloadExpiresAt,
    this.failureReason,
    required this.createdAt,
    this.startedAt,
    this.finishedAt,
  }) : super._();
  @override
  ExportJobResponse rebuild(void Function(ExportJobResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ExportJobResponseBuilder toBuilder() =>
      ExportJobResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ExportJobResponse &&
        id == other.id &&
        resource == other.resource &&
        status == other.status &&
        rowCount == other.rowCount &&
        downloadUrl == other.downloadUrl &&
        downloadExpiresAt == other.downloadExpiresAt &&
        failureReason == other.failureReason &&
        createdAt == other.createdAt &&
        startedAt == other.startedAt &&
        finishedAt == other.finishedAt;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, resource.hashCode);
    _$hash = $jc(_$hash, status.hashCode);
    _$hash = $jc(_$hash, rowCount.hashCode);
    _$hash = $jc(_$hash, downloadUrl.hashCode);
    _$hash = $jc(_$hash, downloadExpiresAt.hashCode);
    _$hash = $jc(_$hash, failureReason.hashCode);
    _$hash = $jc(_$hash, createdAt.hashCode);
    _$hash = $jc(_$hash, startedAt.hashCode);
    _$hash = $jc(_$hash, finishedAt.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ExportJobResponse')
          ..add('id', id)
          ..add('resource', resource)
          ..add('status', status)
          ..add('rowCount', rowCount)
          ..add('downloadUrl', downloadUrl)
          ..add('downloadExpiresAt', downloadExpiresAt)
          ..add('failureReason', failureReason)
          ..add('createdAt', createdAt)
          ..add('startedAt', startedAt)
          ..add('finishedAt', finishedAt))
        .toString();
  }
}

class ExportJobResponseBuilder
    implements Builder<ExportJobResponse, ExportJobResponseBuilder> {
  _$ExportJobResponse? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  ExportResource? _resource;
  ExportResource? get resource => _$this._resource;
  set resource(ExportResource? resource) => _$this._resource = resource;

  ExportJobStatus? _status;
  ExportJobStatus? get status => _$this._status;
  set status(ExportJobStatus? status) => _$this._status = status;

  int? _rowCount;
  int? get rowCount => _$this._rowCount;
  set rowCount(int? rowCount) => _$this._rowCount = rowCount;

  String? _downloadUrl;
  String? get downloadUrl => _$this._downloadUrl;
  set downloadUrl(String? downloadUrl) => _$this._downloadUrl = downloadUrl;

  DateTime? _downloadExpiresAt;
  DateTime? get downloadExpiresAt => _$this._downloadExpiresAt;
  set downloadExpiresAt(DateTime? downloadExpiresAt) =>
      _$this._downloadExpiresAt = downloadExpiresAt;

  String? _failureReason;
  String? get failureReason => _$this._failureReason;
  set failureReason(String? failureReason) =>
      _$this._failureReason = failureReason;

  DateTime? _createdAt;
  DateTime? get createdAt => _$this._createdAt;
  set createdAt(DateTime? createdAt) => _$this._createdAt = createdAt;

  DateTime? _startedAt;
  DateTime? get startedAt => _$this._startedAt;
  set startedAt(DateTime? startedAt) => _$this._startedAt = startedAt;

  DateTime? _finishedAt;
  DateTime? get finishedAt => _$this._finishedAt;
  set finishedAt(DateTime? finishedAt) => _$this._finishedAt = finishedAt;

  ExportJobResponseBuilder() {
    ExportJobResponse._defaults(this);
  }

  ExportJobResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _resource = $v.resource;
      _status = $v.status;
      _rowCount = $v.rowCount;
      _downloadUrl = $v.downloadUrl;
      _downloadExpiresAt = $v.downloadExpiresAt;
      _failureReason = $v.failureReason;
      _createdAt = $v.createdAt;
      _startedAt = $v.startedAt;
      _finishedAt = $v.finishedAt;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ExportJobResponse other) {
    _$v = other as _$ExportJobResponse;
  }

  @override
  void update(void Function(ExportJobResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ExportJobResponse build() => _build();

  _$ExportJobResponse _build() {
    final _$result =
        _$v ??
        _$ExportJobResponse._(
          id: BuiltValueNullFieldError.checkNotNull(
            id,
            r'ExportJobResponse',
            'id',
          ),
          resource: BuiltValueNullFieldError.checkNotNull(
            resource,
            r'ExportJobResponse',
            'resource',
          ),
          status: BuiltValueNullFieldError.checkNotNull(
            status,
            r'ExportJobResponse',
            'status',
          ),
          rowCount: rowCount,
          downloadUrl: downloadUrl,
          downloadExpiresAt: downloadExpiresAt,
          failureReason: failureReason,
          createdAt: BuiltValueNullFieldError.checkNotNull(
            createdAt,
            r'ExportJobResponse',
            'createdAt',
          ),
          startedAt: startedAt,
          finishedAt: finishedAt,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
