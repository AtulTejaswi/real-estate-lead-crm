// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bulk_item_result.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const BulkItemResultStatusEnum _$bulkItemResultStatusEnum_OK =
    const BulkItemResultStatusEnum._('OK');
const BulkItemResultStatusEnum _$bulkItemResultStatusEnum_DENIED =
    const BulkItemResultStatusEnum._('DENIED');
const BulkItemResultStatusEnum _$bulkItemResultStatusEnum_NOT_FOUND =
    const BulkItemResultStatusEnum._('NOT_FOUND');
const BulkItemResultStatusEnum _$bulkItemResultStatusEnum_INVALID =
    const BulkItemResultStatusEnum._('INVALID');

BulkItemResultStatusEnum _$bulkItemResultStatusEnumValueOf(String name) {
  switch (name) {
    case 'OK':
      return _$bulkItemResultStatusEnum_OK;
    case 'DENIED':
      return _$bulkItemResultStatusEnum_DENIED;
    case 'NOT_FOUND':
      return _$bulkItemResultStatusEnum_NOT_FOUND;
    case 'INVALID':
      return _$bulkItemResultStatusEnum_INVALID;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<BulkItemResultStatusEnum> _$bulkItemResultStatusEnumValues =
    BuiltSet<BulkItemResultStatusEnum>(const <BulkItemResultStatusEnum>[
      _$bulkItemResultStatusEnum_OK,
      _$bulkItemResultStatusEnum_DENIED,
      _$bulkItemResultStatusEnum_NOT_FOUND,
      _$bulkItemResultStatusEnum_INVALID,
    ]);

Serializer<BulkItemResultStatusEnum> _$bulkItemResultStatusEnumSerializer =
    _$BulkItemResultStatusEnumSerializer();

class _$BulkItemResultStatusEnumSerializer
    implements PrimitiveSerializer<BulkItemResultStatusEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'OK': 'OK',
    'DENIED': 'DENIED',
    'NOT_FOUND': 'NOT_FOUND',
    'INVALID': 'INVALID',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'OK': 'OK',
    'DENIED': 'DENIED',
    'NOT_FOUND': 'NOT_FOUND',
    'INVALID': 'INVALID',
  };

  @override
  final Iterable<Type> types = const <Type>[BulkItemResultStatusEnum];
  @override
  final String wireName = 'BulkItemResultStatusEnum';

  @override
  Object serialize(
    Serializers serializers,
    BulkItemResultStatusEnum object, {
    FullType specifiedType = FullType.unspecified,
  }) => _toWire[object.name] ?? object.name;

  @override
  BulkItemResultStatusEnum deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) => BulkItemResultStatusEnum.valueOf(
    _fromWire[serialized] ?? (serialized is String ? serialized : ''),
  );
}

class _$BulkItemResult extends BulkItemResult {
  @override
  final String leadId;
  @override
  final BulkItemResultStatusEnum status;
  @override
  final String? code;
  @override
  final String? message;

  factory _$BulkItemResult([void Function(BulkItemResultBuilder)? updates]) =>
      (BulkItemResultBuilder()..update(updates))._build();

  _$BulkItemResult._({
    required this.leadId,
    required this.status,
    this.code,
    this.message,
  }) : super._();
  @override
  BulkItemResult rebuild(void Function(BulkItemResultBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  BulkItemResultBuilder toBuilder() => BulkItemResultBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is BulkItemResult &&
        leadId == other.leadId &&
        status == other.status &&
        code == other.code &&
        message == other.message;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, leadId.hashCode);
    _$hash = $jc(_$hash, status.hashCode);
    _$hash = $jc(_$hash, code.hashCode);
    _$hash = $jc(_$hash, message.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'BulkItemResult')
          ..add('leadId', leadId)
          ..add('status', status)
          ..add('code', code)
          ..add('message', message))
        .toString();
  }
}

class BulkItemResultBuilder
    implements Builder<BulkItemResult, BulkItemResultBuilder> {
  _$BulkItemResult? _$v;

  String? _leadId;
  String? get leadId => _$this._leadId;
  set leadId(String? leadId) => _$this._leadId = leadId;

  BulkItemResultStatusEnum? _status;
  BulkItemResultStatusEnum? get status => _$this._status;
  set status(BulkItemResultStatusEnum? status) => _$this._status = status;

  String? _code;
  String? get code => _$this._code;
  set code(String? code) => _$this._code = code;

  String? _message;
  String? get message => _$this._message;
  set message(String? message) => _$this._message = message;

  BulkItemResultBuilder() {
    BulkItemResult._defaults(this);
  }

  BulkItemResultBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _leadId = $v.leadId;
      _status = $v.status;
      _code = $v.code;
      _message = $v.message;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(BulkItemResult other) {
    _$v = other as _$BulkItemResult;
  }

  @override
  void update(void Function(BulkItemResultBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  BulkItemResult build() => _build();

  _$BulkItemResult _build() {
    final _$result =
        _$v ??
        _$BulkItemResult._(
          leadId: BuiltValueNullFieldError.checkNotNull(
            leadId,
            r'BulkItemResult',
            'leadId',
          ),
          status: BuiltValueNullFieldError.checkNotNull(
            status,
            r'BulkItemResult',
            'status',
          ),
          code: code,
          message: message,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
