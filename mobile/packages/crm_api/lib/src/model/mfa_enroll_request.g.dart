// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'mfa_enroll_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const MfaEnrollRequestActionEnum _$mfaEnrollRequestActionEnum_begin =
    const MfaEnrollRequestActionEnum._('begin');
const MfaEnrollRequestActionEnum _$mfaEnrollRequestActionEnum_confirm =
    const MfaEnrollRequestActionEnum._('confirm');

MfaEnrollRequestActionEnum _$mfaEnrollRequestActionEnumValueOf(String name) {
  switch (name) {
    case 'begin':
      return _$mfaEnrollRequestActionEnum_begin;
    case 'confirm':
      return _$mfaEnrollRequestActionEnum_confirm;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<MfaEnrollRequestActionEnum> _$mfaEnrollRequestActionEnumValues =
    BuiltSet<MfaEnrollRequestActionEnum>(const <MfaEnrollRequestActionEnum>[
      _$mfaEnrollRequestActionEnum_begin,
      _$mfaEnrollRequestActionEnum_confirm,
    ]);

Serializer<MfaEnrollRequestActionEnum> _$mfaEnrollRequestActionEnumSerializer =
    _$MfaEnrollRequestActionEnumSerializer();

class _$MfaEnrollRequestActionEnumSerializer
    implements PrimitiveSerializer<MfaEnrollRequestActionEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'begin': 'begin',
    'confirm': 'confirm',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'begin': 'begin',
    'confirm': 'confirm',
  };

  @override
  final Iterable<Type> types = const <Type>[MfaEnrollRequestActionEnum];
  @override
  final String wireName = 'MfaEnrollRequestActionEnum';

  @override
  Object serialize(
    Serializers serializers,
    MfaEnrollRequestActionEnum object, {
    FullType specifiedType = FullType.unspecified,
  }) => _toWire[object.name] ?? object.name;

  @override
  MfaEnrollRequestActionEnum deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) => MfaEnrollRequestActionEnum.valueOf(
    _fromWire[serialized] ?? (serialized is String ? serialized : ''),
  );
}

class _$MfaEnrollRequest extends MfaEnrollRequest {
  @override
  final MfaEnrollRequestActionEnum action;
  @override
  final String currentPassword;
  @override
  final String? code;

  factory _$MfaEnrollRequest([
    void Function(MfaEnrollRequestBuilder)? updates,
  ]) => (MfaEnrollRequestBuilder()..update(updates))._build();

  _$MfaEnrollRequest._({
    required this.action,
    required this.currentPassword,
    this.code,
  }) : super._();
  @override
  MfaEnrollRequest rebuild(void Function(MfaEnrollRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  MfaEnrollRequestBuilder toBuilder() =>
      MfaEnrollRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is MfaEnrollRequest &&
        action == other.action &&
        currentPassword == other.currentPassword &&
        code == other.code;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, action.hashCode);
    _$hash = $jc(_$hash, currentPassword.hashCode);
    _$hash = $jc(_$hash, code.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'MfaEnrollRequest')
          ..add('action', action)
          ..add('currentPassword', currentPassword)
          ..add('code', code))
        .toString();
  }
}

class MfaEnrollRequestBuilder
    implements Builder<MfaEnrollRequest, MfaEnrollRequestBuilder> {
  _$MfaEnrollRequest? _$v;

  MfaEnrollRequestActionEnum? _action;
  MfaEnrollRequestActionEnum? get action => _$this._action;
  set action(MfaEnrollRequestActionEnum? action) => _$this._action = action;

  String? _currentPassword;
  String? get currentPassword => _$this._currentPassword;
  set currentPassword(String? currentPassword) =>
      _$this._currentPassword = currentPassword;

  String? _code;
  String? get code => _$this._code;
  set code(String? code) => _$this._code = code;

  MfaEnrollRequestBuilder() {
    MfaEnrollRequest._defaults(this);
  }

  MfaEnrollRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _action = $v.action;
      _currentPassword = $v.currentPassword;
      _code = $v.code;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(MfaEnrollRequest other) {
    _$v = other as _$MfaEnrollRequest;
  }

  @override
  void update(void Function(MfaEnrollRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  MfaEnrollRequest build() => _build();

  _$MfaEnrollRequest _build() {
    final _$result =
        _$v ??
        _$MfaEnrollRequest._(
          action: BuiltValueNullFieldError.checkNotNull(
            action,
            r'MfaEnrollRequest',
            'action',
          ),
          currentPassword: BuiltValueNullFieldError.checkNotNull(
            currentPassword,
            r'MfaEnrollRequest',
            'currentPassword',
          ),
          code: code,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
