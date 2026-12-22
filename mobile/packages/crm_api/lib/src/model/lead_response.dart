//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:crm_api/src/model/lead_priority.dart';
import 'package:crm_api/src/model/lead_purpose.dart';
import 'package:built_collection/built_collection.dart';
import 'package:crm_api/src/model/tag_ref.dart';
import 'package:crm_api/src/model/consent_status.dart';
import 'package:crm_api/src/model/stage_ref.dart';
import 'package:crm_api/src/model/user_ref.dart';
import 'package:crm_api/src/model/source_ref.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'lead_response.g.dart';

/// LeadResponse
///
/// Properties:
/// * [id] 
/// * [leadNumber] 
/// * [name] 
/// * [phone] - E.164
/// * [phoneRaw] 
/// * [alternatePhone] 
/// * [email] 
/// * [location] 
/// * [propertyTypeId] 
/// * [budgetMin] 
/// * [budgetMax] 
/// * [currency] 
/// * [source_] 
/// * [stage] 
/// * [assignedUser] 
/// * [priority] 
/// * [notes] 
/// * [requirementBhk] 
/// * [requirementArea] 
/// * [purpose] 
/// * [possessionTimeline] 
/// * [consentStatus] 
/// * [consentRecordedAt] 
/// * [doNotContact] 
/// * [lostReasonId] 
/// * [lostReasonNote] 
/// * [convertedAt] 
/// * [lostAt] 
/// * [nextFollowUpAt] 
/// * [archivedAt] 
/// * [tags] 
/// * [interestedPropertyIds] 
/// * [createdAt] 
/// * [updatedAt] 
/// * [version] 
@BuiltValue()
abstract class LeadResponse implements Built<LeadResponse, LeadResponseBuilder> {
  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'leadNumber')
  String get leadNumber;

  @BuiltValueField(wireName: r'name')
  String get name;

  /// E.164
  @BuiltValueField(wireName: r'phone')
  String get phone;

  @BuiltValueField(wireName: r'phoneRaw')
  String? get phoneRaw;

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

  @BuiltValueField(wireName: r'currency')
  String? get currency;

  @BuiltValueField(wireName: r'source')
  SourceRef? get source_;

  @BuiltValueField(wireName: r'stage')
  StageRef get stage;

  @BuiltValueField(wireName: r'assignedUser')
  UserRef? get assignedUser;

  @BuiltValueField(wireName: r'priority')
  LeadPriority get priority;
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

  @BuiltValueField(wireName: r'consentStatus')
  ConsentStatus get consentStatus;
  // enum consentStatusEnum {  UNKNOWN,  CONSENTED,  REFUSED,  WITHDRAWN,  };

  @BuiltValueField(wireName: r'consentRecordedAt')
  DateTime? get consentRecordedAt;

  @BuiltValueField(wireName: r'doNotContact')
  bool get doNotContact;

  @BuiltValueField(wireName: r'lostReasonId')
  String? get lostReasonId;

  @BuiltValueField(wireName: r'lostReasonNote')
  String? get lostReasonNote;

  @BuiltValueField(wireName: r'convertedAt')
  DateTime? get convertedAt;

  @BuiltValueField(wireName: r'lostAt')
  DateTime? get lostAt;

  @BuiltValueField(wireName: r'nextFollowUpAt')
  DateTime? get nextFollowUpAt;

  @BuiltValueField(wireName: r'archivedAt')
  DateTime? get archivedAt;

  @BuiltValueField(wireName: r'tags')
  BuiltList<TagRef> get tags;

  @BuiltValueField(wireName: r'interestedPropertyIds')
  BuiltList<String>? get interestedPropertyIds;

  @BuiltValueField(wireName: r'createdAt')
  DateTime get createdAt;

  @BuiltValueField(wireName: r'updatedAt')
  DateTime get updatedAt;

  @BuiltValueField(wireName: r'version')
  int get version;

  LeadResponse._();

  factory LeadResponse([void updates(LeadResponseBuilder b)]) = _$LeadResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(LeadResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<LeadResponse> get serializer => _$LeadResponseSerializer();
}

class _$LeadResponseSerializer implements PrimitiveSerializer<LeadResponse> {
  @override
  final Iterable<Type> types = const [LeadResponse, _$LeadResponse];

