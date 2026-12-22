//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'duplicate_check_request.g.dart';

/// DuplicateCheckRequest
///
/// Properties:
/// * [phone] 
/// * [email] 
/// * [excludeLeadId] 
@BuiltValue()
abstract class DuplicateCheckRequest implements Built<DuplicateCheckRequest, DuplicateCheckRequestBuilder> {
  @BuiltValueField(wireName: r'phone')
  String? get phone;

  @BuiltValueField(wireName: r'email')
  String? get email;

  @BuiltValueField(wireName: r'excludeLeadId')
  String? get excludeLeadId;

  DuplicateCheckRequest._();

  factory DuplicateCheckRequest([void updates(DuplicateCheckRequestBuilder b)]) = _$DuplicateCheckRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(DuplicateCheckRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<DuplicateCheckRequest> get serializer => _$DuplicateCheckRequestSerializer();
}

class _$DuplicateCheckRequestSerializer implements PrimitiveSerializer<DuplicateCheckRequest> {
  @override
  final Iterable<Type> types = const [DuplicateCheckRequest, _$DuplicateCheckRequest];

  @override
  final String wireName = r'DuplicateCheckRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    DuplicateCheckRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.phone != null) {
      yield r'phone';
      yield serializers.serialize(
        object.phone,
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
    if (object.excludeLeadId != null) {
      yield r'excludeLeadId';
      yield serializers.serialize(
        object.excludeLeadId,
        specifiedType: const FullType(String),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    DuplicateCheckRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required DuplicateCheckRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'phone':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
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
        case r'excludeLeadId':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.excludeLeadId = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  DuplicateCheckRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = DuplicateCheckRequestBuilder();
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


