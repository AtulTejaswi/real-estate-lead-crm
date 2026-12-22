//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'mfa_enroll_request.g.dart';

/// MfaEnrollRequest
///
/// Properties:
/// * [action] 
/// * [currentPassword] 
/// * [code] - Required when action=confirm
@BuiltValue()
abstract class MfaEnrollRequest implements Built<MfaEnrollRequest, MfaEnrollRequestBuilder> {
  @BuiltValueField(wireName: r'action')
  MfaEnrollRequestActionEnum get action;
  // enum actionEnum {  begin,  confirm,  };

  @BuiltValueField(wireName: r'currentPassword')
  String get currentPassword;

  /// Required when action=confirm
  @BuiltValueField(wireName: r'code')
  String? get code;

  MfaEnrollRequest._();

  factory MfaEnrollRequest([void updates(MfaEnrollRequestBuilder b)]) = _$MfaEnrollRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(MfaEnrollRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<MfaEnrollRequest> get serializer => _$MfaEnrollRequestSerializer();
}

class _$MfaEnrollRequestSerializer implements PrimitiveSerializer<MfaEnrollRequest> {
  @override
  final Iterable<Type> types = const [MfaEnrollRequest, _$MfaEnrollRequest];

  @override
  final String wireName = r'MfaEnrollRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    MfaEnrollRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'action';
    yield serializers.serialize(
      object.action,
      specifiedType: const FullType(MfaEnrollRequestActionEnum),
    );
    yield r'currentPassword';
    yield serializers.serialize(
      object.currentPassword,
      specifiedType: const FullType(String),
    );
    if (object.code != null) {
      yield r'code';
      yield serializers.serialize(
        object.code,
        specifiedType: const FullType(String),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    MfaEnrollRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required MfaEnrollRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'action':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(MfaEnrollRequestActionEnum),
          ) as MfaEnrollRequestActionEnum;
          result.action = valueDes;
          break;
        case r'currentPassword':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.currentPassword = valueDes;
          break;
        case r'code':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.code = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  MfaEnrollRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = MfaEnrollRequestBuilder();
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


class MfaEnrollRequestActionEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'begin')
  static const MfaEnrollRequestActionEnum begin = _$mfaEnrollRequestActionEnum_begin;
  @BuiltValueEnumConst(wireName: r'confirm')
  static const MfaEnrollRequestActionEnum confirm = _$mfaEnrollRequestActionEnum_confirm;

  static Serializer<MfaEnrollRequestActionEnum> get serializer => _$mfaEnrollRequestActionEnumSerializer;

  const MfaEnrollRequestActionEnum._(String name): super(name);

  static BuiltSet<MfaEnrollRequestActionEnum> get values => _$mfaEnrollRequestActionEnumValues;
  static MfaEnrollRequestActionEnum valueOf(String name) => _$mfaEnrollRequestActionEnumValueOf(name);
}

