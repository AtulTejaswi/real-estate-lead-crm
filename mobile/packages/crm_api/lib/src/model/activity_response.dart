//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:crm_api/src/model/user_ref.dart';
import 'package:built_value/json_object.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'activity_response.g.dart';

/// ActivityResponse
///
/// Properties:
/// * [id] 
/// * [type] 
/// * [actor] 
/// * [occurredAt] 
/// * [summary] 
/// * [details] 
/// * [priorActivityId] 
@BuiltValue()
abstract class ActivityResponse implements Built<ActivityResponse, ActivityResponseBuilder> {
  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'type')
  ActivityResponseTypeEnum get type;
  // enum typeEnum {  CREATED,  ASSIGNED,  CONTACT_LOGGED,  NOTE,  NOTE_CORRECTED,  STAGE_CHANGED,  FOLLOW_UP_CREATED,  FOLLOW_UP_COMPLETED,  FOLLOW_UP_RESCHEDULED,  FOLLOW_UP_CANCELLED,  VISIT_SCHEDULED,  VISIT_OUTCOME,  ATTACHMENT_ADDED,  CONSENT_CHANGED,  DUPLICATE_MERGED,  REOPENED,  ARCHIVED,  RESTORED,  };

  @BuiltValueField(wireName: r'actor')
  UserRef? get actor;

  @BuiltValueField(wireName: r'occurredAt')
  DateTime get occurredAt;

  @BuiltValueField(wireName: r'summary')
  String get summary;

  @BuiltValueField(wireName: r'details')
  BuiltMap<String, JsonObject?>? get details;

  @BuiltValueField(wireName: r'priorActivityId')
  String? get priorActivityId;

  ActivityResponse._();

  factory ActivityResponse([void updates(ActivityResponseBuilder b)]) = _$ActivityResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ActivityResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ActivityResponse> get serializer => _$ActivityResponseSerializer();
}

class _$ActivityResponseSerializer implements PrimitiveSerializer<ActivityResponse> {
  @override
  final Iterable<Type> types = const [ActivityResponse, _$ActivityResponse];

  @override
  final String wireName = r'ActivityResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ActivityResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'id';
    yield serializers.serialize(
      object.id,
      specifiedType: const FullType(String),
    );
    yield r'type';
    yield serializers.serialize(
      object.type,
      specifiedType: const FullType(ActivityResponseTypeEnum),
    );
    if (object.actor != null) {
      yield r'actor';
      yield serializers.serialize(
        object.actor,
        specifiedType: const FullType.nullable(UserRef),
      );
    }
    yield r'occurredAt';
    yield serializers.serialize(
      object.occurredAt,
      specifiedType: const FullType(DateTime),
    );
    yield r'summary';
    yield serializers.serialize(
      object.summary,
      specifiedType: const FullType(String),
    );
    if (object.details != null) {
      yield r'details';
      yield serializers.serialize(
        object.details,
        specifiedType: const FullType(BuiltMap, [FullType(String), FullType.nullable(JsonObject)]),
      );
    }
    if (object.priorActivityId != null) {
      yield r'priorActivityId';
      yield serializers.serialize(
        object.priorActivityId,
        specifiedType: const FullType.nullable(String),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    ActivityResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ActivityResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.id = valueDes;
          break;
        case r'type':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(ActivityResponseTypeEnum),
          ) as ActivityResponseTypeEnum;
          result.type = valueDes;
          break;
        case r'actor':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(UserRef),
          ) as UserRef?;
          if (valueDes == null) continue;
          result.actor.replace(valueDes);
          break;
        case r'occurredAt':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(DateTime),
          ) as DateTime;
          result.occurredAt = valueDes;
          break;
        case r'summary':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.summary = valueDes;
          break;
        case r'details':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(BuiltMap, [FullType(String), FullType.nullable(JsonObject)]),
          ) as BuiltMap<String, JsonObject?>?;
          if (valueDes == null) continue;
          result.details.replace(valueDes);
          break;
        case r'priorActivityId':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.priorActivityId = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ActivityResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ActivityResponseBuilder();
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


class ActivityResponseTypeEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'CREATED')
  static const ActivityResponseTypeEnum CREATED = _$activityResponseTypeEnum_CREATED;
  @BuiltValueEnumConst(wireName: r'ASSIGNED')
  static const ActivityResponseTypeEnum ASSIGNED = _$activityResponseTypeEnum_ASSIGNED;
  @BuiltValueEnumConst(wireName: r'CONTACT_LOGGED')
  static const ActivityResponseTypeEnum CONTACT_LOGGED = _$activityResponseTypeEnum_CONTACT_LOGGED;
  @BuiltValueEnumConst(wireName: r'NOTE')
  static const ActivityResponseTypeEnum NOTE = _$activityResponseTypeEnum_NOTE;
  @BuiltValueEnumConst(wireName: r'NOTE_CORRECTED')
  static const ActivityResponseTypeEnum NOTE_CORRECTED = _$activityResponseTypeEnum_NOTE_CORRECTED;
  @BuiltValueEnumConst(wireName: r'STAGE_CHANGED')
  static const ActivityResponseTypeEnum STAGE_CHANGED = _$activityResponseTypeEnum_STAGE_CHANGED;
  @BuiltValueEnumConst(wireName: r'FOLLOW_UP_CREATED')
  static const ActivityResponseTypeEnum FOLLOW_UP_CREATED = _$activityResponseTypeEnum_FOLLOW_UP_CREATED;
  @BuiltValueEnumConst(wireName: r'FOLLOW_UP_COMPLETED')
  static const ActivityResponseTypeEnum FOLLOW_UP_COMPLETED = _$activityResponseTypeEnum_FOLLOW_UP_COMPLETED;
  @BuiltValueEnumConst(wireName: r'FOLLOW_UP_RESCHEDULED')
  static const ActivityResponseTypeEnum FOLLOW_UP_RESCHEDULED = _$activityResponseTypeEnum_FOLLOW_UP_RESCHEDULED;
  @BuiltValueEnumConst(wireName: r'FOLLOW_UP_CANCELLED')
  static const ActivityResponseTypeEnum FOLLOW_UP_CANCELLED = _$activityResponseTypeEnum_FOLLOW_UP_CANCELLED;
  @BuiltValueEnumConst(wireName: r'VISIT_SCHEDULED')
  static const ActivityResponseTypeEnum VISIT_SCHEDULED = _$activityResponseTypeEnum_VISIT_SCHEDULED;
  @BuiltValueEnumConst(wireName: r'VISIT_OUTCOME')
  static const ActivityResponseTypeEnum VISIT_OUTCOME = _$activityResponseTypeEnum_VISIT_OUTCOME;
  @BuiltValueEnumConst(wireName: r'ATTACHMENT_ADDED')
  static const ActivityResponseTypeEnum ATTACHMENT_ADDED = _$activityResponseTypeEnum_ATTACHMENT_ADDED;
  @BuiltValueEnumConst(wireName: r'CONSENT_CHANGED')
  static const ActivityResponseTypeEnum CONSENT_CHANGED = _$activityResponseTypeEnum_CONSENT_CHANGED;
  @BuiltValueEnumConst(wireName: r'DUPLICATE_MERGED')
  static const ActivityResponseTypeEnum DUPLICATE_MERGED = _$activityResponseTypeEnum_DUPLICATE_MERGED;
  @BuiltValueEnumConst(wireName: r'REOPENED')
  static const ActivityResponseTypeEnum REOPENED = _$activityResponseTypeEnum_REOPENED;
  @BuiltValueEnumConst(wireName: r'ARCHIVED')
  static const ActivityResponseTypeEnum ARCHIVED = _$activityResponseTypeEnum_ARCHIVED;
  @BuiltValueEnumConst(wireName: r'RESTORED')
  static const ActivityResponseTypeEnum RESTORED = _$activityResponseTypeEnum_RESTORED;

  static Serializer<ActivityResponseTypeEnum> get serializer => _$activityResponseTypeEnumSerializer;

  const ActivityResponseTypeEnum._(String name): super(name);

  static BuiltSet<ActivityResponseTypeEnum> get values => _$activityResponseTypeEnumValues;
  static ActivityResponseTypeEnum valueOf(String name) => _$activityResponseTypeEnumValueOf(name);
}

