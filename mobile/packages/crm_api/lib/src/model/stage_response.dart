//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:crm_api/src/model/stage_category.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'stage_response.g.dart';

/// StageResponse
///
/// Properties:
/// * [id] 
/// * [name] 
/// * [category] 
/// * [sortOrder] 
/// * [active] 
/// * [requiresLostReason] 
/// * [leadCount] 
@BuiltValue()
abstract class StageResponse implements Built<StageResponse, StageResponseBuilder> {
  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'name')
  String get name;

  @BuiltValueField(wireName: r'category')
  StageCategory get category;
  // enum categoryEnum {  OPEN,  WON,  LOST,  };

  @BuiltValueField(wireName: r'sortOrder')
  int get sortOrder;

  @BuiltValueField(wireName: r'active')
  bool get active;

  @BuiltValueField(wireName: r'requiresLostReason')
  bool get requiresLostReason;

  @BuiltValueField(wireName: r'leadCount')
  int get leadCount;

  StageResponse._();

  factory StageResponse([void updates(StageResponseBuilder b)]) = _$StageResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(StageResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<StageResponse> get serializer => _$StageResponseSerializer();
}

class _$StageResponseSerializer implements PrimitiveSerializer<StageResponse> {
  @override
  final Iterable<Type> types = const [StageResponse, _$StageResponse];

  @override
  final String wireName = r'StageResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    StageResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'id';
    yield serializers.serialize(
      object.id,
      specifiedType: const FullType(String),
    );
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
    yield r'sortOrder';
    yield serializers.serialize(
      object.sortOrder,
      specifiedType: const FullType(int),
    );
    yield r'active';
    yield serializers.serialize(
      object.active,
      specifiedType: const FullType(bool),
    );
    yield r'requiresLostReason';
    yield serializers.serialize(
      object.requiresLostReason,
      specifiedType: const FullType(bool),
    );
    yield r'leadCount';
    yield serializers.serialize(
      object.leadCount,
      specifiedType: const FullType(int),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    StageResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required StageResponseBuilder result,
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
        case r'sortOrder':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.sortOrder = valueDes;
          break;
        case r'active':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.active = valueDes;
          break;
        case r'requiresLostReason':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.requiresLostReason = valueDes;
          break;
        case r'leadCount':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.leadCount = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  StageResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = StageResponseBuilder();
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


