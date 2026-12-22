//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:crm_api/src/model/page_meta.dart';
import 'package:crm_api/src/model/follow_up_response.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'follow_up_page.g.dart';

/// FollowUpPage
///
/// Properties:
/// * [items] 
/// * [page] 
@BuiltValue()
abstract class FollowUpPage implements Built<FollowUpPage, FollowUpPageBuilder> {
  @BuiltValueField(wireName: r'items')
  BuiltList<FollowUpResponse> get items;

  @BuiltValueField(wireName: r'page')
  PageMeta get page;

  FollowUpPage._();

  factory FollowUpPage([void updates(FollowUpPageBuilder b)]) = _$FollowUpPage;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(FollowUpPageBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<FollowUpPage> get serializer => _$FollowUpPageSerializer();
}

class _$FollowUpPageSerializer implements PrimitiveSerializer<FollowUpPage> {
  @override
  final Iterable<Type> types = const [FollowUpPage, _$FollowUpPage];

  @override
  final String wireName = r'FollowUpPage';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    FollowUpPage object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'items';
    yield serializers.serialize(
      object.items,
      specifiedType: const FullType(BuiltList, [FullType(FollowUpResponse)]),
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
    FollowUpPage object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required FollowUpPageBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'items':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(FollowUpResponse)]),
          ) as BuiltList<FollowUpResponse>;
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
  FollowUpPage deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = FollowUpPageBuilder();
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


