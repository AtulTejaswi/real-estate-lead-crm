//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'stage_change_request.g.dart';

/// StageChangeRequest
///
/// Properties:
/// * [stageId] 
/// * [reason] - Required to reopen a WON/LOST lead
/// * [lostReasonId] - Required when moving to LOST and the stage requires a reason
/// * [lostReasonNote] 
@BuiltValue()
abstract class StageChangeRequest implements Built<StageChangeRequest, StageChangeRequestBuilder> {
  @BuiltValueField(wireName: r'stageId')
  String get stageId;

  /// Required to reopen a WON/LOST lead
  @BuiltValueField(wireName: r'reason')
  String? get reason;

  /// Required when moving to LOST and the stage requires a reason
  @BuiltValueField(wireName: r'lostReasonId')
  String? get lostReasonId;

  @BuiltValueField(wireName: r'lostReasonNote')
  String? get lostReasonNote;

  StageChangeRequest._();

  factory StageChangeRequest([void updates(StageChangeRequestBuilder b)]) = _$StageChangeRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(StageChangeRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<StageChangeRequest> get serializer => _$StageChangeRequestSerializer();
}

class _$StageChangeRequestSerializer implements PrimitiveSerializer<StageChangeRequest> {
  @override
  final Iterable<Type> types = const [StageChangeRequest, _$StageChangeRequest];

  @override
  final String wireName = r'StageChangeRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    StageChangeRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'stageId';
    yield serializers.serialize(
      object.stageId,
      specifiedType: const FullType(String),
    );
    if (object.reason != null) {
      yield r'reason';
      yield serializers.serialize(
        object.reason,
        specifiedType: const FullType(String),
      );
    }
    if (object.lostReasonId != null) {
      yield r'lostReasonId';
      yield serializers.serialize(
        object.lostReasonId,
        specifiedType: const FullType(String),
      );
    }
    if (object.lostReasonNote != null) {
      yield r'lostReasonNote';
      yield serializers.serialize(
        object.lostReasonNote,
        specifiedType: const FullType(String),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    StageChangeRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required StageChangeRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'stageId':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.stageId = valueDes;
          break;
        case r'reason':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.reason = valueDes;
          break;
        case r'lostReasonId':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.lostReasonId = valueDes;
          break;
        case r'lostReasonNote':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.lostReasonNote = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  StageChangeRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = StageChangeRequestBuilder();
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


