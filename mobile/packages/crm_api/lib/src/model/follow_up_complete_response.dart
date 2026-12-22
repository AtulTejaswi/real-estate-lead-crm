//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:crm_api/src/model/follow_up_response.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'follow_up_complete_response.g.dart';

/// FollowUpCompleteResponse
///
/// Properties:
/// * [task] 
/// * [nextTask] 
@BuiltValue()
abstract class FollowUpCompleteResponse implements Built<FollowUpCompleteResponse, FollowUpCompleteResponseBuilder> {
  @BuiltValueField(wireName: r'task')
  FollowUpResponse get task;

  @BuiltValueField(wireName: r'nextTask')
  FollowUpResponse? get nextTask;

  FollowUpCompleteResponse._();

  factory FollowUpCompleteResponse([void updates(FollowUpCompleteResponseBuilder b)]) = _$FollowUpCompleteResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(FollowUpCompleteResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<FollowUpCompleteResponse> get serializer => _$FollowUpCompleteResponseSerializer();
}

class _$FollowUpCompleteResponseSerializer implements PrimitiveSerializer<FollowUpCompleteResponse> {
  @override
  final Iterable<Type> types = const [FollowUpCompleteResponse, _$FollowUpCompleteResponse];

  @override
  final String wireName = r'FollowUpCompleteResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    FollowUpCompleteResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'task';
    yield serializers.serialize(
      object.task,
      specifiedType: const FullType(FollowUpResponse),
    );
    if (object.nextTask != null) {
      yield r'nextTask';
      yield serializers.serialize(
        object.nextTask,
        specifiedType: const FullType.nullable(FollowUpResponse),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    FollowUpCompleteResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required FollowUpCompleteResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'task':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(FollowUpResponse),
          ) as FollowUpResponse;
          result.task.replace(valueDes);
          break;
        case r'nextTask':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(FollowUpResponse),
          ) as FollowUpResponse?;
          if (valueDes == null) continue;
          result.nextTask.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  FollowUpCompleteResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = FollowUpCompleteResponseBuilder();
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


