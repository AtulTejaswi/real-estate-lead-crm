//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'merge_lead_request.g.dart';

/// MergeLeadRequest
///
/// Properties:
/// * [survivorId] - The lead that is kept. May be the other lead or the path lead; the other one is merged into it
/// * [fieldChoices] - Map of field name to SURVIVOR or SOURCE. Unlisted fields keep the survivor value.
@BuiltValue()
abstract class MergeLeadRequest implements Built<MergeLeadRequest, MergeLeadRequestBuilder> {
  /// The lead that is kept. May be the other lead or the path lead; the other one is merged into it
  @BuiltValueField(wireName: r'survivorId')
  String get survivorId;

  /// Map of field name to SURVIVOR or SOURCE. Unlisted fields keep the survivor value.
  @BuiltValueField(wireName: r'fieldChoices')
  BuiltMap<String, MergeLeadRequestFieldChoicesEnum>? get fieldChoices;
  // enum fieldChoicesEnum {  SURVIVOR,  SOURCE,  };

  MergeLeadRequest._();

  factory MergeLeadRequest([void updates(MergeLeadRequestBuilder b)]) = _$MergeLeadRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(MergeLeadRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<MergeLeadRequest> get serializer => _$MergeLeadRequestSerializer();
}

class _$MergeLeadRequestSerializer implements PrimitiveSerializer<MergeLeadRequest> {
  @override
  final Iterable<Type> types = const [MergeLeadRequest, _$MergeLeadRequest];

  @override
  final String wireName = r'MergeLeadRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    MergeLeadRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'survivorId';
    yield serializers.serialize(
      object.survivorId,
      specifiedType: const FullType(String),
    );
    if (object.fieldChoices != null) {
      yield r'fieldChoices';
      yield serializers.serialize(
        object.fieldChoices,
        specifiedType: const FullType(BuiltMap, [FullType(String), FullType(MergeLeadRequestFieldChoicesEnum)]),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    MergeLeadRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required MergeLeadRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'survivorId':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.survivorId = valueDes;
          break;
        case r'fieldChoices':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(BuiltMap, [FullType(String), FullType(MergeLeadRequestFieldChoicesEnum)]),
          ) as BuiltMap<String, MergeLeadRequestFieldChoicesEnum>?;
          if (valueDes == null) continue;
          result.fieldChoices.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  MergeLeadRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = MergeLeadRequestBuilder();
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


class MergeLeadRequestFieldChoicesEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'SURVIVOR')
  static const MergeLeadRequestFieldChoicesEnum SURVIVOR = _$mergeLeadRequestFieldChoicesEnum_SURVIVOR;
  @BuiltValueEnumConst(wireName: r'SOURCE')
  static const MergeLeadRequestFieldChoicesEnum SOURCE = _$mergeLeadRequestFieldChoicesEnum_SOURCE;

  static Serializer<MergeLeadRequestFieldChoicesEnum> get serializer => _$mergeLeadRequestFieldChoicesEnumSerializer;

  const MergeLeadRequestFieldChoicesEnum._(String name): super(name);

  static BuiltSet<MergeLeadRequestFieldChoicesEnum> get values => _$mergeLeadRequestFieldChoicesEnumValues;
  static MergeLeadRequestFieldChoicesEnum valueOf(String name) => _$mergeLeadRequestFieldChoicesEnumValueOf(name);
}

