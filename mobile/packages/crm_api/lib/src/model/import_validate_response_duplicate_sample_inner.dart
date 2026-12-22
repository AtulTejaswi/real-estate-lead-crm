//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'import_validate_response_duplicate_sample_inner.g.dart';

/// ImportValidateResponseDuplicateSampleInner
///
/// Properties:
/// * [rowNumber] 
/// * [matchedOn] 
/// * [existingLeadNumber] 
@BuiltValue()
abstract class ImportValidateResponseDuplicateSampleInner implements Built<ImportValidateResponseDuplicateSampleInner, ImportValidateResponseDuplicateSampleInnerBuilder> {
  @BuiltValueField(wireName: r'rowNumber')
  int? get rowNumber;

  @BuiltValueField(wireName: r'matchedOn')
  ImportValidateResponseDuplicateSampleInnerMatchedOnEnum? get matchedOn;
  // enum matchedOnEnum {  PHONE,  EMAIL,  };

  @BuiltValueField(wireName: r'existingLeadNumber')
  String? get existingLeadNumber;

  ImportValidateResponseDuplicateSampleInner._();

  factory ImportValidateResponseDuplicateSampleInner([void updates(ImportValidateResponseDuplicateSampleInnerBuilder b)]) = _$ImportValidateResponseDuplicateSampleInner;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ImportValidateResponseDuplicateSampleInnerBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ImportValidateResponseDuplicateSampleInner> get serializer => _$ImportValidateResponseDuplicateSampleInnerSerializer();
}

class _$ImportValidateResponseDuplicateSampleInnerSerializer implements PrimitiveSerializer<ImportValidateResponseDuplicateSampleInner> {
  @override
  final Iterable<Type> types = const [ImportValidateResponseDuplicateSampleInner, _$ImportValidateResponseDuplicateSampleInner];

  @override
  final String wireName = r'ImportValidateResponseDuplicateSampleInner';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ImportValidateResponseDuplicateSampleInner object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.rowNumber != null) {
      yield r'rowNumber';
      yield serializers.serialize(
        object.rowNumber,
        specifiedType: const FullType(int),
      );
    }
    if (object.matchedOn != null) {
      yield r'matchedOn';
      yield serializers.serialize(
        object.matchedOn,
        specifiedType: const FullType(ImportValidateResponseDuplicateSampleInnerMatchedOnEnum),
      );
    }
    if (object.existingLeadNumber != null) {
      yield r'existingLeadNumber';
      yield serializers.serialize(
        object.existingLeadNumber,
        specifiedType: const FullType(String),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    ImportValidateResponseDuplicateSampleInner object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ImportValidateResponseDuplicateSampleInnerBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'rowNumber':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.rowNumber = valueDes;
          break;
        case r'matchedOn':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(ImportValidateResponseDuplicateSampleInnerMatchedOnEnum),
          ) as ImportValidateResponseDuplicateSampleInnerMatchedOnEnum?;
          if (valueDes == null) continue;
          result.matchedOn = valueDes;
          break;
        case r'existingLeadNumber':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.existingLeadNumber = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ImportValidateResponseDuplicateSampleInner deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ImportValidateResponseDuplicateSampleInnerBuilder();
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


class ImportValidateResponseDuplicateSampleInnerMatchedOnEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'PHONE')
  static const ImportValidateResponseDuplicateSampleInnerMatchedOnEnum PHONE = _$importValidateResponseDuplicateSampleInnerMatchedOnEnum_PHONE;
  @BuiltValueEnumConst(wireName: r'EMAIL')
  static const ImportValidateResponseDuplicateSampleInnerMatchedOnEnum EMAIL = _$importValidateResponseDuplicateSampleInnerMatchedOnEnum_EMAIL;

  static Serializer<ImportValidateResponseDuplicateSampleInnerMatchedOnEnum> get serializer => _$importValidateResponseDuplicateSampleInnerMatchedOnEnumSerializer;

  const ImportValidateResponseDuplicateSampleInnerMatchedOnEnum._(String name): super(name);

  static BuiltSet<ImportValidateResponseDuplicateSampleInnerMatchedOnEnum> get values => _$importValidateResponseDuplicateSampleInnerMatchedOnEnumValues;
  static ImportValidateResponseDuplicateSampleInnerMatchedOnEnum valueOf(String name) => _$importValidateResponseDuplicateSampleInnerMatchedOnEnumValueOf(name);
}

