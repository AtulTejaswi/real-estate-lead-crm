//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'notification_response.g.dart';

/// NotificationResponse
///
/// Properties:
/// * [id] 
/// * [type] 
/// * [title] 
/// * [body] - Never contains phone numbers (TASK-05)
/// * [entityType] 
/// * [entityId] 
/// * [readAt] 
/// * [createdAt] 
@BuiltValue()
abstract class NotificationResponse implements Built<NotificationResponse, NotificationResponseBuilder> {
  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'type')
  NotificationResponseTypeEnum get type;
  // enum typeEnum {  FOLLOW_UP_DUE,  FOLLOW_UP_OVERDUE,  VISIT_REMINDER,  ASSIGNMENT,  IMPORT_COMPLETED,  EXPORT_READY,  };

  @BuiltValueField(wireName: r'title')
  String get title;

  /// Never contains phone numbers (TASK-05)
  @BuiltValueField(wireName: r'body')
  String get body;

  @BuiltValueField(wireName: r'entityType')
  String? get entityType;

  @BuiltValueField(wireName: r'entityId')
  String? get entityId;

  @BuiltValueField(wireName: r'readAt')
  DateTime? get readAt;

  @BuiltValueField(wireName: r'createdAt')
  DateTime get createdAt;

  NotificationResponse._();

  factory NotificationResponse([void updates(NotificationResponseBuilder b)]) = _$NotificationResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(NotificationResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<NotificationResponse> get serializer => _$NotificationResponseSerializer();
}

class _$NotificationResponseSerializer implements PrimitiveSerializer<NotificationResponse> {
  @override
  final Iterable<Type> types = const [NotificationResponse, _$NotificationResponse];

  @override
  final String wireName = r'NotificationResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    NotificationResponse object, {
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
      specifiedType: const FullType(NotificationResponseTypeEnum),
    );
    yield r'title';
    yield serializers.serialize(
      object.title,
      specifiedType: const FullType(String),
    );
    yield r'body';
    yield serializers.serialize(
      object.body,
      specifiedType: const FullType(String),
    );
    if (object.entityType != null) {
      yield r'entityType';
      yield serializers.serialize(
        object.entityType,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.entityId != null) {
      yield r'entityId';
      yield serializers.serialize(
        object.entityId,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.readAt != null) {
      yield r'readAt';
      yield serializers.serialize(
        object.readAt,
        specifiedType: const FullType.nullable(DateTime),
      );
    }
    yield r'createdAt';
    yield serializers.serialize(
      object.createdAt,
      specifiedType: const FullType(DateTime),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    NotificationResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required NotificationResponseBuilder result,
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
            specifiedType: const FullType(NotificationResponseTypeEnum),
          ) as NotificationResponseTypeEnum;
          result.type = valueDes;
          break;
        case r'title':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.title = valueDes;
          break;
        case r'body':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.body = valueDes;
          break;
        case r'entityType':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.entityType = valueDes;
          break;
        case r'entityId':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.entityId = valueDes;
          break;
        case r'readAt':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(DateTime),
          ) as DateTime?;
          if (valueDes == null) continue;
          result.readAt = valueDes;
          break;
        case r'createdAt':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(DateTime),
          ) as DateTime;
          result.createdAt = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  NotificationResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = NotificationResponseBuilder();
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


class NotificationResponseTypeEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'FOLLOW_UP_DUE')
  static const NotificationResponseTypeEnum FOLLOW_UP_DUE = _$notificationResponseTypeEnum_FOLLOW_UP_DUE;
  @BuiltValueEnumConst(wireName: r'FOLLOW_UP_OVERDUE')
  static const NotificationResponseTypeEnum FOLLOW_UP_OVERDUE = _$notificationResponseTypeEnum_FOLLOW_UP_OVERDUE;
  @BuiltValueEnumConst(wireName: r'VISIT_REMINDER')
  static const NotificationResponseTypeEnum VISIT_REMINDER = _$notificationResponseTypeEnum_VISIT_REMINDER;
  @BuiltValueEnumConst(wireName: r'ASSIGNMENT')
  static const NotificationResponseTypeEnum ASSIGNMENT = _$notificationResponseTypeEnum_ASSIGNMENT;
  @BuiltValueEnumConst(wireName: r'IMPORT_COMPLETED')
  static const NotificationResponseTypeEnum IMPORT_COMPLETED = _$notificationResponseTypeEnum_IMPORT_COMPLETED;
  @BuiltValueEnumConst(wireName: r'EXPORT_READY')
  static const NotificationResponseTypeEnum EXPORT_READY = _$notificationResponseTypeEnum_EXPORT_READY;

  static Serializer<NotificationResponseTypeEnum> get serializer => _$notificationResponseTypeEnumSerializer;

  const NotificationResponseTypeEnum._(String name): super(name);

  static BuiltSet<NotificationResponseTypeEnum> get values => _$notificationResponseTypeEnumValues;
  static NotificationResponseTypeEnum valueOf(String name) => _$notificationResponseTypeEnumValueOf(name);
}

