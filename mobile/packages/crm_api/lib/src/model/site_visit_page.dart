//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:crm_api/src/model/site_visit_response.dart';
import 'package:crm_api/src/model/page_meta.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'site_visit_page.g.dart';

/// SiteVisitPage
///
/// Properties:
/// * [items] 
/// * [page] 
@BuiltValue()
abstract class SiteVisitPage implements Built<SiteVisitPage, SiteVisitPageBuilder> {
  @BuiltValueField(wireName: r'items')
  BuiltList<SiteVisitResponse> get items;

  @BuiltValueField(wireName: r'page')
  PageMeta get page;

  SiteVisitPage._();

  factory SiteVisitPage([void updates(SiteVisitPageBuilder b)]) = _$SiteVisitPage;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(SiteVisitPageBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<SiteVisitPage> get serializer => _$SiteVisitPageSerializer();
}

class _$SiteVisitPageSerializer implements PrimitiveSerializer<SiteVisitPage> {
  @override
  final Iterable<Type> types = const [SiteVisitPage, _$SiteVisitPage];

  @override
  final String wireName = r'SiteVisitPage';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    SiteVisitPage object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'items';
    yield serializers.serialize(
      object.items,
      specifiedType: const FullType(BuiltList, [FullType(SiteVisitResponse)]),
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
    SiteVisitPage object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required SiteVisitPageBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'items':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(SiteVisitResponse)]),
          ) as BuiltList<SiteVisitResponse>;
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
  SiteVisitPage deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = SiteVisitPageBuilder();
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


