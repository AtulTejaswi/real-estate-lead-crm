//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:crm_api/src/model/lead_priority.dart';
import 'package:crm_api/src/model/stage_ref.dart';
import 'package:crm_api/src/model/user_ref.dart';
import 'package:crm_api/src/model/source_ref.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'lead_list_item.g.dart';

/// LeadListItem
///
/// Properties:
/// * [id] 
/// * [leadNumber] 
/// * [name] 
/// * [phone] 
/// * [email] 
/// * [stage] 
/// * [source_] 
/// * [assignedUser] 
/// * [priority] 
/// * [nextFollowUpAt] 
/// * [doNotContact] 
/// * [archivedAt] 
/// * [createdAt] 
/// * [updatedAt] 
/// * [version] 
@BuiltValue()
abstract class LeadListItem implements Built<LeadListItem, LeadListItemBuilder> {
  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'leadNumber')
  String get leadNumber;

  @BuiltValueField(wireName: r'name')
  String get name;

  @BuiltValueField(wireName: r'phone')
  String get phone;

  @BuiltValueField(wireName: r'email')
  String? get email;

  @BuiltValueField(wireName: r'stage')
  StageRef get stage;

  @BuiltValueField(wireName: r'source')
  SourceRef? get source_;

  @BuiltValueField(wireName: r'assignedUser')
  UserRef? get assignedUser;

  @BuiltValueField(wireName: r'priority')
  LeadPriority get priority;
  // enum priorityEnum {  LOW,  MEDIUM,  HIGH,  URGENT,  };

  @BuiltValueField(wireName: r'nextFollowUpAt')
  DateTime? get nextFollowUpAt;

  @BuiltValueField(wireName: r'doNotContact')
  bool get doNotContact;

  @BuiltValueField(wireName: r'archivedAt')
  DateTime? get archivedAt;

  @BuiltValueField(wireName: r'createdAt')
  DateTime get createdAt;

  @BuiltValueField(wireName: r'updatedAt')
  DateTime get updatedAt;

  @BuiltValueField(wireName: r'version')
  int get version;

  LeadListItem._();

  factory LeadListItem([void updates(LeadListItemBuilder b)]) = _$LeadListItem;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(LeadListItemBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<LeadListItem> get serializer => _$LeadListItemSerializer();
}

class _$LeadListItemSerializer implements PrimitiveSerializer<LeadListItem> {
  @override
  final Iterable<Type> types = const [LeadListItem, _$LeadListItem];

  @override
  final String wireName = r'LeadListItem';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    LeadListItem object, {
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
    if (object.email != null) {
      yield r'email';
      yield serializers.serialize(
        object.email,
        specifiedType: const FullType.nullable(String),
      );
    }
    yield r'stage';
    yield serializers.serialize(
      object.stage,
      specifiedType: const FullType(StageRef),
    );
    if (object.source_ != null) {
      yield r'source';
      yield serializers.serialize(
        object.source_,
        specifiedType: const FullType.nullable(SourceRef),
      );
    }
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
    if (object.nextFollowUpAt != null) {
      yield r'nextFollowUpAt';
      yield serializers.serialize(
        object.nextFollowUpAt,
        specifiedType: const FullType.nullable(DateTime),
      );
    }
    yield r'doNotContact';
    yield serializers.serialize(
      object.doNotContact,
      specifiedType: const FullType(bool),
    );
    if (object.archivedAt != null) {
      yield r'archivedAt';
      yield serializers.serialize(
        object.archivedAt,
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
    LeadListItem object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required LeadListItemBuilder result,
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
        case r'email':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.email = valueDes;
          break;
        case r'stage':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(StageRef),
          ) as StageRef;
          result.stage.replace(valueDes);
          break;
        case r'source':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(SourceRef),
          ) as SourceRef?;
          if (valueDes == null) continue;
          result.source_.replace(valueDes);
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
        case r'nextFollowUpAt':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(DateTime),
          ) as DateTime?;
          if (valueDes == null) continue;
          result.nextFollowUpAt = valueDes;
          break;
        case r'doNotContact':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.doNotContact = valueDes;
          break;
        case r'archivedAt':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(DateTime),
          ) as DateTime?;
          if (valueDes == null) continue;
          result.archivedAt = valueDes;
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
  LeadListItem deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = LeadListItemBuilder();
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


