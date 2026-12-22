//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:crm_api/src/model/task_type.dart';
import 'package:crm_api/src/model/task_status.dart';
import 'package:crm_api/src/model/user_ref.dart';
import 'package:crm_api/src/model/lead_ref.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'follow_up_response.g.dart';

/// FollowUpResponse
///
/// Properties:
/// * [id] 
/// * [lead] 
/// * [assignee] 
/// * [type] 
/// * [dueAt] 
/// * [status] 
/// * [notes] 
/// * [outcome] 
/// * [completedAt] 
/// * [completedBy] 
/// * [cancelledReason] 
/// * [createdAt] 
/// * [updatedAt] 
/// * [version] 
@BuiltValue()
abstract class FollowUpResponse implements Built<FollowUpResponse, FollowUpResponseBuilder> {
  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'lead')
  LeadRef get lead;

  @BuiltValueField(wireName: r'assignee')
  UserRef get assignee;

  @BuiltValueField(wireName: r'type')
  TaskType get type;
  // enum typeEnum {  CALL,  WHATSAPP,  MEETING,  SITE_VISIT,  EMAIL,  OTHER,  };

  @BuiltValueField(wireName: r'dueAt')
  DateTime get dueAt;

  @BuiltValueField(wireName: r'status')
  TaskStatus get status;
  // enum statusEnum {  OPEN,  COMPLETED,  CANCELLED,  };

  @BuiltValueField(wireName: r'notes')
  String? get notes;

  @BuiltValueField(wireName: r'outcome')
  String? get outcome;

  @BuiltValueField(wireName: r'completedAt')
  DateTime? get completedAt;

  @BuiltValueField(wireName: r'completedBy')
  UserRef? get completedBy;

  @BuiltValueField(wireName: r'cancelledReason')
  String? get cancelledReason;

  @BuiltValueField(wireName: r'createdAt')
  DateTime get createdAt;

  @BuiltValueField(wireName: r'updatedAt')
  DateTime get updatedAt;

  @BuiltValueField(wireName: r'version')
  int get version;

  FollowUpResponse._();

  factory FollowUpResponse([void updates(FollowUpResponseBuilder b)]) = _$FollowUpResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(FollowUpResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<FollowUpResponse> get serializer => _$FollowUpResponseSerializer();
}

class _$FollowUpResponseSerializer implements PrimitiveSerializer<FollowUpResponse> {
  @override
  final Iterable<Type> types = const [FollowUpResponse, _$FollowUpResponse];

  @override
  final String wireName = r'FollowUpResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    FollowUpResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'id';
    yield serializers.serialize(
      object.id,
      specifiedType: const FullType(String),
    );
    yield r'lead';
    yield serializers.serialize(
      object.lead,
      specifiedType: const FullType(LeadRef),
    );
    yield r'assignee';
    yield serializers.serialize(
      object.assignee,
      specifiedType: const FullType(UserRef),
    );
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
    yield r'status';
    yield serializers.serialize(
      object.status,
      specifiedType: const FullType(TaskStatus),
    );
    if (object.notes != null) {
      yield r'notes';
      yield serializers.serialize(
        object.notes,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.outcome != null) {
      yield r'outcome';
      yield serializers.serialize(
        object.outcome,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.completedAt != null) {
      yield r'completedAt';
      yield serializers.serialize(
        object.completedAt,
        specifiedType: const FullType.nullable(DateTime),
      );
    }
    if (object.completedBy != null) {
      yield r'completedBy';
      yield serializers.serialize(
        object.completedBy,
        specifiedType: const FullType.nullable(UserRef),
      );
    }
    if (object.cancelledReason != null) {
      yield r'cancelledReason';
      yield serializers.serialize(
        object.cancelledReason,
        specifiedType: const FullType.nullable(String),
      );
    }
    yield r'createdAt';
    yield serializers.serialize(
      object.createdAt,
      specifiedType: const FullType(DateTime),
    );
    yield r'updatedAt';
    yield serializers.serialize(
      object.updatedAt,
      specifiedType: const FullType(DateTime),
    );
    yield r'version';
    yield serializers.serialize(
      object.version,
      specifiedType: const FullType(int),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    FollowUpResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required FollowUpResponseBuilder result,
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
        case r'lead':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(LeadRef),
          ) as LeadRef;
          result.lead.replace(valueDes);
          break;
        case r'assignee':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(UserRef),
          ) as UserRef;
          result.assignee.replace(valueDes);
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
        case r'status':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(TaskStatus),
          ) as TaskStatus;
          result.status = valueDes;
          break;
        case r'notes':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.notes = valueDes;
          break;
        case r'outcome':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.outcome = valueDes;
          break;
        case r'completedAt':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(DateTime),
          ) as DateTime?;
          if (valueDes == null) continue;
          result.completedAt = valueDes;
          break;
        case r'completedBy':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(UserRef),
          ) as UserRef?;
          if (valueDes == null) continue;
          result.completedBy.replace(valueDes);
          break;
        case r'cancelledReason':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.cancelledReason = valueDes;
          break;
        case r'createdAt':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(DateTime),
          ) as DateTime;
          result.createdAt = valueDes;
          break;
        case r'updatedAt':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(DateTime),
          ) as DateTime;
          result.updatedAt = valueDes;
          break;
        case r'version':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.version = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  FollowUpResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = FollowUpResponseBuilder();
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


