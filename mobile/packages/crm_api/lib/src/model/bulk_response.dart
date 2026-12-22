//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:crm_api/src/model/bulk_item_result.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'bulk_response.g.dart';

/// BulkResponse
///
/// Properties:
/// * [results] 
/// * [succeeded] 
/// * [failed] 
@BuiltValue()
abstract class BulkResponse implements Built<BulkResponse, BulkResponseBuilder> {
  @BuiltValueField(wireName: r'results')
  BuiltList<BulkItemResult> get results;

  @BuiltValueField(wireName: r'succeeded')
  int? get succeeded;

  @BuiltValueField(wireName: r'failed')
  int? get failed;

  BulkResponse._();

  factory BulkResponse([void updates(BulkResponseBuilder b)]) = _$BulkResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(BulkResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<BulkResponse> get serializer => _$BulkResponseSerializer();
}

class _$BulkResponseSerializer implements PrimitiveSerializer<BulkResponse> {
  @override
  final Iterable<Type> types = const [BulkResponse, _$BulkResponse];

  @override
  final String wireName = r'BulkResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    BulkResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'results';
    yield serializers.serialize(
      object.results,
      specifiedType: const FullType(BuiltList, [FullType(BulkItemResult)]),
    );
    if (object.succeeded != null) {
      yield r'succeeded';
      yield serializers.serialize(
        object.succeeded,
        specifiedType: const FullType(int),
      );
    }
    if (object.failed != null) {
      yield r'failed';
      yield serializers.serialize(
        object.failed,
        specifiedType: const FullType(int),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    BulkResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required BulkResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'results':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(BulkItemResult)]),
          ) as BuiltList<BulkItemResult>;
          result.results.replace(valueDes);
          break;
        case r'succeeded':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.succeeded = valueDes;
          break;
        case r'failed':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.failed = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  BulkResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = BulkResponseBuilder();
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


