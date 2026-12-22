//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'contact_log_request.g.dart';

/// ContactLogRequest
///
/// Properties:
/// * [channel] 
/// * [outcome] 
/// * [note] 
/// * [occurredAt] - Defaults to now; cannot be in the future
@BuiltValue()
abstract class ContactLogRequest implements Built<ContactLogRequest, ContactLogRequestBuilder> {
  @BuiltValueField(wireName: r'channel')
  ContactLogRequestChannelEnum get channel;
  // enum channelEnum {  CALL,  WHATSAPP,  MEETING,  EMAIL,  };

  @BuiltValueField(wireName: r'outcome')
  String get outcome;

  @BuiltValueField(wireName: r'note')
  String? get note;

  /// Defaults to now; cannot be in the future
  @BuiltValueField(wireName: r'occurredAt')
  DateTime? get occurredAt;

  ContactLogRequest._();

  factory ContactLogRequest([void updates(ContactLogRequestBuilder b)]) = _$ContactLogRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ContactLogRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ContactLogRequest> get serializer => _$ContactLogRequestSerializer();
}

class _$ContactLogRequestSerializer implements PrimitiveSerializer<ContactLogRequest> {
  @override
  final Iterable<Type> types = const [ContactLogRequest, _$ContactLogRequest];

  @override
  final String wireName = r'ContactLogRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ContactLogRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'channel';
    yield serializers.serialize(
      object.channel,
      specifiedType: const FullType(ContactLogRequestChannelEnum),
    );
    yield r'outcome';
    yield serializers.serialize(
      object.outcome,
      specifiedType: const FullType(String),
    );
    if (object.note != null) {
      yield r'note';
      yield serializers.serialize(
        object.note,
        specifiedType: const FullType(String),
      );
    }
    if (object.occurredAt != null) {
      yield r'occurredAt';
      yield serializers.serialize(
        object.occurredAt,
        specifiedType: const FullType(DateTime),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    ContactLogRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ContactLogRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'channel':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(ContactLogRequestChannelEnum),
          ) as ContactLogRequestChannelEnum;
          result.channel = valueDes;
          break;
        case r'outcome':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.outcome = valueDes;
          break;
        case r'note':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.note = valueDes;
          break;
        case r'occurredAt':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(DateTime),
          ) as DateTime?;
          if (valueDes == null) continue;
          result.occurredAt = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ContactLogRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ContactLogRequestBuilder();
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


class ContactLogRequestChannelEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'CALL')
  static const ContactLogRequestChannelEnum CALL = _$contactLogRequestChannelEnum_CALL;
  @BuiltValueEnumConst(wireName: r'WHATSAPP')
  static const ContactLogRequestChannelEnum WHATSAPP = _$contactLogRequestChannelEnum_WHATSAPP;
  @BuiltValueEnumConst(wireName: r'MEETING')
  static const ContactLogRequestChannelEnum MEETING = _$contactLogRequestChannelEnum_MEETING;
  @BuiltValueEnumConst(wireName: r'EMAIL')
  static const ContactLogRequestChannelEnum EMAIL = _$contactLogRequestChannelEnum_EMAIL;

  static Serializer<ContactLogRequestChannelEnum> get serializer => _$contactLogRequestChannelEnumSerializer;

  const ContactLogRequestChannelEnum._(String name): super(name);

  static BuiltSet<ContactLogRequestChannelEnum> get values => _$contactLogRequestChannelEnumValues;
  static ContactLogRequestChannelEnum valueOf(String name) => _$contactLogRequestChannelEnumValueOf(name);
}

