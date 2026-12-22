//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:crm_api/src/model/trend_point.dart';
import 'package:built_collection/built_collection.dart';
import 'package:crm_api/src/model/period.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'trend_response.g.dart';

/// TrendResponse
///
/// Properties:
/// * [period] 
/// * [timezone] 
/// * [points] 
@BuiltValue()
abstract class TrendResponse implements Built<TrendResponse, TrendResponseBuilder> {
  @BuiltValueField(wireName: r'period')
  Period get period;

  @BuiltValueField(wireName: r'timezone')
  String get timezone;

  @BuiltValueField(wireName: r'points')
  BuiltList<TrendPoint> get points;

  TrendResponse._();

  factory TrendResponse([void updates(TrendResponseBuilder b)]) = _$TrendResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(TrendResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<TrendResponse> get serializer => _$TrendResponseSerializer();
}

class _$TrendResponseSerializer implements PrimitiveSerializer<TrendResponse> {
  @override
  final Iterable<Type> types = const [TrendResponse, _$TrendResponse];

  @override
  final String wireName = r'TrendResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    TrendResponse object, {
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
    yield r'points';
    yield serializers.serialize(
      object.points,
      specifiedType: const FullType(BuiltList, [FullType(TrendPoint)]),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    TrendResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required TrendResponseBuilder result,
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
        case r'points':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(TrendPoint)]),
          ) as BuiltList<TrendPoint>;
          result.points.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  TrendResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = TrendResponseBuilder();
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


