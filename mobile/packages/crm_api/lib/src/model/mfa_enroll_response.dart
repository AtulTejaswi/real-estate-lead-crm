//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'mfa_enroll_response.g.dart';

/// MfaEnrollResponse
///
/// Properties:
/// * [status] 
/// * [otpAuthUri] - Present when action=begin
/// * [secret] - Present when action=begin; shown once
/// * [recoveryCodes] - Present when action=confirm; shown once
@BuiltValue()
abstract class MfaEnrollResponse implements Built<MfaEnrollResponse, MfaEnrollResponseBuilder> {
  @BuiltValueField(wireName: r'status')
  MfaEnrollResponseStatusEnum? get status;
  // enum statusEnum {  PENDING,  ACTIVE,  };

  /// Present when action=begin
  @BuiltValueField(wireName: r'otpAuthUri')
  String? get otpAuthUri;

  /// Present when action=begin; shown once
  @BuiltValueField(wireName: r'secret')
  String? get secret;

  /// Present when action=confirm; shown once
  @BuiltValueField(wireName: r'recoveryCodes')
  BuiltList<String>? get recoveryCodes;

  MfaEnrollResponse._();

  factory MfaEnrollResponse([void updates(MfaEnrollResponseBuilder b)]) = _$MfaEnrollResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(MfaEnrollResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<MfaEnrollResponse> get serializer => _$MfaEnrollResponseSerializer();
}

class _$MfaEnrollResponseSerializer implements PrimitiveSerializer<MfaEnrollResponse> {
  @override
  final Iterable<Type> types = const [MfaEnrollResponse, _$MfaEnrollResponse];

  @override
  final String wireName = r'MfaEnrollResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    MfaEnrollResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.status != null) {
      yield r'status';
      yield serializers.serialize(
        object.status,
        specifiedType: const FullType(MfaEnrollResponseStatusEnum),
      );
    }
    if (object.otpAuthUri != null) {
      yield r'otpAuthUri';
      yield serializers.serialize(
        object.otpAuthUri,
        specifiedType: const FullType(String),
      );
    }
    if (object.secret != null) {
      yield r'secret';
      yield serializers.serialize(
        object.secret,
        specifiedType: const FullType(String),
      );
    }
    if (object.recoveryCodes != null) {
      yield r'recoveryCodes';
      yield serializers.serialize(
        object.recoveryCodes,
        specifiedType: const FullType(BuiltList, [FullType(String)]),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    MfaEnrollResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required MfaEnrollResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'status':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(MfaEnrollResponseStatusEnum),
          ) as MfaEnrollResponseStatusEnum?;
          if (valueDes == null) continue;
          result.status = valueDes;
          break;
        case r'otpAuthUri':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.otpAuthUri = valueDes;
          break;
        case r'secret':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.secret = valueDes;
          break;
        case r'recoveryCodes':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(BuiltList, [FullType(String)]),
          ) as BuiltList<String>?;
          if (valueDes == null) continue;
          result.recoveryCodes.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  MfaEnrollResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = MfaEnrollResponseBuilder();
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


class MfaEnrollResponseStatusEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'PENDING')
  static const MfaEnrollResponseStatusEnum PENDING = _$mfaEnrollResponseStatusEnum_PENDING;
  @BuiltValueEnumConst(wireName: r'ACTIVE')
  static const MfaEnrollResponseStatusEnum ACTIVE = _$mfaEnrollResponseStatusEnum_ACTIVE;

  static Serializer<MfaEnrollResponseStatusEnum> get serializer => _$mfaEnrollResponseStatusEnumSerializer;

  const MfaEnrollResponseStatusEnum._(String name): super(name);

  static BuiltSet<MfaEnrollResponseStatusEnum> get values => _$mfaEnrollResponseStatusEnumValues;
  static MfaEnrollResponseStatusEnum valueOf(String name) => _$mfaEnrollResponseStatusEnumValueOf(name);
}

