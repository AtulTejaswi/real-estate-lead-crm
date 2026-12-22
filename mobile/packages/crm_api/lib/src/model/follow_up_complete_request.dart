//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:crm_api/src/model/schedule_next_request.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'follow_up_complete_request.g.dart';

/// FollowUpCompleteRequest
///
/// Properties:
/// * [outcome] 
/// * [note] 
/// * [scheduleNext] 
@BuiltValue()
abstract class FollowUpCompleteRequest implements Built<FollowUpCompleteRequest, FollowUpCompleteRequestBuilder> {
  @BuiltValueField(wireName: r'outcome')
  String get outcome;

  @BuiltValueField(wireName: r'note')
  String? get note;

  @BuiltValueField(wireName: r'scheduleNext')
  ScheduleNextRequest? get scheduleNext;

  FollowUpCompleteRequest._();

  factory FollowUpCompleteRequest([void updates(FollowUpCompleteRequestBuilder b)]) = _$FollowUpCompleteRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(FollowUpCompleteRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<FollowUpCompleteRequest> get serializer => _$FollowUpCompleteRequestSerializer();
}

class _$FollowUpCompleteRequestSerializer implements PrimitiveSerializer<FollowUpCompleteRequest> {
  @override
  final Iterable<Type> types = const [FollowUpCompleteRequest, _$FollowUpCompleteRequest];

  @override
  final String wireName = r'FollowUpCompleteRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    FollowUpCompleteRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'outcome';
    yield serializers.serialize(
      object.outcome,
      specifiedType: const FullType(String),
    );
    if (object.note != null) {
      yield r'note';
      yield serializers.serialize(
        object.note,
        specifiedType: const FullType(String),
      );
    }
    if (object.scheduleNext != null) {
      yield r'scheduleNext';
      yield serializers.serialize(
        object.scheduleNext,
        specifiedType: const FullType(ScheduleNextRequest),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    FollowUpCompleteRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required FollowUpCompleteRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'outcome':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.outcome = valueDes;
          break;
        case r'note':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.note = valueDes;
          break;
        case r'scheduleNext':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(ScheduleNextRequest),
          ) as ScheduleNextRequest?;
          if (valueDes == null) continue;
          result.scheduleNext.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  FollowUpCompleteRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = FollowUpCompleteRequestBuilder();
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


