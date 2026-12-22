//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:crm_api/src/model/lead_priority.dart';
import 'package:crm_api/src/model/lead_purpose.dart';
import 'package:built_collection/built_collection.dart';
import 'package:crm_api/src/model/consent_status.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'lead_create_request.g.dart';

/// LeadCreateRequest
///
/// Properties:
/// * [name] 
/// * [phone] - Any format; server normalises to E.164 and keeps the raw text
/// * [alternatePhone] 
/// * [email] 
/// * [location] 
/// * [propertyTypeId] 
/// * [budgetMin] 
/// * [budgetMax] 
/// * [priority] 
/// * [notes] 
/// * [requirementBhk] 
/// * [requirementArea] 
/// * [purpose] 
/// * [possessionTimeline] 
/// * [tagIds] 
/// * [consentStatus] 
/// * [doNotContact] 
/// * [sourceId] 
/// * [stageId] - Defaults to the first OPEN stage; WON/LOST stages are not allowed on create
/// * [assignedUserId] - Admin/Manager only; ignored for agents (assigned to self)
@BuiltValue()
abstract class LeadCreateRequest implements Built<LeadCreateRequest, LeadCreateRequestBuilder> {
  @BuiltValueField(wireName: r'name')
  String get name;

  /// Any format; server normalises to E.164 and keeps the raw text
  @BuiltValueField(wireName: r'phone')
  String get phone;

  @BuiltValueField(wireName: r'alternatePhone')
  String? get alternatePhone;

  @BuiltValueField(wireName: r'email')
  String? get email;

  @BuiltValueField(wireName: r'location')
  String? get location;

  @BuiltValueField(wireName: r'propertyTypeId')
  String? get propertyTypeId;

  @BuiltValueField(wireName: r'budgetMin')
  num? get budgetMin;

  @BuiltValueField(wireName: r'budgetMax')
  num? get budgetMax;

  @BuiltValueField(wireName: r'priority')
  LeadPriority? get priority;
  // enum priorityEnum {  LOW,  MEDIUM,  HIGH,  URGENT,  };

  @BuiltValueField(wireName: r'notes')
  String? get notes;

  @BuiltValueField(wireName: r'requirementBhk')
  String? get requirementBhk;

  @BuiltValueField(wireName: r'requirementArea')
  num? get requirementArea;

  @BuiltValueField(wireName: r'purpose')
  LeadPurpose? get purpose;
  // enum purposeEnum {  BUY,  RENT,  INVEST,  };

  @BuiltValueField(wireName: r'possessionTimeline')
  String? get possessionTimeline;

  @BuiltValueField(wireName: r'tagIds')
  BuiltList<String>? get tagIds;

  @BuiltValueField(wireName: r'consentStatus')
  ConsentStatus? get consentStatus;
  // enum consentStatusEnum {  UNKNOWN,  CONSENTED,  REFUSED,  WITHDRAWN,  };

  @BuiltValueField(wireName: r'doNotContact')
  bool? get doNotContact;

  @BuiltValueField(wireName: r'sourceId')
  String get sourceId;

  /// Defaults to the first OPEN stage; WON/LOST stages are not allowed on create
  @BuiltValueField(wireName: r'stageId')
  String? get stageId;

  /// Admin/Manager only; ignored for agents (assigned to self)
  @BuiltValueField(wireName: r'assignedUserId')
  String? get assignedUserId;

  LeadCreateRequest._();

  factory LeadCreateRequest([void updates(LeadCreateRequestBuilder b)]) = _$LeadCreateRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(LeadCreateRequestBuilder b) => b
      ..doNotContact = false;

  @BuiltValueSerializer(custom: true)
  static Serializer<LeadCreateRequest> get serializer => _$LeadCreateRequestSerializer();
}

class _$LeadCreateRequestSerializer implements PrimitiveSerializer<LeadCreateRequest> {
  @override
  final Iterable<Type> types = const [LeadCreateRequest, _$LeadCreateRequest];

