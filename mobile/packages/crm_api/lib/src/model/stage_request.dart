//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:crm_api/src/model/stage_category.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'stage_request.g.dart';

/// StageRequest
///
/// Properties:
/// * [name] 
/// * [category] 
/// * [active] 
/// * [requiresLostReason] 
@BuiltValue()
abstract class StageRequest implements Built<StageRequest, StageRequestBuilder> {
  @BuiltValueField(wireName: r'name')
  String get name;

  @BuiltValueField(wireName: r'category')
  StageCategory get category;
  // enum categoryEnum {  OPEN,  WON,  LOST,  };

  @BuiltValueField(wireName: r'active')
  bool? get active;

  @BuiltValueField(wireName: r'requiresLostReason')
  bool? get requiresLostReason;

  StageRequest._();

  factory StageRequest([void updates(StageRequestBuilder b)]) = _$StageRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(StageRequestBuilder b) => b
      ..active = true
      ..requiresLostReason = false;

  @BuiltValueSerializer(custom: true)
  static Serializer<StageRequest> get serializer => _$StageRequestSerializer();
}

class _$StageRequestSerializer implements PrimitiveSerializer<StageRequest> {
  @override
  final Iterable<Type> types = const [StageRequest, _$StageRequest];

  @override
  final String wireName = r'StageRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    StageRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'name';
    yield serializers.serialize(
      object.name,
      specifiedType: const FullType(String),
    );
    yield r'category';
    yield serializers.serialize(
      object.category,
      specifiedType: const FullType(StageCategory),
    );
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
  }

  @override
  Object serialize(
    Serializers serializers,
    StageRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required StageRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'name':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.name = valueDes;
          break;
        case r'category':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(StageCategory),
          ) as StageCategory;
          result.category = valueDes;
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
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  StageRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = StageRequestBuilder();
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


