//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:crm_api/src/model/task_type.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'follow_up_update_request.g.dart';

/// FollowUpUpdateRequest
///
/// Properties:
/// * [type] 
/// * [notes] 
/// * [assigneeId] 
@BuiltValue()
abstract class FollowUpUpdateRequest implements Built<FollowUpUpdateRequest, FollowUpUpdateRequestBuilder> {
  @BuiltValueField(wireName: r'type')
  TaskType? get type;
  // enum typeEnum {  CALL,  WHATSAPP,  MEETING,  SITE_VISIT,  EMAIL,  OTHER,  };

  @BuiltValueField(wireName: r'notes')
  String? get notes;

  @BuiltValueField(wireName: r'assigneeId')
  String? get assigneeId;

  FollowUpUpdateRequest._();

  factory FollowUpUpdateRequest([void updates(FollowUpUpdateRequestBuilder b)]) = _$FollowUpUpdateRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(FollowUpUpdateRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<FollowUpUpdateRequest> get serializer => _$FollowUpUpdateRequestSerializer();
}

class _$FollowUpUpdateRequestSerializer implements PrimitiveSerializer<FollowUpUpdateRequest> {
  @override
  final Iterable<Type> types = const [FollowUpUpdateRequest, _$FollowUpUpdateRequest];

  @override
  final String wireName = r'FollowUpUpdateRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    FollowUpUpdateRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.type != null) {
      yield r'type';
      yield serializers.serialize(
        object.type,
        specifiedType: const FullType(TaskType),
      );
    }
    if (object.notes != null) {
      yield r'notes';
      yield serializers.serialize(
        object.notes,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.assigneeId != null) {
      yield r'assigneeId';
      yield serializers.serialize(
        object.assigneeId,
        specifiedType: const FullType(String),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    FollowUpUpdateRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required FollowUpUpdateRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'type':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(TaskType),
          ) as TaskType?;
          if (valueDes == null) continue;
          result.type = valueDes;
          break;
        case r'notes':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.notes = valueDes;
          break;
        case r'assigneeId':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.assigneeId = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  FollowUpUpdateRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = FollowUpUpdateRequestBuilder();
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


