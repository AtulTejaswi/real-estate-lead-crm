// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'attachment_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$AttachmentResponse extends AttachmentResponse {
  @override
  final String id;
  @override
  final AttachmentParentType parentType;
  @override
  final String parentId;
  @override
  final String fileName;
  @override
  final String contentType;
  @override
  final int sizeBytes;
  @override
  final ScanStatus scanStatus;
  @override
  final DateTime createdAt;

  factory _$AttachmentResponse([
    void Function(AttachmentResponseBuilder)? updates,
  ]) => (AttachmentResponseBuilder()..update(updates))._build();

  _$AttachmentResponse._({
    required this.id,
    required this.parentType,
    required this.parentId,
    required this.fileName,
    required this.contentType,
    required this.sizeBytes,
    required this.scanStatus,
    required this.createdAt,
  }) : super._();
  @override
  AttachmentResponse rebuild(
    void Function(AttachmentResponseBuilder) updates,
  ) => (toBuilder()..update(updates)).build();

  @override
  AttachmentResponseBuilder toBuilder() =>
      AttachmentResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AttachmentResponse &&
        id == other.id &&
        parentType == other.parentType &&
        parentId == other.parentId &&
        fileName == other.fileName &&
        contentType == other.contentType &&
        sizeBytes == other.sizeBytes &&
        scanStatus == other.scanStatus &&
        createdAt == other.createdAt;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, parentType.hashCode);
    _$hash = $jc(_$hash, parentId.hashCode);
    _$hash = $jc(_$hash, fileName.hashCode);
    _$hash = $jc(_$hash, contentType.hashCode);
    _$hash = $jc(_$hash, sizeBytes.hashCode);
    _$hash = $jc(_$hash, scanStatus.hashCode);
    _$hash = $jc(_$hash, createdAt.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AttachmentResponse')
          ..add('id', id)
          ..add('parentType', parentType)
          ..add('parentId', parentId)
          ..add('fileName', fileName)
          ..add('contentType', contentType)
          ..add('sizeBytes', sizeBytes)
          ..add('scanStatus', scanStatus)
          ..add('createdAt', createdAt))
        .toString();
  }
}

class AttachmentResponseBuilder
    implements Builder<AttachmentResponse, AttachmentResponseBuilder> {
  _$AttachmentResponse? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  AttachmentParentType? _parentType;
  AttachmentParentType? get parentType => _$this._parentType;
  set parentType(AttachmentParentType? parentType) =>
      _$this._parentType = parentType;

  String? _parentId;
  String? get parentId => _$this._parentId;
  set parentId(String? parentId) => _$this._parentId = parentId;

  String? _fileName;
  String? get fileName => _$this._fileName;
  set fileName(String? fileName) => _$this._fileName = fileName;

  String? _contentType;
  String? get contentType => _$this._contentType;
  set contentType(String? contentType) => _$this._contentType = contentType;

  int? _sizeBytes;
  int? get sizeBytes => _$this._sizeBytes;
  set sizeBytes(int? sizeBytes) => _$this._sizeBytes = sizeBytes;

  ScanStatus? _scanStatus;
  ScanStatus? get scanStatus => _$this._scanStatus;
  set scanStatus(ScanStatus? scanStatus) => _$this._scanStatus = scanStatus;

  DateTime? _createdAt;
  DateTime? get createdAt => _$this._createdAt;
  set createdAt(DateTime? createdAt) => _$this._createdAt = createdAt;

  AttachmentResponseBuilder() {
    AttachmentResponse._defaults(this);
  }

  AttachmentResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _parentType = $v.parentType;
      _parentId = $v.parentId;
      _fileName = $v.fileName;
      _contentType = $v.contentType;
      _sizeBytes = $v.sizeBytes;
      _scanStatus = $v.scanStatus;
      _createdAt = $v.createdAt;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AttachmentResponse other) {
    _$v = other as _$AttachmentResponse;
  }

  @override
  void update(void Function(AttachmentResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AttachmentResponse build() => _build();

  _$AttachmentResponse _build() {
    final _$result =
        _$v ??
        _$AttachmentResponse._(
          id: BuiltValueNullFieldError.checkNotNull(
            id,
            r'AttachmentResponse',
            'id',
          ),
          parentType: BuiltValueNullFieldError.checkNotNull(
            parentType,
            r'AttachmentResponse',
            'parentType',
          ),
          parentId: BuiltValueNullFieldError.checkNotNull(
            parentId,
            r'AttachmentResponse',
            'parentId',
          ),
          fileName: BuiltValueNullFieldError.checkNotNull(
            fileName,
            r'AttachmentResponse',
            'fileName',
          ),
          contentType: BuiltValueNullFieldError.checkNotNull(
            contentType,
            r'AttachmentResponse',
            'contentType',
          ),
          sizeBytes: BuiltValueNullFieldError.checkNotNull(
            sizeBytes,
            r'AttachmentResponse',
            'sizeBytes',
          ),
          scanStatus: BuiltValueNullFieldError.checkNotNull(
            scanStatus,
            r'AttachmentResponse',
            'scanStatus',
          ),
          createdAt: BuiltValueNullFieldError.checkNotNull(
            createdAt,
            r'AttachmentResponse',
            'createdAt',
          ),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
