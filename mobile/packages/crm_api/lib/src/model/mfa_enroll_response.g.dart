// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'mfa_enroll_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const MfaEnrollResponseStatusEnum _$mfaEnrollResponseStatusEnum_PENDING =
    const MfaEnrollResponseStatusEnum._('PENDING');
const MfaEnrollResponseStatusEnum _$mfaEnrollResponseStatusEnum_ACTIVE =
    const MfaEnrollResponseStatusEnum._('ACTIVE');

MfaEnrollResponseStatusEnum _$mfaEnrollResponseStatusEnumValueOf(String name) {
  switch (name) {
    case 'PENDING':
      return _$mfaEnrollResponseStatusEnum_PENDING;
    case 'ACTIVE':
      return _$mfaEnrollResponseStatusEnum_ACTIVE;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<MfaEnrollResponseStatusEnum>
_$mfaEnrollResponseStatusEnumValues = BuiltSet<MfaEnrollResponseStatusEnum>(
  const <MfaEnrollResponseStatusEnum>[
    _$mfaEnrollResponseStatusEnum_PENDING,
    _$mfaEnrollResponseStatusEnum_ACTIVE,
  ],
);

Serializer<MfaEnrollResponseStatusEnum>
_$mfaEnrollResponseStatusEnumSerializer =
    _$MfaEnrollResponseStatusEnumSerializer();

class _$MfaEnrollResponseStatusEnumSerializer
    implements PrimitiveSerializer<MfaEnrollResponseStatusEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'PENDING': 'PENDING',
    'ACTIVE': 'ACTIVE',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'PENDING': 'PENDING',
    'ACTIVE': 'ACTIVE',
  };

  @override
  final Iterable<Type> types = const <Type>[MfaEnrollResponseStatusEnum];
  @override
  final String wireName = 'MfaEnrollResponseStatusEnum';

  @override
  Object serialize(
    Serializers serializers,
    MfaEnrollResponseStatusEnum object, {
    FullType specifiedType = FullType.unspecified,
  }) => _toWire[object.name] ?? object.name;

  @override
  MfaEnrollResponseStatusEnum deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) => MfaEnrollResponseStatusEnum.valueOf(
    _fromWire[serialized] ?? (serialized is String ? serialized : ''),
  );
}

class _$MfaEnrollResponse extends MfaEnrollResponse {
  @override
  final MfaEnrollResponseStatusEnum? status;
  @override
  final String? otpAuthUri;
  @override
  final String? secret;
  @override
  final BuiltList<String>? recoveryCodes;

  factory _$MfaEnrollResponse([
    void Function(MfaEnrollResponseBuilder)? updates,
  ]) => (MfaEnrollResponseBuilder()..update(updates))._build();

  _$MfaEnrollResponse._({
    this.status,
    this.otpAuthUri,
    this.secret,
    this.recoveryCodes,
  }) : super._();
  @override
  MfaEnrollResponse rebuild(void Function(MfaEnrollResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  MfaEnrollResponseBuilder toBuilder() =>
      MfaEnrollResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is MfaEnrollResponse &&
        status == other.status &&
        otpAuthUri == other.otpAuthUri &&
        secret == other.secret &&
        recoveryCodes == other.recoveryCodes;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, status.hashCode);
    _$hash = $jc(_$hash, otpAuthUri.hashCode);
    _$hash = $jc(_$hash, secret.hashCode);
    _$hash = $jc(_$hash, recoveryCodes.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'MfaEnrollResponse')
          ..add('status', status)
          ..add('otpAuthUri', otpAuthUri)
          ..add('secret', secret)
          ..add('recoveryCodes', recoveryCodes))
        .toString();
  }
}

class MfaEnrollResponseBuilder
    implements Builder<MfaEnrollResponse, MfaEnrollResponseBuilder> {
  _$MfaEnrollResponse? _$v;

  MfaEnrollResponseStatusEnum? _status;
  MfaEnrollResponseStatusEnum? get status => _$this._status;
  set status(MfaEnrollResponseStatusEnum? status) => _$this._status = status;

  String? _otpAuthUri;
  String? get otpAuthUri => _$this._otpAuthUri;
  set otpAuthUri(String? otpAuthUri) => _$this._otpAuthUri = otpAuthUri;

  String? _secret;
  String? get secret => _$this._secret;
  set secret(String? secret) => _$this._secret = secret;

  ListBuilder<String>? _recoveryCodes;
  ListBuilder<String> get recoveryCodes =>
      _$this._recoveryCodes ??= ListBuilder<String>();
  set recoveryCodes(ListBuilder<String>? recoveryCodes) =>
      _$this._recoveryCodes = recoveryCodes;

  MfaEnrollResponseBuilder() {
    MfaEnrollResponse._defaults(this);
  }

  MfaEnrollResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _status = $v.status;
      _otpAuthUri = $v.otpAuthUri;
      _secret = $v.secret;
      _recoveryCodes = $v.recoveryCodes?.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(MfaEnrollResponse other) {
    _$v = other as _$MfaEnrollResponse;
  }

  @override
  void update(void Function(MfaEnrollResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  MfaEnrollResponse build() => _build();

  _$MfaEnrollResponse _build() {
    _$MfaEnrollResponse _$result;
    try {
      _$result =
          _$v ??
          _$MfaEnrollResponse._(
            status: status,
            otpAuthUri: otpAuthUri,
            secret: secret,
            recoveryCodes: _recoveryCodes?.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'recoveryCodes';
        _recoveryCodes?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
          r'MfaEnrollResponse',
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
