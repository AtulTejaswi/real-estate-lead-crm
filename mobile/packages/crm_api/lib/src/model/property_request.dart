//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:crm_api/src/model/property_status.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'property_request.g.dart';

/// PropertyRequest
///
/// Properties:
/// * [name] 
/// * [propertyTypeId] 
/// * [location] 
/// * [priceMin] 
/// * [priceMax] 
/// * [currency] 
/// * [status] 
/// * [reraRegistrationNumber] 
/// * [notes] 
@BuiltValue()
abstract class PropertyRequest implements Built<PropertyRequest, PropertyRequestBuilder> {
  @BuiltValueField(wireName: r'name')
  String get name;

  @BuiltValueField(wireName: r'propertyTypeId')
  String? get propertyTypeId;

  @BuiltValueField(wireName: r'location')
  String? get location;

  @BuiltValueField(wireName: r'priceMin')
  num? get priceMin;

  @BuiltValueField(wireName: r'priceMax')
  num? get priceMax;

  @BuiltValueField(wireName: r'currency')
  String? get currency;

  @BuiltValueField(wireName: r'status')
  PropertyStatus? get status;
  // enum statusEnum {  PLANNED,  UNDER_CONSTRUCTION,  READY,  SOLD_OUT,  INACTIVE,  };

  @BuiltValueField(wireName: r'reraRegistrationNumber')
  String? get reraRegistrationNumber;

  @BuiltValueField(wireName: r'notes')
  String? get notes;

  PropertyRequest._();

  factory PropertyRequest([void updates(PropertyRequestBuilder b)]) = _$PropertyRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(PropertyRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<PropertyRequest> get serializer => _$PropertyRequestSerializer();
}

class _$PropertyRequestSerializer implements PrimitiveSerializer<PropertyRequest> {
  @override
  final Iterable<Type> types = const [PropertyRequest, _$PropertyRequest];

  @override
  final String wireName = r'PropertyRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    PropertyRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'name';
    yield serializers.serialize(
      object.name,
      specifiedType: const FullType(String),
    );
    if (object.propertyTypeId != null) {
      yield r'propertyTypeId';
      yield serializers.serialize(
        object.propertyTypeId,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.location != null) {
      yield r'location';
      yield serializers.serialize(
        object.location,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.priceMin != null) {
      yield r'priceMin';
      yield serializers.serialize(
        object.priceMin,
        specifiedType: const FullType.nullable(num),
      );
    }
    if (object.priceMax != null) {
      yield r'priceMax';
      yield serializers.serialize(
        object.priceMax,
        specifiedType: const FullType.nullable(num),
      );
    }
    if (object.currency != null) {
      yield r'currency';
      yield serializers.serialize(
        object.currency,
        specifiedType: const FullType(String),
      );
    }
    if (object.status != null) {
      yield r'status';
      yield serializers.serialize(
        object.status,
        specifiedType: const FullType(PropertyStatus),
      );
    }
    if (object.reraRegistrationNumber != null) {
      yield r'reraRegistrationNumber';
      yield serializers.serialize(
        object.reraRegistrationNumber,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.notes != null) {
      yield r'notes';
      yield serializers.serialize(
        object.notes,
        specifiedType: const FullType.nullable(String),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    PropertyRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required PropertyRequestBuilder result,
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
        case r'propertyTypeId':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.propertyTypeId = valueDes;
          break;
        case r'location':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.location = valueDes;
          break;
        case r'priceMin':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(num),
          ) as num?;
          if (valueDes == null) continue;
          result.priceMin = valueDes;
          break;
        case r'priceMax':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(num),
          ) as num?;
          if (valueDes == null) continue;
          result.priceMax = valueDes;
          break;
        case r'currency':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.currency = valueDes;
          break;
        case r'status':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(PropertyStatus),
          ) as PropertyStatus?;
          if (valueDes == null) continue;
          result.status = valueDes;
          break;
        case r'reraRegistrationNumber':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.reraRegistrationNumber = valueDes;
          break;
        case r'notes':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.notes = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  PropertyRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = PropertyRequestBuilder();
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


