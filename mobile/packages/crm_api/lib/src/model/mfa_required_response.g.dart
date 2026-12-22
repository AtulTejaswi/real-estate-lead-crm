// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'mfa_required_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const MfaRequiredResponseMfaRequiredEnum
_$mfaRequiredResponseMfaRequiredEnum_true_ =
    const MfaRequiredResponseMfaRequiredEnum._('true_');

MfaRequiredResponseMfaRequiredEnum _$mfaRequiredResponseMfaRequiredEnumValueOf(
  String name,
) {
  switch (name) {
    case 'true_':
      return _$mfaRequiredResponseMfaRequiredEnum_true_;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<MfaRequiredResponseMfaRequiredEnum>
_$mfaRequiredResponseMfaRequiredEnumValues =
    BuiltSet<MfaRequiredResponseMfaRequiredEnum>(
      const <MfaRequiredResponseMfaRequiredEnum>[
        _$mfaRequiredResponseMfaRequiredEnum_true_,
      ],
    );

Serializer<MfaRequiredResponseMfaRequiredEnum>
_$mfaRequiredResponseMfaRequiredEnumSerializer =
    _$MfaRequiredResponseMfaRequiredEnumSerializer();

class _$MfaRequiredResponseMfaRequiredEnumSerializer
    implements PrimitiveSerializer<MfaRequiredResponseMfaRequiredEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'true_': 'true',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'true': 'true_',
  };

  @override
  final Iterable<Type> types = const <Type>[MfaRequiredResponseMfaRequiredEnum];
  @override
  final String wireName = 'MfaRequiredResponseMfaRequiredEnum';

  @override
  Object serialize(
    Serializers serializers,
    MfaRequiredResponseMfaRequiredEnum object, {
    FullType specifiedType = FullType.unspecified,
  }) => _toWire[object.name] ?? object.name;

  @override
  MfaRequiredResponseMfaRequiredEnum deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) => MfaRequiredResponseMfaRequiredEnum.valueOf(
    _fromWire[serialized] ?? (serialized is String ? serialized : ''),
  );
}

class _$MfaRequiredResponse extends MfaRequiredResponse {
  @override
  final MfaRequiredResponseMfaRequiredEnum mfaRequired;
  @override
  final String mfaToken;
  @override
  final DateTime expiresAt;

  factory _$MfaRequiredResponse([
    void Function(MfaRequiredResponseBuilder)? updates,
  ]) => (MfaRequiredResponseBuilder()..update(updates))._build();

  _$MfaRequiredResponse._({
    required this.mfaRequired,
    required this.mfaToken,
    required this.expiresAt,
  }) : super._();
  @override
  MfaRequiredResponse rebuild(
    void Function(MfaRequiredResponseBuilder) updates,
  ) => (toBuilder()..update(updates)).build();

  @override
  MfaRequiredResponseBuilder toBuilder() =>
      MfaRequiredResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is MfaRequiredResponse &&
        mfaRequired == other.mfaRequired &&
        mfaToken == other.mfaToken &&
        expiresAt == other.expiresAt;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, mfaRequired.hashCode);
    _$hash = $jc(_$hash, mfaToken.hashCode);
    _$hash = $jc(_$hash, expiresAt.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'MfaRequiredResponse')
          ..add('mfaRequired', mfaRequired)
          ..add('mfaToken', mfaToken)
          ..add('expiresAt', expiresAt))
        .toString();
  }
}

class MfaRequiredResponseBuilder
    implements Builder<MfaRequiredResponse, MfaRequiredResponseBuilder> {
  _$MfaRequiredResponse? _$v;

  MfaRequiredResponseMfaRequiredEnum? _mfaRequired;
  MfaRequiredResponseMfaRequiredEnum? get mfaRequired => _$this._mfaRequired;
  set mfaRequired(MfaRequiredResponseMfaRequiredEnum? mfaRequired) =>
      _$this._mfaRequired = mfaRequired;

  String? _mfaToken;
  String? get mfaToken => _$this._mfaToken;
  set mfaToken(String? mfaToken) => _$this._mfaToken = mfaToken;

  DateTime? _expiresAt;
  DateTime? get expiresAt => _$this._expiresAt;
  set expiresAt(DateTime? expiresAt) => _$this._expiresAt = expiresAt;

  MfaRequiredResponseBuilder() {
    MfaRequiredResponse._defaults(this);
  }

  MfaRequiredResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _mfaRequired = $v.mfaRequired;
      _mfaToken = $v.mfaToken;
      _expiresAt = $v.expiresAt;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(MfaRequiredResponse other) {
    _$v = other as _$MfaRequiredResponse;
  }

  @override
  void update(void Function(MfaRequiredResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  MfaRequiredResponse build() => _build();

  _$MfaRequiredResponse _build() {
    final _$result =
        _$v ??
        _$MfaRequiredResponse._(
          mfaRequired: BuiltValueNullFieldError.checkNotNull(
            mfaRequired,
            r'MfaRequiredResponse',
            'mfaRequired',
          ),
          mfaToken: BuiltValueNullFieldError.checkNotNull(
            mfaToken,
            r'MfaRequiredResponse',
            'mfaToken',
          ),
          expiresAt: BuiltValueNullFieldError.checkNotNull(
            expiresAt,
            r'MfaRequiredResponse',
            'expiresAt',
          ),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
