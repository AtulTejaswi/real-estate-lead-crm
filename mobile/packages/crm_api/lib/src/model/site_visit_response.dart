//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:crm_api/src/model/site_visit_response_property.dart';
import 'package:crm_api/src/model/user_ref.dart';
import 'package:crm_api/src/model/lead_ref.dart';
import 'package:crm_api/src/model/visit_status.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'site_visit_response.g.dart';

/// SiteVisitResponse
///
/// Properties:
/// * [id] 
/// * [lead] 
/// * [property] 
/// * [agent] 
/// * [scheduledAt] 
/// * [location] 
/// * [status] 
/// * [notes] 
/// * [feedback] 
/// * [outcomeAt] 
/// * [createdAt] 
/// * [updatedAt] 
/// * [version] 
@BuiltValue()
abstract class SiteVisitResponse implements Built<SiteVisitResponse, SiteVisitResponseBuilder> {
  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'lead')
  LeadRef get lead;

  @BuiltValueField(wireName: r'property')
  SiteVisitResponseProperty? get property;

  @BuiltValueField(wireName: r'agent')
  UserRef get agent;

  @BuiltValueField(wireName: r'scheduledAt')
  DateTime get scheduledAt;

  @BuiltValueField(wireName: r'location')
  String get location;

  @BuiltValueField(wireName: r'status')
  VisitStatus get status;
  // enum statusEnum {  SCHEDULED,  COMPLETED,  NO_SHOW,  CANCELLED,  RESCHEDULED,  };

  @BuiltValueField(wireName: r'notes')
  String? get notes;

  @BuiltValueField(wireName: r'feedback')
  String? get feedback;

  @BuiltValueField(wireName: r'outcomeAt')
  DateTime? get outcomeAt;

  @BuiltValueField(wireName: r'createdAt')
  DateTime get createdAt;

  @BuiltValueField(wireName: r'updatedAt')
  DateTime get updatedAt;

  @BuiltValueField(wireName: r'version')
  int get version;

  SiteVisitResponse._();

  factory SiteVisitResponse([void updates(SiteVisitResponseBuilder b)]) = _$SiteVisitResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(SiteVisitResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<SiteVisitResponse> get serializer => _$SiteVisitResponseSerializer();
}

class _$SiteVisitResponseSerializer implements PrimitiveSerializer<SiteVisitResponse> {
  @override
  final Iterable<Type> types = const [SiteVisitResponse, _$SiteVisitResponse];

  @override
  final String wireName = r'SiteVisitResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    SiteVisitResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'id';
    yield serializers.serialize(
      object.id,
      specifiedType: const FullType(String),
    );
    yield r'lead';
    yield serializers.serialize(
      object.lead,
      specifiedType: const FullType(LeadRef),
    );
    if (object.property != null) {
      yield r'property';
      yield serializers.serialize(
        object.property,
        specifiedType: const FullType.nullable(SiteVisitResponseProperty),
      );
    }
    yield r'agent';
    yield serializers.serialize(
      object.agent,
      specifiedType: const FullType(UserRef),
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
    yield r'status';
    yield serializers.serialize(
      object.status,
      specifiedType: const FullType(VisitStatus),
    );
    if (object.notes != null) {
      yield r'notes';
      yield serializers.serialize(
        object.notes,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.feedback != null) {
      yield r'feedback';
      yield serializers.serialize(
        object.feedback,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.outcomeAt != null) {
      yield r'outcomeAt';
      yield serializers.serialize(
        object.outcomeAt,
        specifiedType: const FullType.nullable(DateTime),
      );
    }
    yield r'createdAt';
    yield serializers.serialize(
      object.createdAt,
      specifiedType: const FullType(DateTime),
    );
    yield r'updatedAt';
    yield serializers.serialize(
      object.updatedAt,
      specifiedType: const FullType(DateTime),
    );
    yield r'version';
    yield serializers.serialize(
      object.version,
      specifiedType: const FullType(int),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    SiteVisitResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required SiteVisitResponseBuilder result,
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
        case r'lead':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(LeadRef),
          ) as LeadRef;
          result.lead.replace(valueDes);
          break;
        case r'property':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(SiteVisitResponseProperty),
          ) as SiteVisitResponseProperty?;
          if (valueDes == null) continue;
          result.property.replace(valueDes);
          break;
        case r'agent':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(UserRef),
          ) as UserRef;
          result.agent.replace(valueDes);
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
        case r'status':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(VisitStatus),
          ) as VisitStatus;
          result.status = valueDes;
          break;
        case r'notes':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.notes = valueDes;
          break;
        case r'feedback':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.feedback = valueDes;
          break;
        case r'outcomeAt':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(DateTime),
          ) as DateTime?;
          if (valueDes == null) continue;
          result.outcomeAt = valueDes;
          break;
        case r'createdAt':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(DateTime),
          ) as DateTime;
          result.createdAt = valueDes;
          break;
        case r'updatedAt':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(DateTime),
          ) as DateTime;
          result.updatedAt = valueDes;
          break;
        case r'version':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.version = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  SiteVisitResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = SiteVisitResponseBuilder();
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


