// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'login_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const LoginResponseMfaRequiredEnum _$loginResponseMfaRequiredEnum_false_ =
    const LoginResponseMfaRequiredEnum._('false_');

LoginResponseMfaRequiredEnum _$loginResponseMfaRequiredEnumValueOf(
  String name,
) {
  switch (name) {
    case 'false_':
      return _$loginResponseMfaRequiredEnum_false_;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<LoginResponseMfaRequiredEnum>
_$loginResponseMfaRequiredEnumValues = BuiltSet<LoginResponseMfaRequiredEnum>(
  const <LoginResponseMfaRequiredEnum>[_$loginResponseMfaRequiredEnum_false_],
);

const LoginResponseTokenTypeEnum _$loginResponseTokenTypeEnum_bearer =
    const LoginResponseTokenTypeEnum._('bearer');

LoginResponseTokenTypeEnum _$loginResponseTokenTypeEnumValueOf(String name) {
  switch (name) {
    case 'bearer':
      return _$loginResponseTokenTypeEnum_bearer;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<LoginResponseTokenTypeEnum> _$loginResponseTokenTypeEnumValues =
    BuiltSet<LoginResponseTokenTypeEnum>(const <LoginResponseTokenTypeEnum>[
      _$loginResponseTokenTypeEnum_bearer,
    ]);

Serializer<LoginResponseMfaRequiredEnum>
_$loginResponseMfaRequiredEnumSerializer =
    _$LoginResponseMfaRequiredEnumSerializer();
Serializer<LoginResponseTokenTypeEnum> _$loginResponseTokenTypeEnumSerializer =
    _$LoginResponseTokenTypeEnumSerializer();

class _$LoginResponseMfaRequiredEnumSerializer
    implements PrimitiveSerializer<LoginResponseMfaRequiredEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'false_': 'false',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'false': 'false_',
  };

  @override
  final Iterable<Type> types = const <Type>[LoginResponseMfaRequiredEnum];
  @override
  final String wireName = 'LoginResponseMfaRequiredEnum';

  @override
  Object serialize(
    Serializers serializers,
    LoginResponseMfaRequiredEnum object, {
    FullType specifiedType = FullType.unspecified,
  }) => _toWire[object.name] ?? object.name;

  @override
  LoginResponseMfaRequiredEnum deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) => LoginResponseMfaRequiredEnum.valueOf(
    _fromWire[serialized] ?? (serialized is String ? serialized : ''),
  );
}

class _$LoginResponseTokenTypeEnumSerializer
    implements PrimitiveSerializer<LoginResponseTokenTypeEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'bearer': 'Bearer',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'Bearer': 'bearer',
  };

  @override
  final Iterable<Type> types = const <Type>[LoginResponseTokenTypeEnum];
  @override
  final String wireName = 'LoginResponseTokenTypeEnum';

  @override
  Object serialize(
    Serializers serializers,
    LoginResponseTokenTypeEnum object, {
    FullType specifiedType = FullType.unspecified,
  }) => _toWire[object.name] ?? object.name;

  @override
  LoginResponseTokenTypeEnum deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) => LoginResponseTokenTypeEnum.valueOf(
    _fromWire[serialized] ?? (serialized is String ? serialized : ''),
  );
}

class _$LoginResponse extends LoginResponse {
  @override
  final OneOf oneOf;

  factory _$LoginResponse([void Function(LoginResponseBuilder)? updates]) =>
      (LoginResponseBuilder()..update(updates))._build();

  _$LoginResponse._({required this.oneOf}) : super._();
  @override
  LoginResponse rebuild(void Function(LoginResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  LoginResponseBuilder toBuilder() => LoginResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is LoginResponse && oneOf == other.oneOf;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, oneOf.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(
      r'LoginResponse',
    )..add('oneOf', oneOf)).toString();
  }
}

class LoginResponseBuilder
    implements Builder<LoginResponse, LoginResponseBuilder> {
  _$LoginResponse? _$v;

  OneOf? _oneOf;
  OneOf? get oneOf => _$this._oneOf;
  set oneOf(OneOf? oneOf) => _$this._oneOf = oneOf;

  LoginResponseBuilder() {
    LoginResponse._defaults(this);
  }

  LoginResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _oneOf = $v.oneOf;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(LoginResponse other) {
    _$v = other as _$LoginResponse;
  }

  @override
  void update(void Function(LoginResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  LoginResponse build() => _build();

  _$LoginResponse _build() {
    final _$result =
        _$v ??
        _$LoginResponse._(
          oneOf: BuiltValueNullFieldError.checkNotNull(
            oneOf,
            r'LoginResponse',
            'oneOf',
          ),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
