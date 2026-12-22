//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:crm_api/src/model/import_job_response.dart';
import 'package:crm_api/src/model/import_row_error.dart';
import 'package:crm_api/src/model/import_validate_response_duplicate_sample_inner.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'import_validate_response.g.dart';

/// ImportValidateResponse
///
/// Properties:
/// * [job] 
/// * [sampleErrors] 
/// * [duplicateSample] 
@BuiltValue()
abstract class ImportValidateResponse implements Built<ImportValidateResponse, ImportValidateResponseBuilder> {
  @BuiltValueField(wireName: r'job')
  ImportJobResponse get job;

  @BuiltValueField(wireName: r'sampleErrors')
  BuiltList<ImportRowError>? get sampleErrors;

  @BuiltValueField(wireName: r'duplicateSample')
  BuiltList<ImportValidateResponseDuplicateSampleInner>? get duplicateSample;

  ImportValidateResponse._();

  factory ImportValidateResponse([void updates(ImportValidateResponseBuilder b)]) = _$ImportValidateResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ImportValidateResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ImportValidateResponse> get serializer => _$ImportValidateResponseSerializer();
}

class _$ImportValidateResponseSerializer implements PrimitiveSerializer<ImportValidateResponse> {
  @override
  final Iterable<Type> types = const [ImportValidateResponse, _$ImportValidateResponse];

  @override
  final String wireName = r'ImportValidateResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ImportValidateResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'job';
    yield serializers.serialize(
      object.job,
      specifiedType: const FullType(ImportJobResponse),
    );
    if (object.sampleErrors != null) {
      yield r'sampleErrors';
      yield serializers.serialize(
        object.sampleErrors,
        specifiedType: const FullType(BuiltList, [FullType(ImportRowError)]),
      );
    }
    if (object.duplicateSample != null) {
      yield r'duplicateSample';
      yield serializers.serialize(
        object.duplicateSample,
        specifiedType: const FullType(BuiltList, [FullType(ImportValidateResponseDuplicateSampleInner)]),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    ImportValidateResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ImportValidateResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'job':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(ImportJobResponse),
          ) as ImportJobResponse;
          result.job.replace(valueDes);
          break;
        case r'sampleErrors':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(BuiltList, [FullType(ImportRowError)]),
          ) as BuiltList<ImportRowError>?;
          if (valueDes == null) continue;
          result.sampleErrors.replace(valueDes);
          break;
        case r'duplicateSample':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(BuiltList, [FullType(ImportValidateResponseDuplicateSampleInner)]),
          ) as BuiltList<ImportValidateResponseDuplicateSampleInner>?;
          if (valueDes == null) continue;
          result.duplicateSample.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ImportValidateResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ImportValidateResponseBuilder();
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


