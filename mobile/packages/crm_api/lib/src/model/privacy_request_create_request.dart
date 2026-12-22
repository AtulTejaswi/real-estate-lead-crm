//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:crm_api/src/model/privacy_request_type.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'privacy_request_create_request.g.dart';

/// PrivacyRequestCreateRequest
///
/// Properties:
/// * [type] 
/// * [subjectName] 
/// * [subjectPhone] 
/// * [subjectEmail] 
/// * [details] 
@BuiltValue()
abstract class PrivacyRequestCreateRequest implements Built<PrivacyRequestCreateRequest, PrivacyRequestCreateRequestBuilder> {
  @BuiltValueField(wireName: r'type')
  PrivacyRequestType get type;
  // enum typeEnum {  ACCESS,  EXPORT,  CORRECTION,  ERASURE,  DO_NOT_CONTACT,  GRIEVANCE,  NOMINATION,  };

  @BuiltValueField(wireName: r'subjectName')
  String get subjectName;

  @BuiltValueField(wireName: r'subjectPhone')
  String? get subjectPhone;

  @BuiltValueField(wireName: r'subjectEmail')
  String? get subjectEmail;

  @BuiltValueField(wireName: r'details')
  String? get details;

  PrivacyRequestCreateRequest._();

  factory PrivacyRequestCreateRequest([void updates(PrivacyRequestCreateRequestBuilder b)]) = _$PrivacyRequestCreateRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(PrivacyRequestCreateRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<PrivacyRequestCreateRequest> get serializer => _$PrivacyRequestCreateRequestSerializer();
}

class _$PrivacyRequestCreateRequestSerializer implements PrimitiveSerializer<PrivacyRequestCreateRequest> {
  @override
  final Iterable<Type> types = const [PrivacyRequestCreateRequest, _$PrivacyRequestCreateRequest];

  @override
  final String wireName = r'PrivacyRequestCreateRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    PrivacyRequestCreateRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'type';
    yield serializers.serialize(
      object.type,
      specifiedType: const FullType(PrivacyRequestType),
    );
    yield r'subjectName';
    yield serializers.serialize(
      object.subjectName,
      specifiedType: const FullType(String),
    );
    if (object.subjectPhone != null) {
      yield r'subjectPhone';
      yield serializers.serialize(
        object.subjectPhone,
        specifiedType: const FullType(String),
      );
    }
    if (object.subjectEmail != null) {
      yield r'subjectEmail';
      yield serializers.serialize(
        object.subjectEmail,
        specifiedType: const FullType(String),
      );
    }
    if (object.details != null) {
      yield r'details';
      yield serializers.serialize(
        object.details,
        specifiedType: const FullType(String),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    PrivacyRequestCreateRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required PrivacyRequestCreateRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'type':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(PrivacyRequestType),
          ) as PrivacyRequestType;
          result.type = valueDes;
          break;
        case r'subjectName':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.subjectName = valueDes;
          break;
        case r'subjectPhone':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.subjectPhone = valueDes;
          break;
        case r'subjectEmail':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.subjectEmail = valueDes;
          break;
        case r'details':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.details = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  PrivacyRequestCreateRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = PrivacyRequestCreateRequestBuilder();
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


