//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'lead_properties_put_request.g.dart';

/// LeadPropertiesPutRequest
///
/// Properties:
/// * [propertyIds] 
@BuiltValue()
abstract class LeadPropertiesPutRequest implements Built<LeadPropertiesPutRequest, LeadPropertiesPutRequestBuilder> {
  @BuiltValueField(wireName: r'propertyIds')
  BuiltSet<String> get propertyIds;

  LeadPropertiesPutRequest._();

  factory LeadPropertiesPutRequest([void updates(LeadPropertiesPutRequestBuilder b)]) = _$LeadPropertiesPutRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(LeadPropertiesPutRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<LeadPropertiesPutRequest> get serializer => _$LeadPropertiesPutRequestSerializer();
}

class _$LeadPropertiesPutRequestSerializer implements PrimitiveSerializer<LeadPropertiesPutRequest> {
  @override
  final Iterable<Type> types = const [LeadPropertiesPutRequest, _$LeadPropertiesPutRequest];

  @override
  final String wireName = r'LeadPropertiesPutRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    LeadPropertiesPutRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'propertyIds';
    yield serializers.serialize(
      object.propertyIds,
      specifiedType: const FullType(BuiltSet, [FullType(String)]),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    LeadPropertiesPutRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required LeadPropertiesPutRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'propertyIds':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltSet, [FullType(String)]),
          ) as BuiltSet<String>;
          result.propertyIds.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  LeadPropertiesPutRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = LeadPropertiesPutRequestBuilder();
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


