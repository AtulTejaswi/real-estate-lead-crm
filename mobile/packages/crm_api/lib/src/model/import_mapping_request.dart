//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'import_mapping_request.g.dart';

/// ImportMappingRequest
///
/// Properties:
/// * [columnMapping] - CSV header to lead field name; null skips the column. Allowed target fields are the LeadCreateRequest field names.
@BuiltValue()
abstract class ImportMappingRequest implements Built<ImportMappingRequest, ImportMappingRequestBuilder> {
  /// CSV header to lead field name; null skips the column. Allowed target fields are the LeadCreateRequest field names.
  @BuiltValueField(wireName: r'columnMapping')
  BuiltMap<String, String?> get columnMapping;

  ImportMappingRequest._();

  factory ImportMappingRequest([void updates(ImportMappingRequestBuilder b)]) = _$ImportMappingRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ImportMappingRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ImportMappingRequest> get serializer => _$ImportMappingRequestSerializer();
}

class _$ImportMappingRequestSerializer implements PrimitiveSerializer<ImportMappingRequest> {
  @override
  final Iterable<Type> types = const [ImportMappingRequest, _$ImportMappingRequest];

  @override
  final String wireName = r'ImportMappingRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ImportMappingRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'columnMapping';
    yield serializers.serialize(
      object.columnMapping,
      specifiedType: const FullType(BuiltMap, [FullType(String), FullType.nullable(String)]),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    ImportMappingRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ImportMappingRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'columnMapping':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltMap, [FullType(String), FullType.nullable(String)]),
          ) as BuiltMap<String, String?>;
          result.columnMapping.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ImportMappingRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ImportMappingRequestBuilder();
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


