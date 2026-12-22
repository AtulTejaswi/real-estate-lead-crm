//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'mfa_required_response.g.dart';

/// MfaRequiredResponse
///
/// Properties:
/// * [mfaRequired] 
/// * [mfaToken] - Short-lived challenge token
/// * [expiresAt] 
@BuiltValue()
abstract class MfaRequiredResponse implements Built<MfaRequiredResponse, MfaRequiredResponseBuilder> {
  @BuiltValueField(wireName: r'mfaRequired')
  MfaRequiredResponseMfaRequiredEnum get mfaRequired;
  // enum mfaRequiredEnum {  true,  };

  /// Short-lived challenge token
  @BuiltValueField(wireName: r'mfaToken')
  String get mfaToken;

  @BuiltValueField(wireName: r'expiresAt')
  DateTime get expiresAt;

  MfaRequiredResponse._();

  factory MfaRequiredResponse([void updates(MfaRequiredResponseBuilder b)]) = _$MfaRequiredResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(MfaRequiredResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<MfaRequiredResponse> get serializer => _$MfaRequiredResponseSerializer();
}

class _$MfaRequiredResponseSerializer implements PrimitiveSerializer<MfaRequiredResponse> {
  @override
  final Iterable<Type> types = const [MfaRequiredResponse, _$MfaRequiredResponse];

  @override
  final String wireName = r'MfaRequiredResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    MfaRequiredResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'mfaRequired';
    yield serializers.serialize(
      object.mfaRequired,
      specifiedType: const FullType(MfaRequiredResponseMfaRequiredEnum),
    );
    yield r'mfaToken';
    yield serializers.serialize(
      object.mfaToken,
      specifiedType: const FullType(String),
    );
    yield r'expiresAt';
    yield serializers.serialize(
      object.expiresAt,
      specifiedType: const FullType(DateTime),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    MfaRequiredResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required MfaRequiredResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'mfaRequired':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(MfaRequiredResponseMfaRequiredEnum),
          ) as MfaRequiredResponseMfaRequiredEnum;
          result.mfaRequired = valueDes;
          break;
        case r'mfaToken':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.mfaToken = valueDes;
          break;
        case r'expiresAt':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(DateTime),
          ) as DateTime;
          result.expiresAt = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  MfaRequiredResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = MfaRequiredResponseBuilder();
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


class MfaRequiredResponseMfaRequiredEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'true')
  static const MfaRequiredResponseMfaRequiredEnum true_ = _$mfaRequiredResponseMfaRequiredEnum_true_;

  static Serializer<MfaRequiredResponseMfaRequiredEnum> get serializer => _$mfaRequiredResponseMfaRequiredEnumSerializer;

  const MfaRequiredResponseMfaRequiredEnum._(String name): super(name);

  static BuiltSet<MfaRequiredResponseMfaRequiredEnum> get values => _$mfaRequiredResponseMfaRequiredEnumValues;
  static MfaRequiredResponseMfaRequiredEnum valueOf(String name) => _$mfaRequiredResponseMfaRequiredEnumValueOf(name);
}

