//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:crm_api/src/model/me_response.dart';
import 'package:crm_api/src/model/mfa_required_response.dart';
import 'package:built_collection/built_collection.dart';
import 'package:crm_api/src/model/token_response.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';
import 'package:one_of/one_of.dart';

part 'login_response.g.dart';

/// LoginResponse
///
/// Properties:
/// * [mfaRequired] 
/// * [mfaToken] - Short-lived challenge token
/// * [expiresAt] 
/// * [accessToken] 
/// * [tokenType] 
/// * [expiresIn] - Seconds; 600
/// * [refreshToken] - Returned for mobile clients only. Web uses the HttpOnly cookie.
/// * [user] 
@BuiltValue()
abstract class LoginResponse implements Built<LoginResponse, LoginResponseBuilder> {
  /// One Of [MfaRequiredResponse], [TokenResponse]
  OneOf get oneOf;

  static const String discriminatorFieldName = r'mfaRequired';

  static const Map<String, Type> discriminatorMapping = {
    r'false': TokenResponse,
    r'true': MfaRequiredResponse,
  };

  LoginResponse._();

  factory LoginResponse([void updates(LoginResponseBuilder b)]) = _$LoginResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(LoginResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<LoginResponse> get serializer => _$LoginResponseSerializer();
}

extension LoginResponseDiscriminatorExt on LoginResponse {
    String? get discriminatorValue {
        if (this is TokenResponse) {
            return r'false';
        }
        if (this is MfaRequiredResponse) {
            return r'true';
        }
        return null;
    }
}
extension LoginResponseBuilderDiscriminatorExt on LoginResponseBuilder {
    String? get discriminatorValue {
        if (this is TokenResponseBuilder) {
            return r'false';
        }
        if (this is MfaRequiredResponseBuilder) {
            return r'true';
        }
        return null;
    }
}

class _$LoginResponseSerializer implements PrimitiveSerializer<LoginResponse> {
  @override
  final Iterable<Type> types = const [LoginResponse, _$LoginResponse];

  @override
  final String wireName = r'LoginResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    LoginResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
  }

  @override
  Object serialize(
    Serializers serializers,
    LoginResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final oneOf = object.oneOf;
    return serializers.serialize(oneOf.value, specifiedType: FullType(oneOf.valueType))!;
  }

  @override
  LoginResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = LoginResponseBuilder();
    Object? oneOfDataSrc;
    final serializedList = (serialized as Iterable<Object?>).toList();
    final discIndex = serializedList.indexOf(LoginResponse.discriminatorFieldName) + 1;
    final discValue = serializers.deserialize(serializedList[discIndex], specifiedType: FullType(String)) as String;
    oneOfDataSrc = serialized;
    final oneOfTypes = [TokenResponse, MfaRequiredResponse, ];
    Object oneOfResult;
    Type oneOfType;
    switch (discValue) {
      case r'false':
        oneOfResult = serializers.deserialize(
          oneOfDataSrc,
          specifiedType: FullType(TokenResponse),
        ) as TokenResponse;
        oneOfType = TokenResponse;
        break;
      case r'true':
        oneOfResult = serializers.deserialize(
          oneOfDataSrc,
          specifiedType: FullType(MfaRequiredResponse),
        ) as MfaRequiredResponse;
        oneOfType = MfaRequiredResponse;
        break;
      default:
        throw UnsupportedError("Couldn't deserialize oneOf for the discriminator value: ${discValue}");
    }
    result.oneOf = OneOfDynamic(typeIndex: oneOfTypes.indexOf(oneOfType), types: oneOfTypes, value: oneOfResult);
    return result.build();
  }
}


class LoginResponseMfaRequiredEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'false')
  static const LoginResponseMfaRequiredEnum false_ = _$loginResponseMfaRequiredEnum_false_;

  static Serializer<LoginResponseMfaRequiredEnum> get serializer => _$loginResponseMfaRequiredEnumSerializer;

  const LoginResponseMfaRequiredEnum._(String name): super(name);

  static BuiltSet<LoginResponseMfaRequiredEnum> get values => _$loginResponseMfaRequiredEnumValues;
  static LoginResponseMfaRequiredEnum valueOf(String name) => _$loginResponseMfaRequiredEnumValueOf(name);
}

class LoginResponseTokenTypeEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'Bearer')
  static const LoginResponseTokenTypeEnum bearer = _$loginResponseTokenTypeEnum_bearer;

  static Serializer<LoginResponseTokenTypeEnum> get serializer => _$loginResponseTokenTypeEnumSerializer;

  const LoginResponseTokenTypeEnum._(String name): super(name);

  static BuiltSet<LoginResponseTokenTypeEnum> get values => _$loginResponseTokenTypeEnumValues;
  static LoginResponseTokenTypeEnum valueOf(String name) => _$loginResponseTokenTypeEnumValueOf(name);
}

