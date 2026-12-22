//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'stage_update_request.g.dart';

/// StageUpdateRequest
///
/// Properties:
/// * [name] 
/// * [active] 
/// * [requiresLostReason] 
/// * [moveLeadsToStageId] - Required when disabling a stage that holds leads or when changing category of a stage holding leads
@BuiltValue()
abstract class StageUpdateRequest implements Built<StageUpdateRequest, StageUpdateRequestBuilder> {
  @BuiltValueField(wireName: r'name')
  String? get name;

  @BuiltValueField(wireName: r'active')
  bool? get active;

  @BuiltValueField(wireName: r'requiresLostReason')
  bool? get requiresLostReason;

  /// Required when disabling a stage that holds leads or when changing category of a stage holding leads
  @BuiltValueField(wireName: r'moveLeadsToStageId')
  String? get moveLeadsToStageId;

  StageUpdateRequest._();

  factory StageUpdateRequest([void updates(StageUpdateRequestBuilder b)]) = _$StageUpdateRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(StageUpdateRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<StageUpdateRequest> get serializer => _$StageUpdateRequestSerializer();
}

class _$StageUpdateRequestSerializer implements PrimitiveSerializer<StageUpdateRequest> {
  @override
  final Iterable<Type> types = const [StageUpdateRequest, _$StageUpdateRequest];

  @override
  final String wireName = r'StageUpdateRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    StageUpdateRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.name != null) {
      yield r'name';
      yield serializers.serialize(
        object.name,
        specifiedType: const FullType(String),
      );
    }
    if (object.active != null) {
      yield r'active';
      yield serializers.serialize(
        object.active,
        specifiedType: const FullType(bool),
      );
    }
    if (object.requiresLostReason != null) {
      yield r'requiresLostReason';
      yield serializers.serialize(
        object.requiresLostReason,
        specifiedType: const FullType(bool),
      );
    }
    if (object.moveLeadsToStageId != null) {
      yield r'moveLeadsToStageId';
      yield serializers.serialize(
        object.moveLeadsToStageId,
        specifiedType: const FullType(String),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    StageUpdateRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required StageUpdateRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'name':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.name = valueDes;
          break;
        case r'active':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(bool),
          ) as bool?;
          if (valueDes == null) continue;
          result.active = valueDes;
          break;
        case r'requiresLostReason':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(bool),
          ) as bool?;
          if (valueDes == null) continue;
          result.requiresLostReason = valueDes;
          break;
        case r'moveLeadsToStageId':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.moveLeadsToStageId = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  StageUpdateRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = StageUpdateRequestBuilder();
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


