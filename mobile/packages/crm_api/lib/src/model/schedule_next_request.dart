//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:crm_api/src/model/task_type.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'schedule_next_request.g.dart';

/// ScheduleNextRequest
///
/// Properties:
/// * [type] 
/// * [dueAt] 
/// * [notes] 
@BuiltValue()
abstract class ScheduleNextRequest implements Built<ScheduleNextRequest, ScheduleNextRequestBuilder> {
  @BuiltValueField(wireName: r'type')
  TaskType get type;
  // enum typeEnum {  CALL,  WHATSAPP,  MEETING,  SITE_VISIT,  EMAIL,  OTHER,  };

  @BuiltValueField(wireName: r'dueAt')
  DateTime get dueAt;

  @BuiltValueField(wireName: r'notes')
  String? get notes;

  ScheduleNextRequest._();

  factory ScheduleNextRequest([void updates(ScheduleNextRequestBuilder b)]) = _$ScheduleNextRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ScheduleNextRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ScheduleNextRequest> get serializer => _$ScheduleNextRequestSerializer();
}

class _$ScheduleNextRequestSerializer implements PrimitiveSerializer<ScheduleNextRequest> {
  @override
  final Iterable<Type> types = const [ScheduleNextRequest, _$ScheduleNextRequest];

  @override
  final String wireName = r'ScheduleNextRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ScheduleNextRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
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
  }

  @override
  Object serialize(
    Serializers serializers,
    ScheduleNextRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ScheduleNextRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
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
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ScheduleNextRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ScheduleNextRequestBuilder();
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


