//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:crm_api/src/model/bulk_action.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'bulk_request.g.dart';

/// BulkRequest
///
/// Properties:
/// * [action] 
/// * [leadIds] 
/// * [assigneeId] - ASSIGN
/// * [stageId] - CHANGE_STAGE
/// * [tagIds] 
/// * [lostReasonId] 
/// * [reason] 
@BuiltValue()
abstract class BulkRequest implements Built<BulkRequest, BulkRequestBuilder> {
  @BuiltValueField(wireName: r'action')
  BulkAction get action;
  // enum actionEnum {  ASSIGN,  CHANGE_STAGE,  ADD_TAGS,  REMOVE_TAGS,  };

  @BuiltValueField(wireName: r'leadIds')
  BuiltList<String> get leadIds;

  /// ASSIGN
  @BuiltValueField(wireName: r'assigneeId')
  String? get assigneeId;

  /// CHANGE_STAGE
  @BuiltValueField(wireName: r'stageId')
  String? get stageId;

  @BuiltValueField(wireName: r'tagIds')
  BuiltList<String>? get tagIds;

  @BuiltValueField(wireName: r'lostReasonId')
  String? get lostReasonId;

  @BuiltValueField(wireName: r'reason')
  String? get reason;

  BulkRequest._();

  factory BulkRequest([void updates(BulkRequestBuilder b)]) = _$BulkRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(BulkRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<BulkRequest> get serializer => _$BulkRequestSerializer();
}

class _$BulkRequestSerializer implements PrimitiveSerializer<BulkRequest> {
  @override
  final Iterable<Type> types = const [BulkRequest, _$BulkRequest];

  @override
  final String wireName = r'BulkRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    BulkRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'action';
    yield serializers.serialize(
      object.action,
      specifiedType: const FullType(BulkAction),
    );
    yield r'leadIds';
    yield serializers.serialize(
      object.leadIds,
      specifiedType: const FullType(BuiltList, [FullType(String)]),
    );
    if (object.assigneeId != null) {
      yield r'assigneeId';
      yield serializers.serialize(
        object.assigneeId,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.stageId != null) {
      yield r'stageId';
      yield serializers.serialize(
        object.stageId,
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
    if (object.lostReasonId != null) {
      yield r'lostReasonId';
      yield serializers.serialize(
        object.lostReasonId,
        specifiedType: const FullType(String),
      );
    }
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
    BulkRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required BulkRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'action':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BulkAction),
          ) as BulkAction;
          result.action = valueDes;
          break;
        case r'leadIds':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(String)]),
          ) as BuiltList<String>;
          result.leadIds.replace(valueDes);
          break;
        case r'assigneeId':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.assigneeId = valueDes;
          break;
        case r'stageId':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.stageId = valueDes;
          break;
        case r'tagIds':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(BuiltList, [FullType(String)]),
          ) as BuiltList<String>?;
          if (valueDes == null) continue;
          result.tagIds.replace(valueDes);
          break;
        case r'lostReasonId':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.lostReasonId = valueDes;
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
  BulkRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = BulkRequestBuilder();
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


