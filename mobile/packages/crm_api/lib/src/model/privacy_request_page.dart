//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:crm_api/src/model/page_meta.dart';
import 'package:crm_api/src/model/privacy_request_response.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'privacy_request_page.g.dart';

/// PrivacyRequestPage
///
/// Properties:
/// * [items] 
/// * [page] 
@BuiltValue()
abstract class PrivacyRequestPage implements Built<PrivacyRequestPage, PrivacyRequestPageBuilder> {
  @BuiltValueField(wireName: r'items')
  BuiltList<PrivacyRequestResponse> get items;

  @BuiltValueField(wireName: r'page')
  PageMeta get page;

  PrivacyRequestPage._();

  factory PrivacyRequestPage([void updates(PrivacyRequestPageBuilder b)]) = _$PrivacyRequestPage;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(PrivacyRequestPageBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<PrivacyRequestPage> get serializer => _$PrivacyRequestPageSerializer();
}

class _$PrivacyRequestPageSerializer implements PrimitiveSerializer<PrivacyRequestPage> {
  @override
  final Iterable<Type> types = const [PrivacyRequestPage, _$PrivacyRequestPage];

  @override
  final String wireName = r'PrivacyRequestPage';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    PrivacyRequestPage object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'items';
    yield serializers.serialize(
      object.items,
      specifiedType: const FullType(BuiltList, [FullType(PrivacyRequestResponse)]),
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
    PrivacyRequestPage object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required PrivacyRequestPageBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'items':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(PrivacyRequestResponse)]),
          ) as BuiltList<PrivacyRequestResponse>;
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
  PrivacyRequestPage deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = PrivacyRequestPageBuilder();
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


