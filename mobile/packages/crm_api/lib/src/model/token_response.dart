//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:crm_api/src/model/me_response.dart';
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'token_response.g.dart';

/// TokenResponse
///
/// Properties:
/// * [mfaRequired] 
/// * [accessToken] 
/// * [tokenType] 
/// * [expiresIn] - Seconds; 600
/// * [refreshToken] - Returned for mobile clients only. Web uses the HttpOnly cookie.
/// * [user] 
@BuiltValue()
abstract class TokenResponse implements Built<TokenResponse, TokenResponseBuilder> {
  @BuiltValueField(wireName: r'mfaRequired')
  TokenResponseMfaRequiredEnum get mfaRequired;
  // enum mfaRequiredEnum {  false,  };

  @BuiltValueField(wireName: r'accessToken')
  String get accessToken;

  @BuiltValueField(wireName: r'tokenType')
  TokenResponseTokenTypeEnum get tokenType;
  // enum tokenTypeEnum {  Bearer,  };

  /// Seconds; 600
  @BuiltValueField(wireName: r'expiresIn')
  int get expiresIn;

  /// Returned for mobile clients only. Web uses the HttpOnly cookie.
  @BuiltValueField(wireName: r'refreshToken')
  String? get refreshToken;

  @BuiltValueField(wireName: r'user')
  MeResponse get user;

  TokenResponse._();

  factory TokenResponse([void updates(TokenResponseBuilder b)]) = _$TokenResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(TokenResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<TokenResponse> get serializer => _$TokenResponseSerializer();
}

class _$TokenResponseSerializer implements PrimitiveSerializer<TokenResponse> {
  @override
  final Iterable<Type> types = const [TokenResponse, _$TokenResponse];

  @override
  final String wireName = r'TokenResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    TokenResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'mfaRequired';
    yield serializers.serialize(
      object.mfaRequired,
      specifiedType: const FullType(TokenResponseMfaRequiredEnum),
    );
    yield r'accessToken';
    yield serializers.serialize(
      object.accessToken,
      specifiedType: const FullType(String),
    );
    yield r'tokenType';
    yield serializers.serialize(
      object.tokenType,
      specifiedType: const FullType(TokenResponseTokenTypeEnum),
    );
    yield r'expiresIn';
    yield serializers.serialize(
      object.expiresIn,
      specifiedType: const FullType(int),
    );
    if (object.refreshToken != null) {
      yield r'refreshToken';
      yield serializers.serialize(
        object.refreshToken,
        specifiedType: const FullType(String),
      );
    }
    yield r'user';
    yield serializers.serialize(
      object.user,
      specifiedType: const FullType(MeResponse),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    TokenResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required TokenResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'mfaRequired':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(TokenResponseMfaRequiredEnum),
          ) as TokenResponseMfaRequiredEnum;
          result.mfaRequired = valueDes;
          break;
        case r'accessToken':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.accessToken = valueDes;
          break;
        case r'tokenType':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(TokenResponseTokenTypeEnum),
          ) as TokenResponseTokenTypeEnum;
          result.tokenType = valueDes;
          break;
        case r'expiresIn':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.expiresIn = valueDes;
          break;
        case r'refreshToken':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.refreshToken = valueDes;
          break;
        case r'user':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(MeResponse),
          ) as MeResponse;
          result.user.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  TokenResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = TokenResponseBuilder();
    final serializedList = (serialized as Iterable<Object?>).toList();
    final unhandled = <Object?>[];
    _deserializeProperties(
      serializers,
      serialized,
      specifiedType: specifiedType,
      serializedList: serializedList,
      unhandled: unhandled,
      result: result,
    );
    return result.build();
  }
}


class TokenResponseMfaRequiredEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'false')
  static const TokenResponseMfaRequiredEnum false_ = _$tokenResponseMfaRequiredEnum_false_;

  static Serializer<TokenResponseMfaRequiredEnum> get serializer => _$tokenResponseMfaRequiredEnumSerializer;

  const TokenResponseMfaRequiredEnum._(String name): super(name);

  static BuiltSet<TokenResponseMfaRequiredEnum> get values => _$tokenResponseMfaRequiredEnumValues;
  static TokenResponseMfaRequiredEnum valueOf(String name) => _$tokenResponseMfaRequiredEnumValueOf(name);
}

class TokenResponseTokenTypeEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'Bearer')
  static const TokenResponseTokenTypeEnum bearer = _$tokenResponseTokenTypeEnum_bearer;

  static Serializer<TokenResponseTokenTypeEnum> get serializer => _$tokenResponseTokenTypeEnumSerializer;

  const TokenResponseTokenTypeEnum._(String name): super(name);

  static BuiltSet<TokenResponseTokenTypeEnum> get values => _$tokenResponseTokenTypeEnumValues;
  static TokenResponseTokenTypeEnum valueOf(String name) => _$tokenResponseTokenTypeEnumValueOf(name);
}

