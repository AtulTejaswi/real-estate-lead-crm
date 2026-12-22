//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:crm_api/src/model/task_type.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'follow_up_create_request.g.dart';

/// FollowUpCreateRequest
///
/// Properties:
/// * [leadId] 
/// * [assigneeId] - Defaults to caller (agent) or lead assignee
/// * [type] 
/// * [dueAt] 
/// * [notes] 
/// * [confirmPastDue] 
@BuiltValue()
abstract class FollowUpCreateRequest implements Built<FollowUpCreateRequest, FollowUpCreateRequestBuilder> {
  @BuiltValueField(wireName: r'leadId')
  String get leadId;

  /// Defaults to caller (agent) or lead assignee
  @BuiltValueField(wireName: r'assigneeId')
  String? get assigneeId;

  @BuiltValueField(wireName: r'type')
  TaskType get type;
  // enum typeEnum {  CALL,  WHATSAPP,  MEETING,  SITE_VISIT,  EMAIL,  OTHER,  };

  @BuiltValueField(wireName: r'dueAt')
  DateTime get dueAt;

  @BuiltValueField(wireName: r'notes')
  String? get notes;

  @BuiltValueField(wireName: r'confirmPastDue')
  bool? get confirmPastDue;

  FollowUpCreateRequest._();

  factory FollowUpCreateRequest([void updates(FollowUpCreateRequestBuilder b)]) = _$FollowUpCreateRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(FollowUpCreateRequestBuilder b) => b
      ..confirmPastDue = false;

  @BuiltValueSerializer(custom: true)
  static Serializer<FollowUpCreateRequest> get serializer => _$FollowUpCreateRequestSerializer();
}

class _$FollowUpCreateRequestSerializer implements PrimitiveSerializer<FollowUpCreateRequest> {
  @override
  final Iterable<Type> types = const [FollowUpCreateRequest, _$FollowUpCreateRequest];

  @override
  final String wireName = r'FollowUpCreateRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    FollowUpCreateRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'leadId';
    yield serializers.serialize(
      object.leadId,
      specifiedType: const FullType(String),
    );
    if (object.assigneeId != null) {
      yield r'assigneeId';
      yield serializers.serialize(
        object.assigneeId,
        specifiedType: const FullType(String),
      );
    }
    yield r'type';
    yield serializers.serialize(
      object.type,
      specifiedType: const FullType(TaskType),
    );
    yield r'dueAt';
    yield serializers.serialize(
      object.dueAt,
      specifiedType: const FullType(DateTime),
    );
    if (object.notes != null) {
      yield r'notes';
      yield serializers.serialize(
        object.notes,
        specifiedType: const FullType(String),
      );
    }
    if (object.confirmPastDue != null) {
      yield r'confirmPastDue';
      yield serializers.serialize(
        object.confirmPastDue,
        specifiedType: const FullType(bool),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    FollowUpCreateRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required FollowUpCreateRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'leadId':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.leadId = valueDes;
          break;
        case r'assigneeId':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.assigneeId = valueDes;
          break;
        case r'type':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(TaskType),
          ) as TaskType;
          result.type = valueDes;
          break;
        case r'dueAt':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(DateTime),
          ) as DateTime;
          result.dueAt = valueDes;
          break;
        case r'notes':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.notes = valueDes;
          break;
        case r'confirmPastDue':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(bool),
          ) as bool?;
          if (valueDes == null) continue;
          result.confirmPastDue = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  FollowUpCreateRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = FollowUpCreateRequestBuilder();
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