  @override
  final String wireName = r'LeadCreateRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    LeadCreateRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'name';
    yield serializers.serialize(
      object.name,
      specifiedType: const FullType(String),
    );
    yield r'phone';
    yield serializers.serialize(
      object.phone,
      specifiedType: const FullType(String),
    );
    if (object.alternatePhone != null) {
      yield r'alternatePhone';
      yield serializers.serialize(
        object.alternatePhone,
        specifiedType: const FullType(String),
      );
    }
    if (object.email != null) {
      yield r'email';
      yield serializers.serialize(
        object.email,
        specifiedType: const FullType(String),
      );
    }
    if (object.location != null) {
      yield r'location';
      yield serializers.serialize(
        object.location,
        specifiedType: const FullType(String),
      );
    }
    if (object.propertyTypeId != null) {
      yield r'propertyTypeId';
      yield serializers.serialize(
        object.propertyTypeId,
        specifiedType: const FullType(String),
      );
    }
    if (object.budgetMin != null) {
      yield r'budgetMin';
      yield serializers.serialize(
        object.budgetMin,
        specifiedType: const FullType(num),
      );
    }
    if (object.budgetMax != null) {
      yield r'budgetMax';
      yield serializers.serialize(
        object.budgetMax,
        specifiedType: const FullType(num),
      );
    }
    if (object.priority != null) {
      yield r'priority';
      yield serializers.serialize(
        object.priority,
        specifiedType: const FullType(LeadPriority),
      );
    }
    if (object.notes != null) {
      yield r'notes';
      yield serializers.serialize(
        object.notes,
        specifiedType: const FullType(String),
      );
    }
    if (object.requirementBhk != null) {
      yield r'requirementBhk';
      yield serializers.serialize(
        object.requirementBhk,
        specifiedType: const FullType(String),
      );
    }
    if (object.requirementArea != null) {
      yield r'requirementArea';
      yield serializers.serialize(
        object.requirementArea,
        specifiedType: const FullType(num),
      );
    }
    if (object.purpose != null) {
      yield r'purpose';
      yield serializers.serialize(
        object.purpose,
        specifiedType: const FullType(LeadPurpose),
      );
    }
    if (object.possessionTimeline != null) {
      yield r'possessionTimeline';
      yield serializers.serialize(
        object.possessionTimeline,
        specifiedType: const FullType(String),
      );
    }
    if (object.tagIds != null) {
      yield r'tagIds';
      yield serializers.serialize(
        object.tagIds,
        specifiedType: const FullType(BuiltList, [FullType(String)]),
      );
    }
    if (object.consentStatus != null) {
      yield r'consentStatus';
      yield serializers.serialize(
        object.consentStatus,
        specifiedType: const FullType(ConsentStatus),
      );
    }
    if (object.doNotContact != null) {
      yield r'doNotContact';
      yield serializers.serialize(
        object.doNotContact,
        specifiedType: const FullType(bool),
      );
    }
    yield r'sourceId';
    yield serializers.serialize(
      object.sourceId,
      specifiedType: const FullType(String),
    );
    if (object.stageId != null) {
      yield r'stageId';
      yield serializers.serialize(
        object.stageId,
        specifiedType: const FullType(String),
      );
    }
    if (object.assignedUserId != null) {
      yield r'assignedUserId';
      yield serializers.serialize(
        object.assignedUserId,
        specifiedType: const FullType(String),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    LeadCreateRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required LeadCreateRequestBuilder result,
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
        case r'phone':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.phone = valueDes;
          break;
        case r'alternatePhone':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.alternatePhone = valueDes;
          break;
        case r'email':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.email = valueDes;
          break;
        case r'location':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.location = valueDes;
          break;
        case r'propertyTypeId':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.propertyTypeId = valueDes;
          break;
        case r'budgetMin':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(num),
          ) as num?;
          if (valueDes == null) continue;
          result.budgetMin = valueDes;
          break;
        case r'budgetMax':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(num),
          ) as num?;
          if (valueDes == null) continue;
          result.budgetMax = valueDes;
          break;
        case r'priority':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(LeadPriority),
          ) as LeadPriority?;
          if (valueDes == null) continue;
          result.priority = valueDes;
          break;
        case r'notes':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.notes = valueDes;
          break;
        case r'requirementBhk':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.requirementBhk = valueDes;
          break;
        case r'requirementArea':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(num),
          ) as num?;
          if (valueDes == null) continue;
          result.requirementArea = valueDes;
          break;
        case r'purpose':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(LeadPurpose),
          ) as LeadPurpose?;
          if (valueDes == null) continue;
          result.purpose = valueDes;
          break;
        case r'possessionTimeline':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.possessionTimeline = valueDes;
          break;
        case r'tagIds':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(BuiltList, [FullType(String)]),
          ) as BuiltList<String>?;
          if (valueDes == null) continue;
          result.tagIds.replace(valueDes);
          break;
        case r'consentStatus':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(ConsentStatus),
          ) as ConsentStatus?;
          if (valueDes == null) continue;
          result.consentStatus = valueDes;
          break;
        case r'doNotContact':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(bool),
          ) as bool?;
          if (valueDes == null) continue;
          result.doNotContact = valueDes;
          break;
        case r'sourceId':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.sourceId = valueDes;
          break;
        case r'stageId':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.stageId = valueDes;
          break;
        case r'assignedUserId':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.assignedUserId = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  LeadCreateRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = LeadCreateRequestBuilder();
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


