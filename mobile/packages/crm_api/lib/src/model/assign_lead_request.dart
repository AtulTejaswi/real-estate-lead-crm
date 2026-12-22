//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'assign_lead_request.g.dart';

/// AssignLeadRequest
///
/// Properties:
/// * [assigneeId] - null unassigns
/// * [reason] 
@BuiltValue()
abstract class AssignLeadRequest implements Built<AssignLeadRequest, AssignLeadRequestBuilder> {
  /// null unassigns
  @BuiltValueField(wireName: r'assigneeId')
  String? get assigneeId;

  @BuiltValueField(wireName: r'reason')
  String? get reason;

  AssignLeadRequest._();

  factory AssignLeadRequest([void updates(AssignLeadRequestBuilder b)]) = _$AssignLeadRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AssignLeadRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AssignLeadRequest> get serializer => _$AssignLeadRequestSerializer();
}

class _$AssignLeadRequestSerializer implements PrimitiveSerializer<AssignLeadRequest> {
  @override
  final Iterable<Type> types = const [AssignLeadRequest, _$AssignLeadRequest];

  @override
  final String wireName = r'AssignLeadRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AssignLeadRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'assigneeId';
    yield object.assigneeId == null ? null : serializers.serialize(
      object.assigneeId,
      specifiedType: const FullType.nullable(String),
    );
    if (object.reason != null) {
      yield r'reason';
      yield serializers.serialize(
        object.reason,
        specifiedType: const FullType(String),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    AssignLeadRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AssignLeadRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'assigneeId':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.assigneeId = valueDes;
          break;
        case r'reason':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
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
  AssignLeadRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AssignLeadRequestBuilder();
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


