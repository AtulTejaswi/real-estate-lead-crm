//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'reset_link_response.g.dart';

/// ResetLinkResponse
///
/// Properties:
/// * [expiresAt] 
/// * [resetLink] - Only when SMTP is not configured
@BuiltValue()
abstract class ResetLinkResponse implements Built<ResetLinkResponse, ResetLinkResponseBuilder> {
  @BuiltValueField(wireName: r'expiresAt')
  DateTime? get expiresAt;

  /// Only when SMTP is not configured
  @BuiltValueField(wireName: r'resetLink')
  String? get resetLink;

  ResetLinkResponse._();

  factory ResetLinkResponse([void updates(ResetLinkResponseBuilder b)]) = _$ResetLinkResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ResetLinkResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ResetLinkResponse> get serializer => _$ResetLinkResponseSerializer();
}

class _$ResetLinkResponseSerializer implements PrimitiveSerializer<ResetLinkResponse> {
  @override
  final Iterable<Type> types = const [ResetLinkResponse, _$ResetLinkResponse];

  @override
  final String wireName = r'ResetLinkResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ResetLinkResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.expiresAt != null) {
      yield r'expiresAt';
      yield serializers.serialize(
        object.expiresAt,
        specifiedType: const FullType(DateTime),
      );
    }
    if (object.resetLink != null) {
      yield r'resetLink';
      yield serializers.serialize(
        object.resetLink,
        specifiedType: const FullType.nullable(String),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    ResetLinkResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ResetLinkResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'expiresAt':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(DateTime),
          ) as DateTime?;
          if (valueDes == null) continue;
          result.expiresAt = valueDes;
          break;
        case r'resetLink':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.resetLink = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ResetLinkResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ResetLinkResponseBuilder();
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


