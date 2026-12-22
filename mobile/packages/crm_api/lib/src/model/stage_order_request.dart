//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'stage_order_request.g.dart';

/// StageOrderRequest
///
/// Properties:
/// * [stageIds] - All stage ids of the organisation in the new order
@BuiltValue()
abstract class StageOrderRequest implements Built<StageOrderRequest, StageOrderRequestBuilder> {
  /// All stage ids of the organisation in the new order
  @BuiltValueField(wireName: r'stageIds')
  BuiltList<String> get stageIds;

  StageOrderRequest._();

  factory StageOrderRequest([void updates(StageOrderRequestBuilder b)]) = _$StageOrderRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(StageOrderRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<StageOrderRequest> get serializer => _$StageOrderRequestSerializer();
}

class _$StageOrderRequestSerializer implements PrimitiveSerializer<StageOrderRequest> {
  @override
  final Iterable<Type> types = const [StageOrderRequest, _$StageOrderRequest];

  @override
  final String wireName = r'StageOrderRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    StageOrderRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'stageIds';
    yield serializers.serialize(
      object.stageIds,
      specifiedType: const FullType(BuiltList, [FullType(String)]),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    StageOrderRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required StageOrderRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'stageIds':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(String)]),
          ) as BuiltList<String>;
          result.stageIds.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  StageOrderRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = StageOrderRequestBuilder();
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


