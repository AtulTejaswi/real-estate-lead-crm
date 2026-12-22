//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'site_visit_create_request.g.dart';

/// SiteVisitCreateRequest
///
/// Properties:
/// * [leadId] 
/// * [propertyId] 
/// * [agentId] 
/// * [scheduledAt] 
/// * [location] 
/// * [notes] 
/// * [confirmOverlap] 
@BuiltValue()
abstract class SiteVisitCreateRequest implements Built<SiteVisitCreateRequest, SiteVisitCreateRequestBuilder> {
  @BuiltValueField(wireName: r'leadId')
  String get leadId;

  @BuiltValueField(wireName: r'propertyId')
  String? get propertyId;

  @BuiltValueField(wireName: r'agentId')
  String get agentId;

  @BuiltValueField(wireName: r'scheduledAt')
  DateTime get scheduledAt;

  @BuiltValueField(wireName: r'location')
  String get location;

  @BuiltValueField(wireName: r'notes')
  String? get notes;

  @BuiltValueField(wireName: r'confirmOverlap')
  bool? get confirmOverlap;

  SiteVisitCreateRequest._();

  factory SiteVisitCreateRequest([void updates(SiteVisitCreateRequestBuilder b)]) = _$SiteVisitCreateRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(SiteVisitCreateRequestBuilder b) => b
      ..confirmOverlap = false;

  @BuiltValueSerializer(custom: true)
  static Serializer<SiteVisitCreateRequest> get serializer => _$SiteVisitCreateRequestSerializer();
}

class _$SiteVisitCreateRequestSerializer implements PrimitiveSerializer<SiteVisitCreateRequest> {
  @override
  final Iterable<Type> types = const [SiteVisitCreateRequest, _$SiteVisitCreateRequest];

  @override
  final String wireName = r'SiteVisitCreateRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    SiteVisitCreateRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'leadId';
    yield serializers.serialize(
      object.leadId,
      specifiedType: const FullType(String),
    );
    if (object.propertyId != null) {
      yield r'propertyId';
      yield serializers.serialize(
        object.propertyId,
        specifiedType: const FullType.nullable(String),
      );
    }
    yield r'agentId';
    yield serializers.serialize(
      object.agentId,
      specifiedType: const FullType(String),
    );
    yield r'scheduledAt';
    yield serializers.serialize(
      object.scheduledAt,
      specifiedType: const FullType(DateTime),
    );
    yield r'location';
    yield serializers.serialize(
      object.location,
      specifiedType: const FullType(String),
    );
    if (object.notes != null) {
      yield r'notes';
      yield serializers.serialize(
        object.notes,
        specifiedType: const FullType(String),
      );
    }
    if (object.confirmOverlap != null) {
      yield r'confirmOverlap';
      yield serializers.serialize(
        object.confirmOverlap,
        specifiedType: const FullType(bool),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    SiteVisitCreateRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required SiteVisitCreateRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'leadId':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.leadId = valueDes;
          break;
        case r'propertyId':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.propertyId = valueDes;
          break;
        case r'agentId':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.agentId = valueDes;
          break;
        case r'scheduledAt':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(DateTime),
          ) as DateTime;
          result.scheduledAt = valueDes;
          break;
        case r'location':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.location = valueDes;
          break;
        case r'notes':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.notes = valueDes;
          break;
        case r'confirmOverlap':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(bool),
          ) as bool?;
          if (valueDes == null) continue;
          result.confirmOverlap = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  SiteVisitCreateRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = SiteVisitCreateRequestBuilder();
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


