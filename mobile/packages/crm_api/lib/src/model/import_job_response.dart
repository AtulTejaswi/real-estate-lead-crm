//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:crm_api/src/model/import_job_status.dart';
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'import_job_response.g.dart';

/// ImportJobResponse
///
/// Properties:
/// * [id] 
/// * [status] 
/// * [columnMapping] 
/// * [totalRows] 
/// * [validRows] 
/// * [errorRows] 
/// * [duplicateRows] 
/// * [importedRows] 
/// * [failureReason] 
/// * [errorFileAttachmentId] 
/// * [createdAt] 
/// * [startedAt] 
/// * [finishedAt] 
/// * [version] 
@BuiltValue()
abstract class ImportJobResponse implements Built<ImportJobResponse, ImportJobResponseBuilder> {
  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'status')
  ImportJobStatus get status;
  // enum statusEnum {  UPLOADED,  MAPPED,  VALIDATED,  COMMITTING,  COMPLETED,  FAILED,  CANCELLED,  };

  @BuiltValueField(wireName: r'columnMapping')
  BuiltMap<String, String?>? get columnMapping;

  @BuiltValueField(wireName: r'totalRows')
  int? get totalRows;

  @BuiltValueField(wireName: r'validRows')
  int? get validRows;

  @BuiltValueField(wireName: r'errorRows')
  int? get errorRows;

  @BuiltValueField(wireName: r'duplicateRows')
  int? get duplicateRows;

  @BuiltValueField(wireName: r'importedRows')
  int? get importedRows;

  @BuiltValueField(wireName: r'failureReason')
  String? get failureReason;

  @BuiltValueField(wireName: r'errorFileAttachmentId')
  String? get errorFileAttachmentId;

  @BuiltValueField(wireName: r'createdAt')
  DateTime get createdAt;

  @BuiltValueField(wireName: r'startedAt')
  DateTime? get startedAt;

  @BuiltValueField(wireName: r'finishedAt')
  DateTime? get finishedAt;

  @BuiltValueField(wireName: r'version')
  int get version;

  ImportJobResponse._();

  factory ImportJobResponse([void updates(ImportJobResponseBuilder b)]) = _$ImportJobResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ImportJobResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ImportJobResponse> get serializer => _$ImportJobResponseSerializer();
}

class _$ImportJobResponseSerializer implements PrimitiveSerializer<ImportJobResponse> {
  @override
  final Iterable<Type> types = const [ImportJobResponse, _$ImportJobResponse];

  @override
  final String wireName = r'ImportJobResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ImportJobResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'id';
    yield serializers.serialize(
      object.id,
      specifiedType: const FullType(String),
    );
    yield r'status';
    yield serializers.serialize(
      object.status,
      specifiedType: const FullType(ImportJobStatus),
    );
    if (object.columnMapping != null) {
      yield r'columnMapping';
      yield serializers.serialize(
        object.columnMapping,
        specifiedType: const FullType(BuiltMap, [FullType(String), FullType.nullable(String)]),
      );
    }
    if (object.totalRows != null) {
      yield r'totalRows';
      yield serializers.serialize(
        object.totalRows,
        specifiedType: const FullType.nullable(int),
      );
    }
    if (object.validRows != null) {
      yield r'validRows';
      yield serializers.serialize(
        object.validRows,
        specifiedType: const FullType.nullable(int),
      );
    }
    if (object.errorRows != null) {
      yield r'errorRows';
      yield serializers.serialize(
        object.errorRows,
        specifiedType: const FullType.nullable(int),
      );
    }
    if (object.duplicateRows != null) {
      yield r'duplicateRows';
      yield serializers.serialize(
        object.duplicateRows,
        specifiedType: const FullType.nullable(int),
      );
    }
    if (object.importedRows != null) {
      yield r'importedRows';
      yield serializers.serialize(
        object.importedRows,
        specifiedType: const FullType.nullable(int),
      );
    }
    if (object.failureReason != null) {
      yield r'failureReason';
      yield serializers.serialize(
        object.failureReason,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.errorFileAttachmentId != null) {
      yield r'errorFileAttachmentId';
      yield serializers.serialize(
        object.errorFileAttachmentId,
        specifiedType: const FullType.nullable(String),
      );
    }
    yield r'createdAt';
    yield serializers.serialize(
      object.createdAt,
      specifiedType: const FullType(DateTime),
    );
    if (object.startedAt != null) {
      yield r'startedAt';
      yield serializers.serialize(
        object.startedAt,
        specifiedType: const FullType.nullable(DateTime),
      );
    }
    if (object.finishedAt != null) {
      yield r'finishedAt';
      yield serializers.serialize(
        object.finishedAt,
        specifiedType: const FullType.nullable(DateTime),
      );
    }
    yield r'version';
    yield serializers.serialize(
      object.version,
      specifiedType: const FullType(int),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    ImportJobResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ImportJobResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.id = valueDes;
          break;
        case r'status':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(ImportJobStatus),
          ) as ImportJobStatus;
          result.status = valueDes;
          break;
        case r'columnMapping':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(BuiltMap, [FullType(String), FullType.nullable(String)]),
          ) as BuiltMap<String, String?>?;
          if (valueDes == null) continue;
          result.columnMapping.replace(valueDes);
          break;
        case r'totalRows':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.totalRows = valueDes;
          break;
        case r'validRows':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.validRows = valueDes;
          break;
        case r'errorRows':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.errorRows = valueDes;
          break;
        case r'duplicateRows':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.duplicateRows = valueDes;
          break;
        case r'importedRows':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.importedRows = valueDes;
          break;
        case r'failureReason':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.failureReason = valueDes;
          break;
        case r'errorFileAttachmentId':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.errorFileAttachmentId = valueDes;
          break;
        case r'createdAt':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(DateTime),
          ) as DateTime;
          result.createdAt = valueDes;
          break;
        case r'startedAt':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(DateTime),
          ) as DateTime?;
          if (valueDes == null) continue;
          result.startedAt = valueDes;
          break;
        case r'finishedAt':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(DateTime),
          ) as DateTime?;
          if (valueDes == null) continue;
          result.finishedAt = valueDes;
          break;
        case r'version':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.version = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ImportJobResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ImportJobResponseBuilder();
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


