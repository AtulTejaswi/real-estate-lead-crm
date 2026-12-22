//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'bulk_item_result.g.dart';

/// BulkItemResult
///
/// Properties:
/// * [leadId] 
/// * [status] 
/// * [code] 
/// * [message] 
@BuiltValue()
abstract class BulkItemResult implements Built<BulkItemResult, BulkItemResultBuilder> {
  @BuiltValueField(wireName: r'leadId')
  String get leadId;

  @BuiltValueField(wireName: r'status')
  BulkItemResultStatusEnum get status;
  // enum statusEnum {  OK,  DENIED,  NOT_FOUND,  INVALID,  };

  @BuiltValueField(wireName: r'code')
  String? get code;

  @BuiltValueField(wireName: r'message')
  String? get message;

  BulkItemResult._();

  factory BulkItemResult([void updates(BulkItemResultBuilder b)]) = _$BulkItemResult;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(BulkItemResultBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<BulkItemResult> get serializer => _$BulkItemResultSerializer();
}

class _$BulkItemResultSerializer implements PrimitiveSerializer<BulkItemResult> {
  @override
  final Iterable<Type> types = const [BulkItemResult, _$BulkItemResult];

  @override
  final String wireName = r'BulkItemResult';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    BulkItemResult object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'leadId';
    yield serializers.serialize(
      object.leadId,
      specifiedType: const FullType(String),
    );
    yield r'status';
    yield serializers.serialize(
      object.status,
      specifiedType: const FullType(BulkItemResultStatusEnum),
    );
    if (object.code != null) {
      yield r'code';
      yield serializers.serialize(
        object.code,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.message != null) {
      yield r'message';
      yield serializers.serialize(
        object.message,
        specifiedType: const FullType.nullable(String),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    BulkItemResult object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required BulkItemResultBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'leadId':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.leadId = valueDes;
          break;
        case r'status':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BulkItemResultStatusEnum),
          ) as BulkItemResultStatusEnum;
          result.status = valueDes;
          break;
        case r'code':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.code = valueDes;
          break;
        case r'message':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.message = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  BulkItemResult deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = BulkItemResultBuilder();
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


class BulkItemResultStatusEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'OK')
  static const BulkItemResultStatusEnum OK = _$bulkItemResultStatusEnum_OK;
  @BuiltValueEnumConst(wireName: r'DENIED')
  static const BulkItemResultStatusEnum DENIED = _$bulkItemResultStatusEnum_DENIED;
  @BuiltValueEnumConst(wireName: r'NOT_FOUND')
  static const BulkItemResultStatusEnum NOT_FOUND = _$bulkItemResultStatusEnum_NOT_FOUND;
  @BuiltValueEnumConst(wireName: r'INVALID')
  static const BulkItemResultStatusEnum INVALID = _$bulkItemResultStatusEnum_INVALID;

  static Serializer<BulkItemResultStatusEnum> get serializer => _$bulkItemResultStatusEnumSerializer;

  const BulkItemResultStatusEnum._(String name): super(name);

  static BuiltSet<BulkItemResultStatusEnum> get values => _$bulkItemResultStatusEnumValues;
  static BulkItemResultStatusEnum valueOf(String name) => _$bulkItemResultStatusEnumValueOf(name);
}

