//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:crm_api/src/model/privacy_request_status.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'privacy_request_update_request.g.dart';

/// PrivacyRequestUpdateRequest
///
/// Properties:
/// * [status] 
/// * [outcome] 
@BuiltValue()
abstract class PrivacyRequestUpdateRequest implements Built<PrivacyRequestUpdateRequest, PrivacyRequestUpdateRequestBuilder> {
  @BuiltValueField(wireName: r'status')
  PrivacyRequestStatus? get status;
  // enum statusEnum {  RECEIVED,  IN_PROGRESS,  COMPLETED,  REJECTED,  };

  @BuiltValueField(wireName: r'outcome')
  String? get outcome;

  PrivacyRequestUpdateRequest._();

  factory PrivacyRequestUpdateRequest([void updates(PrivacyRequestUpdateRequestBuilder b)]) = _$PrivacyRequestUpdateRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(PrivacyRequestUpdateRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<PrivacyRequestUpdateRequest> get serializer => _$PrivacyRequestUpdateRequestSerializer();
}

class _$PrivacyRequestUpdateRequestSerializer implements PrimitiveSerializer<PrivacyRequestUpdateRequest> {
  @override
  final Iterable<Type> types = const [PrivacyRequestUpdateRequest, _$PrivacyRequestUpdateRequest];

  @override
  final String wireName = r'PrivacyRequestUpdateRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    PrivacyRequestUpdateRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.status != null) {
      yield r'status';
      yield serializers.serialize(
        object.status,
        specifiedType: const FullType(PrivacyRequestStatus),
      );
    }
    if (object.outcome != null) {
      yield r'outcome';
      yield serializers.serialize(
        object.outcome,
        specifiedType: const FullType(String),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    PrivacyRequestUpdateRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required PrivacyRequestUpdateRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'status':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(PrivacyRequestStatus),
          ) as PrivacyRequestStatus?;
          if (valueDes == null) continue;
          result.status = valueDes;
          break;
        case r'outcome':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.outcome = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  PrivacyRequestUpdateRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = PrivacyRequestUpdateRequestBuilder();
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


