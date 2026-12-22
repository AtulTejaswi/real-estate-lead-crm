//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'import_commit_request.g.dart';

/// ImportCommitRequest
///
/// Properties:
/// * [duplicateStrategy] 
/// * [defaultSourceId] 
/// * [defaultAssigneeId] 
@BuiltValue()
abstract class ImportCommitRequest implements Built<ImportCommitRequest, ImportCommitRequestBuilder> {
  @BuiltValueField(wireName: r'duplicateStrategy')
  ImportCommitRequestDuplicateStrategyEnum get duplicateStrategy;
  // enum duplicateStrategyEnum {  SKIP,  IMPORT_ANYWAY,  };

  @BuiltValueField(wireName: r'defaultSourceId')
  String? get defaultSourceId;

  @BuiltValueField(wireName: r'defaultAssigneeId')
  String? get defaultAssigneeId;

  ImportCommitRequest._();

  factory ImportCommitRequest([void updates(ImportCommitRequestBuilder b)]) = _$ImportCommitRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ImportCommitRequestBuilder b) => b
      ..duplicateStrategy = ImportCommitRequestDuplicateStrategyEnum.valueOf('SKIP');

  @BuiltValueSerializer(custom: true)
  static Serializer<ImportCommitRequest> get serializer => _$ImportCommitRequestSerializer();
}

class _$ImportCommitRequestSerializer implements PrimitiveSerializer<ImportCommitRequest> {
  @override
  final Iterable<Type> types = const [ImportCommitRequest, _$ImportCommitRequest];

  @override
  final String wireName = r'ImportCommitRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ImportCommitRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'duplicateStrategy';
    yield serializers.serialize(
      object.duplicateStrategy,
      specifiedType: const FullType(ImportCommitRequestDuplicateStrategyEnum),
    );
    if (object.defaultSourceId != null) {
      yield r'defaultSourceId';
      yield serializers.serialize(
        object.defaultSourceId,
        specifiedType: const FullType(String),
      );
    }
    if (object.defaultAssigneeId != null) {
      yield r'defaultAssigneeId';
      yield serializers.serialize(
        object.defaultAssigneeId,
        specifiedType: const FullType.nullable(String),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    ImportCommitRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ImportCommitRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'duplicateStrategy':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(ImportCommitRequestDuplicateStrategyEnum),
          ) as ImportCommitRequestDuplicateStrategyEnum;
          result.duplicateStrategy = valueDes;
          break;
        case r'defaultSourceId':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.defaultSourceId = valueDes;
          break;
        case r'defaultAssigneeId':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.defaultAssigneeId = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ImportCommitRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ImportCommitRequestBuilder();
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


class ImportCommitRequestDuplicateStrategyEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'SKIP')
  static const ImportCommitRequestDuplicateStrategyEnum SKIP = _$importCommitRequestDuplicateStrategyEnum_SKIP;
  @BuiltValueEnumConst(wireName: r'IMPORT_ANYWAY')
  static const ImportCommitRequestDuplicateStrategyEnum IMPORT_ANYWAY = _$importCommitRequestDuplicateStrategyEnum_IMPORT_ANYWAY;

  static Serializer<ImportCommitRequestDuplicateStrategyEnum> get serializer => _$importCommitRequestDuplicateStrategyEnumSerializer;

  const ImportCommitRequestDuplicateStrategyEnum._(String name): super(name);

  static BuiltSet<ImportCommitRequestDuplicateStrategyEnum> get values => _$importCommitRequestDuplicateStrategyEnumValues;
  static ImportCommitRequestDuplicateStrategyEnum valueOf(String name) => _$importCommitRequestDuplicateStrategyEnumValueOf(name);
}

