// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'token_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const TokenResponseMfaRequiredEnum _$tokenResponseMfaRequiredEnum_false_ =
    const TokenResponseMfaRequiredEnum._('false_');

TokenResponseMfaRequiredEnum _$tokenResponseMfaRequiredEnumValueOf(
  String name,
) {
  switch (name) {
    case 'false_':
      return _$tokenResponseMfaRequiredEnum_false_;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<TokenResponseMfaRequiredEnum>
_$tokenResponseMfaRequiredEnumValues = BuiltSet<TokenResponseMfaRequiredEnum>(
  const <TokenResponseMfaRequiredEnum>[_$tokenResponseMfaRequiredEnum_false_],
);

const TokenResponseTokenTypeEnum _$tokenResponseTokenTypeEnum_bearer =
    const TokenResponseTokenTypeEnum._('bearer');

TokenResponseTokenTypeEnum _$tokenResponseTokenTypeEnumValueOf(String name) {
  switch (name) {
    case 'bearer':
      return _$tokenResponseTokenTypeEnum_bearer;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<TokenResponseTokenTypeEnum> _$tokenResponseTokenTypeEnumValues =
    BuiltSet<TokenResponseTokenTypeEnum>(const <TokenResponseTokenTypeEnum>[
      _$tokenResponseTokenTypeEnum_bearer,
    ]);

Serializer<TokenResponseMfaRequiredEnum>
_$tokenResponseMfaRequiredEnumSerializer =
    _$TokenResponseMfaRequiredEnumSerializer();
Serializer<TokenResponseTokenTypeEnum> _$tokenResponseTokenTypeEnumSerializer =
    _$TokenResponseTokenTypeEnumSerializer();

class _$TokenResponseMfaRequiredEnumSerializer
    implements PrimitiveSerializer<TokenResponseMfaRequiredEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'false_': 'false',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'false': 'false_',
  };

  @override
  final Iterable<Type> types = const <Type>[TokenResponseMfaRequiredEnum];
  @override
  final String wireName = 'TokenResponseMfaRequiredEnum';

  @override
  Object serialize(
    Serializers serializers,
    TokenResponseMfaRequiredEnum object, {
    FullType specifiedType = FullType.unspecified,
  }) => _toWire[object.name] ?? object.name;

  @override
  TokenResponseMfaRequiredEnum deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) => TokenResponseMfaRequiredEnum.valueOf(
    _fromWire[serialized] ?? (serialized is String ? serialized : ''),
  );
}

class _$TokenResponseTokenTypeEnumSerializer
    implements PrimitiveSerializer<TokenResponseTokenTypeEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'bearer': 'Bearer',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'Bearer': 'bearer',
  };

  @override
  final Iterable<Type> types = const <Type>[TokenResponseTokenTypeEnum];
  @override
  final String wireName = 'TokenResponseTokenTypeEnum';

  @override
  Object serialize(
    Serializers serializers,
    TokenResponseTokenTypeEnum object, {
    FullType specifiedType = FullType.unspecified,
  }) => _toWire[object.name] ?? object.name;

  @override
  TokenResponseTokenTypeEnum deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) => TokenResponseTokenTypeEnum.valueOf(
    _fromWire[serialized] ?? (serialized is String ? serialized : ''),
  );
}

class _$TokenResponse extends TokenResponse {
  @override
  final TokenResponseMfaRequiredEnum mfaRequired;
  @override
  final String accessToken;
  @override
  final TokenResponseTokenTypeEnum tokenType;
  @override
  final int expiresIn;
  @override
  final String? refreshToken;
  @override
  final MeResponse user;

  factory _$TokenResponse([void Function(TokenResponseBuilder)? updates]) =>
      (TokenResponseBuilder()..update(updates))._build();

  _$TokenResponse._({
    required this.mfaRequired,
    required this.accessToken,
    required this.tokenType,
    required this.expiresIn,
    this.refreshToken,
    required this.user,
  }) : super._();
  @override
  TokenResponse rebuild(void Function(TokenResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  TokenResponseBuilder toBuilder() => TokenResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is TokenResponse &&
        mfaRequired == other.mfaRequired &&
        accessToken == other.accessToken &&
        tokenType == other.tokenType &&
        expiresIn == other.expiresIn &&
        refreshToken == other.refreshToken &&
        user == other.user;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, mfaRequired.hashCode);
    _$hash = $jc(_$hash, accessToken.hashCode);
    _$hash = $jc(_$hash, tokenType.hashCode);
    _$hash = $jc(_$hash, expiresIn.hashCode);
    _$hash = $jc(_$hash, refreshToken.hashCode);
    _$hash = $jc(_$hash, user.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'TokenResponse')
          ..add('mfaRequired', mfaRequired)
          ..add('accessToken', accessToken)
          ..add('tokenType', tokenType)
          ..add('expiresIn', expiresIn)
          ..add('refreshToken', refreshToken)
          ..add('user', user))
        .toString();
  }
}

class TokenResponseBuilder
    implements Builder<TokenResponse, TokenResponseBuilder> {
  _$TokenResponse? _$v;

  TokenResponseMfaRequiredEnum? _mfaRequired;
  TokenResponseMfaRequiredEnum? get mfaRequired => _$this._mfaRequired;
  set mfaRequired(TokenResponseMfaRequiredEnum? mfaRequired) =>
      _$this._mfaRequired = mfaRequired;

  String? _accessToken;
  String? get accessToken => _$this._accessToken;
  set accessToken(String? accessToken) => _$this._accessToken = accessToken;

  TokenResponseTokenTypeEnum? _tokenType;
  TokenResponseTokenTypeEnum? get tokenType => _$this._tokenType;
  set tokenType(TokenResponseTokenTypeEnum? tokenType) =>
      _$this._tokenType = tokenType;

  int? _expiresIn;
  int? get expiresIn => _$this._expiresIn;
  set expiresIn(int? expiresIn) => _$this._expiresIn = expiresIn;

  String? _refreshToken;
  String? get refreshToken => _$this._refreshToken;
  set refreshToken(String? refreshToken) => _$this._refreshToken = refreshToken;

  MeResponseBuilder? _user;
  MeResponseBuilder get user => _$this._user ??= MeResponseBuilder();
  set user(MeResponseBuilder? user) => _$this._user = user;

  TokenResponseBuilder() {
    TokenResponse._defaults(this);
  }

  TokenResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _mfaRequired = $v.mfaRequired;
      _accessToken = $v.accessToken;
      _tokenType = $v.tokenType;
      _expiresIn = $v.expiresIn;
      _refreshToken = $v.refreshToken;
      _user = $v.user.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(TokenResponse other) {
    _$v = other as _$TokenResponse;
  }

  @override
  void update(void Function(TokenResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  TokenResponse build() => _build();

  _$TokenResponse _build() {
    _$TokenResponse _$result;
    try {
      _$result =
          _$v ??
          _$TokenResponse._(
            mfaRequired: BuiltValueNullFieldError.checkNotNull(
              mfaRequired,
              r'TokenResponse',
              'mfaRequired',
            ),
            accessToken: BuiltValueNullFieldError.checkNotNull(
              accessToken,
              r'TokenResponse',
              'accessToken',
            ),
            tokenType: BuiltValueNullFieldError.checkNotNull(
              tokenType,
              r'TokenResponse',
              'tokenType',
            ),
            expiresIn: BuiltValueNullFieldError.checkNotNull(
              expiresIn,
              r'TokenResponse',
              'expiresIn',
            ),
            refreshToken: refreshToken,
            user: user.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'user';
        user.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
          r'TokenResponse',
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
