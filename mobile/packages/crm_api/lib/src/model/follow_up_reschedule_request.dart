//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'follow_up_reschedule_request.g.dart';

/// FollowUpRescheduleRequest
///
/// Properties:
/// * [dueAt] 
/// * [reason] 
/// * [confirmPastDue] 
@BuiltValue()
abstract class FollowUpRescheduleRequest implements Built<FollowUpRescheduleRequest, FollowUpRescheduleRequestBuilder> {
  @BuiltValueField(wireName: r'dueAt')
  DateTime get dueAt;

  @BuiltValueField(wireName: r'reason')
  String? get reason;

  @BuiltValueField(wireName: r'confirmPastDue')
  bool? get confirmPastDue;

  FollowUpRescheduleRequest._();

  factory FollowUpRescheduleRequest([void updates(FollowUpRescheduleRequestBuilder b)]) = _$FollowUpRescheduleRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(FollowUpRescheduleRequestBuilder b) => b
      ..confirmPastDue = false;

  @BuiltValueSerializer(custom: true)
  static Serializer<FollowUpRescheduleRequest> get serializer => _$FollowUpRescheduleRequestSerializer();
}

class _$FollowUpRescheduleRequestSerializer implements PrimitiveSerializer<FollowUpRescheduleRequest> {
  @override
  final Iterable<Type> types = const [FollowUpRescheduleRequest, _$FollowUpRescheduleRequest];

  @override
  final String wireName = r'FollowUpRescheduleRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    FollowUpRescheduleRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'dueAt';
    yield serializers.serialize(
      object.dueAt,
      specifiedType: const FullType(DateTime),
    );
    if (object.reason != null) {
      yield r'reason';
      yield serializers.serialize(
        object.reason,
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
    FollowUpRescheduleRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required FollowUpRescheduleRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'dueAt':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(DateTime),
          ) as DateTime;
          result.dueAt = valueDes;
          break;
        case r'reason':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.reason = valueDes;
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
  FollowUpRescheduleRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = FollowUpRescheduleRequestBuilder();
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


