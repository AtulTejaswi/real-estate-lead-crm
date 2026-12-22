//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:crm_api/src/model/export_resource.dart';
import 'package:built_value/json_object.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'export_create_request.g.dart';

/// ExportCreateRequest
///
/// Properties:
/// * [resource] 
/// * [filters] - Same filter fields as the matching list endpoint; scope is applied on the server
/// * [sort] 
@BuiltValue()
abstract class ExportCreateRequest implements Built<ExportCreateRequest, ExportCreateRequestBuilder> {
  @BuiltValueField(wireName: r'resource')
  ExportResource get resource;
  // enum resourceEnum {  LEADS,  FOLLOW_UPS,  SITE_VISITS,  };

  /// Same filter fields as the matching list endpoint; scope is applied on the server
  @BuiltValueField(wireName: r'filters')
  BuiltMap<String, JsonObject?>? get filters;

  @BuiltValueField(wireName: r'sort')
  String? get sort;

  ExportCreateRequest._();

  factory ExportCreateRequest([void updates(ExportCreateRequestBuilder b)]) = _$ExportCreateRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ExportCreateRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ExportCreateRequest> get serializer => _$ExportCreateRequestSerializer();
}

class _$ExportCreateRequestSerializer implements PrimitiveSerializer<ExportCreateRequest> {
  @override
  final Iterable<Type> types = const [ExportCreateRequest, _$ExportCreateRequest];

  @override
  final String wireName = r'ExportCreateRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ExportCreateRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'resource';
    yield serializers.serialize(
      object.resource,
      specifiedType: const FullType(ExportResource),
    );
    if (object.filters != null) {
      yield r'filters';
      yield serializers.serialize(
        object.filters,
        specifiedType: const FullType(BuiltMap, [FullType(String), FullType.nullable(JsonObject)]),
      );
    }
    if (object.sort != null) {
      yield r'sort';
      yield serializers.serialize(
        object.sort,
        specifiedType: const FullType(String),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    ExportCreateRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ExportCreateRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'resource':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(ExportResource),
          ) as ExportResource;
          result.resource = valueDes;
          break;
        case r'filters':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(BuiltMap, [FullType(String), FullType.nullable(JsonObject)]),
          ) as BuiltMap<String, JsonObject?>?;
          if (valueDes == null) continue;
          result.filters.replace(valueDes);
          break;
        case r'sort':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.sort = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ExportCreateRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ExportCreateRequestBuilder();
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