  @override
  final String wireName = r'LeadResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    LeadResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'id';
    yield serializers.serialize(
      object.id,
      specifiedType: const FullType(String),
    );
    yield r'leadNumber';
    yield serializers.serialize(
      object.leadNumber,
      specifiedType: const FullType(String),
    );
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
    if (object.phoneRaw != null) {
      yield r'phoneRaw';
      yield serializers.serialize(
        object.phoneRaw,
        specifiedType: const FullType(String),
      );
    }
    if (object.alternatePhone != null) {
      yield r'alternatePhone';
      yield serializers.serialize(
        object.alternatePhone,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.email != null) {
      yield r'email';
      yield serializers.serialize(
        object.email,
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
    if (object.propertyTypeId != null) {
      yield r'propertyTypeId';
      yield serializers.serialize(
        object.propertyTypeId,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.budgetMin != null) {
      yield r'budgetMin';
      yield serializers.serialize(
        object.budgetMin,
        specifiedType: const FullType.nullable(num),
      );
    }
    if (object.budgetMax != null) {
      yield r'budgetMax';
      yield serializers.serialize(
        object.budgetMax,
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
    if (object.source_ != null) {
      yield r'source';
      yield serializers.serialize(
        object.source_,
        specifiedType: const FullType.nullable(SourceRef),
      );
    }
    yield r'stage';
    yield serializers.serialize(
      object.stage,
      specifiedType: const FullType(StageRef),
    );
    if (object.assignedUser != null) {
      yield r'assignedUser';
      yield serializers.serialize(
        object.assignedUser,
        specifiedType: const FullType.nullable(UserRef),
      );
    }
    yield r'priority';
    yield serializers.serialize(
      object.priority,
      specifiedType: const FullType(LeadPriority),
    );
    if (object.notes != null) {
      yield r'notes';
      yield serializers.serialize(
        object.notes,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.requirementBhk != null) {
      yield r'requirementBhk';
      yield serializers.serialize(
        object.requirementBhk,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.requirementArea != null) {
      yield r'requirementArea';
      yield serializers.serialize(
        object.requirementArea,
        specifiedType: const FullType.nullable(num),
      );
    }
    if (object.purpose != null) {
      yield r'purpose';
      yield serializers.serialize(
        object.purpose,
        specifiedType: const FullType.nullable(LeadPurpose),
      );
    }
    if (object.possessionTimeline != null) {
      yield r'possessionTimeline';
      yield serializers.serialize(
        object.possessionTimeline,
        specifiedType: const FullType.nullable(String),
      );
    }
    yield r'consentStatus';
    yield serializers.serialize(
      object.consentStatus,
      specifiedType: const FullType(ConsentStatus),
    );
    if (object.consentRecordedAt != null) {
      yield r'consentRecordedAt';
      yield serializers.serialize(
        object.consentRecordedAt,
        specifiedType: const FullType.nullable(DateTime),
      );
    }
    yield r'doNotContact';
    yield serializers.serialize(
      object.doNotContact,
      specifiedType: const FullType(bool),
    );
    if (object.lostReasonId != null) {
      yield r'lostReasonId';
      yield serializers.serialize(
        object.lostReasonId,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.lostReasonNote != null) {
      yield r'lostReasonNote';
      yield serializers.serialize(
        object.lostReasonNote,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.convertedAt != null) {
      yield r'convertedAt';
      yield serializers.serialize(
        object.convertedAt,
        specifiedType: const FullType.nullable(DateTime),
      );
    }
    if (object.lostAt != null) {
      yield r'lostAt';
      yield serializers.serialize(
        object.lostAt,
        specifiedType: const FullType.nullable(DateTime),
      );
    }
    if (object.nextFollowUpAt != null) {
      yield r'nextFollowUpAt';
      yield serializers.serialize(
        object.nextFollowUpAt,
        specifiedType: const FullType.nullable(DateTime),
      );
    }
    if (object.archivedAt != null) {
      yield r'archivedAt';
      yield serializers.serialize(
        object.archivedAt,
        specifiedType: const FullType.nullable(DateTime),
      );
    }
    yield r'tags';
    yield serializers.serialize(
      object.tags,
      specifiedType: const FullType(BuiltList, [FullType(TagRef)]),
    );
    if (object.interestedPropertyIds != null) {
      yield r'interestedPropertyIds';
      yield serializers.serialize(
        object.interestedPropertyIds,
        specifiedType: const FullType(BuiltList, [FullType(String)]),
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
    LeadResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required LeadResponseBuilder result,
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
        case r'leadNumber':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.leadNumber = valueDes;
          break;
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
        case r'phoneRaw':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.phoneRaw = valueDes;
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
        case r'currency':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.currency = valueDes;
          break;
        case r'source':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(SourceRef),
          ) as SourceRef?;
          if (valueDes == null) continue;
          result.source_.replace(valueDes);
          break;
        case r'stage':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(StageRef),
          ) as StageRef;
          result.stage.replace(valueDes);
          break;
        case r'assignedUser':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(UserRef),
          ) as UserRef?;
          if (valueDes == null) continue;
          result.assignedUser.replace(valueDes);
          break;
        case r'priority':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(LeadPriority),
          ) as LeadPriority;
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
        case r'consentStatus':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(ConsentStatus),
          ) as ConsentStatus;
          result.consentStatus = valueDes;
          break;
        case r'consentRecordedAt':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(DateTime),
          ) as DateTime?;
          if (valueDes == null) continue;
          result.consentRecordedAt = valueDes;
          break;
        case r'doNotContact':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.doNotContact = valueDes;
          break;
        case r'lostReasonId':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.lostReasonId = valueDes;
          break;
        case r'lostReasonNote':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.lostReasonNote = valueDes;
          break;
        case r'convertedAt':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(DateTime),
          ) as DateTime?;
          if (valueDes == null) continue;
          result.convertedAt = valueDes;
          break;
        case r'lostAt':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(DateTime),
          ) as DateTime?;
          if (valueDes == null) continue;
          result.lostAt = valueDes;
          break;
        case r'nextFollowUpAt':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(DateTime),
          ) as DateTime?;
          if (valueDes == null) continue;
          result.nextFollowUpAt = valueDes;
          break;
        case r'archivedAt':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(DateTime),
          ) as DateTime?;
          if (valueDes == null) continue;
          result.archivedAt = valueDes;
          break;
        case r'tags':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(TagRef)]),
          ) as BuiltList<TagRef>;
          result.tags.replace(valueDes);
          break;
        case r'interestedPropertyIds':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(BuiltList, [FullType(String)]),
          ) as BuiltList<String>?;
          if (valueDes == null) continue;
          result.interestedPropertyIds.replace(valueDes);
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
  LeadResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = LeadResponseBuilder();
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


