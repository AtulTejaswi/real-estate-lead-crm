//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:crm_api/src/model/property_response.dart';
import 'package:built_collection/built_collection.dart';
import 'package:crm_api/src/model/page_meta.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'property_page.g.dart';

/// PropertyPage
///
/// Properties:
/// * [items] 
/// * [page] 
@BuiltValue()
abstract class PropertyPage implements Built<PropertyPage, PropertyPageBuilder> {
  @BuiltValueField(wireName: r'items')
  BuiltList<PropertyResponse> get items;

  @BuiltValueField(wireName: r'page')
  PageMeta get page;

  PropertyPage._();

  factory PropertyPage([void updates(PropertyPageBuilder b)]) = _$PropertyPage;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(PropertyPageBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<PropertyPage> get serializer => _$PropertyPageSerializer();
}

class _$PropertyPageSerializer implements PrimitiveSerializer<PropertyPage> {
  @override
  final Iterable<Type> types = const [PropertyPage, _$PropertyPage];

  @override
  final String wireName = r'PropertyPage';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    PropertyPage object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'items';
    yield serializers.serialize(
      object.items,
      specifiedType: const FullType(BuiltList, [FullType(PropertyResponse)]),
    );
    yield r'page';
    yield serializers.serialize(
      object.page,
      specifiedType: const FullType(PageMeta),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    PropertyPage object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required PropertyPageBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'items':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(PropertyResponse)]),
          ) as BuiltList<PropertyResponse>;
          result.items.replace(valueDes);
          break;
        case r'page':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(PageMeta),
          ) as PageMeta;
          result.page.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  PropertyPage deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = PropertyPageBuilder();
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


