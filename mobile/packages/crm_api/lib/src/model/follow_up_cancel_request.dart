//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'follow_up_cancel_request.g.dart';

/// FollowUpCancelRequest
///
/// Properties:
/// * [reason] 
@BuiltValue()
abstract class FollowUpCancelRequest implements Built<FollowUpCancelRequest, FollowUpCancelRequestBuilder> {
  @BuiltValueField(wireName: r'reason')
  String get reason;

  FollowUpCancelRequest._();

  factory FollowUpCancelRequest([void updates(FollowUpCancelRequestBuilder b)]) = _$FollowUpCancelRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(FollowUpCancelRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<FollowUpCancelRequest> get serializer => _$FollowUpCancelRequestSerializer();
}

class _$FollowUpCancelRequestSerializer implements PrimitiveSerializer<FollowUpCancelRequest> {
  @override
  final Iterable<Type> types = const [FollowUpCancelRequest, _$FollowUpCancelRequest];

  @override
  final String wireName = r'FollowUpCancelRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    FollowUpCancelRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'reason';
    yield serializers.serialize(
      object.reason,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    FollowUpCancelRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required FollowUpCancelRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'reason':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.reason = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  FollowUpCancelRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = FollowUpCancelRequestBuilder();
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


