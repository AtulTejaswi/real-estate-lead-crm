//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'site_visit_response_property.g.dart';

/// SiteVisitResponseProperty
///
/// Properties:
/// * [id] 
/// * [name] 
@BuiltValue()
abstract class SiteVisitResponseProperty implements Built<SiteVisitResponseProperty, SiteVisitResponsePropertyBuilder> {
  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'name')
  String get name;

  SiteVisitResponseProperty._();

  factory SiteVisitResponseProperty([void updates(SiteVisitResponsePropertyBuilder b)]) = _$SiteVisitResponseProperty;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(SiteVisitResponsePropertyBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<SiteVisitResponseProperty> get serializer => _$SiteVisitResponsePropertySerializer();
}

class _$SiteVisitResponsePropertySerializer implements PrimitiveSerializer<SiteVisitResponseProperty> {
  @override
  final Iterable<Type> types = const [SiteVisitResponseProperty, _$SiteVisitResponseProperty];

  @override
  final String wireName = r'SiteVisitResponseProperty';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    SiteVisitResponseProperty object, {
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
  }

  @override
  Object serialize(
    Serializers serializers,
    SiteVisitResponseProperty object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required SiteVisitResponsePropertyBuilder result,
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
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  SiteVisitResponseProperty deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = SiteVisitResponsePropertyBuilder();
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


