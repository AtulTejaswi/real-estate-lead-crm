//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:crm_api/src/model/privacy_request_type.dart';
import 'package:crm_api/src/model/user_ref.dart';
import 'package:crm_api/src/model/privacy_request_status.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'privacy_request_response.g.dart';

/// PrivacyRequestResponse
///
/// Properties:
/// * [id] 
/// * [type] 
/// * [status] 
/// * [subjectName] 
/// * [subjectPhone] 
/// * [subjectEmail] 
/// * [details] 
/// * [outcome] 
/// * [handledBy] 
/// * [dueAt] 
/// * [completedAt] 
/// * [createdAt] 
/// * [updatedAt] 
/// * [version] 
@BuiltValue()
abstract class PrivacyRequestResponse implements Built<PrivacyRequestResponse, PrivacyRequestResponseBuilder> {
  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'type')
  PrivacyRequestType get type;
  // enum typeEnum {  ACCESS,  EXPORT,  CORRECTION,  ERASURE,  DO_NOT_CONTACT,  GRIEVANCE,  NOMINATION,  };

  @BuiltValueField(wireName: r'status')
  PrivacyRequestStatus get status;
  // enum statusEnum {  RECEIVED,  IN_PROGRESS,  COMPLETED,  REJECTED,  };

  @BuiltValueField(wireName: r'subjectName')
  String get subjectName;

  @BuiltValueField(wireName: r'subjectPhone')
  String? get subjectPhone;

  @BuiltValueField(wireName: r'subjectEmail')
  String? get subjectEmail;

  @BuiltValueField(wireName: r'details')
  String? get details;

  @BuiltValueField(wireName: r'outcome')
  String? get outcome;

  @BuiltValueField(wireName: r'handledBy')
  UserRef? get handledBy;

  @BuiltValueField(wireName: r'dueAt')
  DateTime? get dueAt;

  @BuiltValueField(wireName: r'completedAt')
  DateTime? get completedAt;

  @BuiltValueField(wireName: r'createdAt')
  DateTime get createdAt;

  @BuiltValueField(wireName: r'updatedAt')
  DateTime get updatedAt;

  @BuiltValueField(wireName: r'version')
  int get version;

  PrivacyRequestResponse._();

  factory PrivacyRequestResponse([void updates(PrivacyRequestResponseBuilder b)]) = _$PrivacyRequestResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(PrivacyRequestResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<PrivacyRequestResponse> get serializer => _$PrivacyRequestResponseSerializer();
}

class _$PrivacyRequestResponseSerializer implements PrimitiveSerializer<PrivacyRequestResponse> {
  @override
  final Iterable<Type> types = const [PrivacyRequestResponse, _$PrivacyRequestResponse];

  @override
  final String wireName = r'PrivacyRequestResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    PrivacyRequestResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'id';
    yield serializers.serialize(
      object.id,
      specifiedType: const FullType(String),
    );
    yield r'type';
    yield serializers.serialize(
      object.type,
      specifiedType: const FullType(PrivacyRequestType),
    );
    yield r'status';
    yield serializers.serialize(
      object.status,
      specifiedType: const FullType(PrivacyRequestStatus),
    );
    yield r'subjectName';
    yield serializers.serialize(
      object.subjectName,
      specifiedType: const FullType(String),
    );
    if (object.subjectPhone != null) {
      yield r'subjectPhone';
      yield serializers.serialize(
        object.subjectPhone,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.subjectEmail != null) {
      yield r'subjectEmail';
      yield serializers.serialize(
        object.subjectEmail,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.details != null) {
      yield r'details';
      yield serializers.serialize(
        object.details,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.outcome != null) {
      yield r'outcome';
      yield serializers.serialize(
        object.outcome,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.handledBy != null) {
      yield r'handledBy';
      yield serializers.serialize(
        object.handledBy,
        specifiedType: const FullType.nullable(UserRef),
      );
    }
    if (object.dueAt != null) {
      yield r'dueAt';
      yield serializers.serialize(
        object.dueAt,
        specifiedType: const FullType.nullable(DateTime),
      );
    }
    if (object.completedAt != null) {
      yield r'completedAt';
      yield serializers.serialize(
        object.completedAt,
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
    PrivacyRequestResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required PrivacyRequestResponseBuilder result,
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
        case r'type':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(PrivacyRequestType),
          ) as PrivacyRequestType;
          result.type = valueDes;
          break;
        case r'status':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(PrivacyRequestStatus),
          ) as PrivacyRequestStatus;
          result.status = valueDes;
          break;
        case r'subjectName':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.subjectName = valueDes;
          break;
        case r'subjectPhone':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.subjectPhone = valueDes;
          break;
        case r'subjectEmail':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.subjectEmail = valueDes;
          break;
        case r'details':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.details = valueDes;
          break;
        case r'outcome':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.outcome = valueDes;
          break;
        case r'handledBy':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(UserRef),
          ) as UserRef?;
          if (valueDes == null) continue;
          result.handledBy.replace(valueDes);
          break;
        case r'dueAt':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(DateTime),
          ) as DateTime?;
          if (valueDes == null) continue;
          result.dueAt = valueDes;
          break;
        case r'completedAt':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(DateTime),
          ) as DateTime?;
          if (valueDes == null) continue;
          result.completedAt = valueDes;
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
  PrivacyRequestResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = PrivacyRequestResponseBuilder();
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


