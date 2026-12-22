//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:crm_api/src/model/lead_list_item.dart';
import 'package:built_collection/built_collection.dart';
import 'package:crm_api/src/model/page_meta.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'lead_page.g.dart';

/// LeadPage
///
/// Properties:
/// * [items] 
/// * [page] 
@BuiltValue()
abstract class LeadPage implements Built<LeadPage, LeadPageBuilder> {
  @BuiltValueField(wireName: r'items')
  BuiltList<LeadListItem> get items;

  @BuiltValueField(wireName: r'page')
  PageMeta get page;

  LeadPage._();

  factory LeadPage([void updates(LeadPageBuilder b)]) = _$LeadPage;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(LeadPageBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<LeadPage> get serializer => _$LeadPageSerializer();
}

class _$LeadPageSerializer implements PrimitiveSerializer<LeadPage> {
  @override
  final Iterable<Type> types = const [LeadPage, _$LeadPage];

  @override
  final String wireName = r'LeadPage';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    LeadPage object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'items';
    yield serializers.serialize(
      object.items,
      specifiedType: const FullType(BuiltList, [FullType(LeadListItem)]),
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
    LeadPage object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required LeadPageBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'items':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(LeadListItem)]),
          ) as BuiltList<LeadListItem>;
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
  LeadPage deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = LeadPageBuilder();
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


