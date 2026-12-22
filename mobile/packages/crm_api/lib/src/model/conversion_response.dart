//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:crm_api/src/model/conversion_cohort.dart';
import 'package:crm_api/src/model/period.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'conversion_response.g.dart';

/// ConversionResponse
///
/// Properties:
/// * [period] 
/// * [timezone] 
/// * [cohorts] 
@BuiltValue()
abstract class ConversionResponse implements Built<ConversionResponse, ConversionResponseBuilder> {
  @BuiltValueField(wireName: r'period')
  Period get period;

  @BuiltValueField(wireName: r'timezone')
  String get timezone;

  @BuiltValueField(wireName: r'cohorts')
  BuiltList<ConversionCohort> get cohorts;

  ConversionResponse._();

  factory ConversionResponse([void updates(ConversionResponseBuilder b)]) = _$ConversionResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ConversionResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ConversionResponse> get serializer => _$ConversionResponseSerializer();
}

class _$ConversionResponseSerializer implements PrimitiveSerializer<ConversionResponse> {
  @override
  final Iterable<Type> types = const [ConversionResponse, _$ConversionResponse];

  @override
  final String wireName = r'ConversionResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ConversionResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'period';
    yield serializers.serialize(
      object.period,
      specifiedType: const FullType(Period),
    );
    yield r'timezone';
    yield serializers.serialize(
      object.timezone,
      specifiedType: const FullType(String),
    );
    yield r'cohorts';
    yield serializers.serialize(
      object.cohorts,
      specifiedType: const FullType(BuiltList, [FullType(ConversionCohort)]),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    ConversionResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ConversionResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'period':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Period),
          ) as Period;
          result.period.replace(valueDes);
          break;
        case r'timezone':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.timezone = valueDes;
          break;
        case r'cohorts':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(ConversionCohort)]),
          ) as BuiltList<ConversionCohort>;
          result.cohorts.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ConversionResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ConversionResponseBuilder();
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


