//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'conversion_cohort.g.dart';

/// ConversionCohort
///
/// Properties:
/// * [month] 
/// * [created] 
/// * [won] 
/// * [conversionRate] 
@BuiltValue()
abstract class ConversionCohort implements Built<ConversionCohort, ConversionCohortBuilder> {
  @BuiltValueField(wireName: r'month')
  String get month;

  @BuiltValueField(wireName: r'created')
  int get created;

  @BuiltValueField(wireName: r'won')
  int get won;

  @BuiltValueField(wireName: r'conversionRate')
  num? get conversionRate;

  ConversionCohort._();

  factory ConversionCohort([void updates(ConversionCohortBuilder b)]) = _$ConversionCohort;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ConversionCohortBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ConversionCohort> get serializer => _$ConversionCohortSerializer();
}

class _$ConversionCohortSerializer implements PrimitiveSerializer<ConversionCohort> {
  @override
  final Iterable<Type> types = const [ConversionCohort, _$ConversionCohort];

  @override
  final String wireName = r'ConversionCohort';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ConversionCohort object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'month';
    yield serializers.serialize(
      object.month,
      specifiedType: const FullType(String),
    );
    yield r'created';
    yield serializers.serialize(
      object.created,
      specifiedType: const FullType(int),
    );
    yield r'won';
    yield serializers.serialize(
      object.won,
      specifiedType: const FullType(int),
    );
    yield r'conversionRate';
    yield object.conversionRate == null ? null : serializers.serialize(
      object.conversionRate,
      specifiedType: const FullType.nullable(num),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    ConversionCohort object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ConversionCohortBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'month':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.month = valueDes;
          break;
        case r'created':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.created = valueDes;
          break;
        case r'won':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.won = valueDes;
          break;
        case r'conversionRate':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(num),
          ) as num?;
          if (valueDes == null) continue;
          result.conversionRate = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ConversionCohort deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ConversionCohortBuilder();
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


