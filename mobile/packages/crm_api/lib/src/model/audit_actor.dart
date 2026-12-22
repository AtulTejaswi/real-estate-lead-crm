//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'audit_actor.g.dart';

/// AuditActor
///
/// Properties:
/// * [id] 
/// * [name] 
/// * [type] 
@BuiltValue()
abstract class AuditActor implements Built<AuditActor, AuditActorBuilder> {
  @BuiltValueField(wireName: r'id')
  String? get id;

  @BuiltValueField(wireName: r'name')
  String? get name;

  @BuiltValueField(wireName: r'type')
  AuditActorTypeEnum? get type;
  // enum typeEnum {  USER,  PLATFORM,  SYSTEM,  };

  AuditActor._();

  factory AuditActor([void updates(AuditActorBuilder b)]) = _$AuditActor;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AuditActorBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AuditActor> get serializer => _$AuditActorSerializer();
}

class _$AuditActorSerializer implements PrimitiveSerializer<AuditActor> {
  @override
  final Iterable<Type> types = const [AuditActor, _$AuditActor];

  @override
  final String wireName = r'AuditActor';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AuditActor object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.id != null) {
      yield r'id';
      yield serializers.serialize(
        object.id,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.name != null) {
      yield r'name';
      yield serializers.serialize(
        object.name,
        specifiedType: const FullType(String),
      );
    }
    if (object.type != null) {
      yield r'type';
      yield serializers.serialize(
        object.type,
        specifiedType: const FullType(AuditActorTypeEnum),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    AuditActor object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AuditActorBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.id = valueDes;
          break;
        case r'name':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.name = valueDes;
          break;
        case r'type':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(AuditActorTypeEnum),
          ) as AuditActorTypeEnum?;
          if (valueDes == null) continue;
          result.type = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  AuditActor deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AuditActorBuilder();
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


class AuditActorTypeEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'USER')
  static const AuditActorTypeEnum USER = _$auditActorTypeEnum_USER;
  @BuiltValueEnumConst(wireName: r'PLATFORM')
  static const AuditActorTypeEnum PLATFORM = _$auditActorTypeEnum_PLATFORM;
  @BuiltValueEnumConst(wireName: r'SYSTEM')
  static const AuditActorTypeEnum SYSTEM = _$auditActorTypeEnum_SYSTEM;

  static Serializer<AuditActorTypeEnum> get serializer => _$auditActorTypeEnumSerializer;

  const AuditActorTypeEnum._(String name): super(name);

  static BuiltSet<AuditActorTypeEnum> get values => _$auditActorTypeEnumValues;
  static AuditActorTypeEnum valueOf(String name) => _$auditActorTypeEnumValueOf(name);
}

