//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'trend_point.g.dart';

/// TrendPoint
///
/// Properties:
/// * [month] 
/// * [newLeads] 
/// * [conversions] 
/// * [lost] 
/// * [conversionRate] 
@BuiltValue()
abstract class TrendPoint implements Built<TrendPoint, TrendPointBuilder> {
  @BuiltValueField(wireName: r'month')
  String get month;

  @BuiltValueField(wireName: r'newLeads')
  int get newLeads;

  @BuiltValueField(wireName: r'conversions')
  int get conversions;

  @BuiltValueField(wireName: r'lost')
  int get lost;

  @BuiltValueField(wireName: r'conversionRate')
  num? get conversionRate;

  TrendPoint._();

  factory TrendPoint([void updates(TrendPointBuilder b)]) = _$TrendPoint;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(TrendPointBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<TrendPoint> get serializer => _$TrendPointSerializer();
}

class _$TrendPointSerializer implements PrimitiveSerializer<TrendPoint> {
  @override
  final Iterable<Type> types = const [TrendPoint, _$TrendPoint];

  @override
  final String wireName = r'TrendPoint';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    TrendPoint object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'month';
    yield serializers.serialize(
      object.month,
      specifiedType: const FullType(String),
    );
    yield r'newLeads';
    yield serializers.serialize(
      object.newLeads,
      specifiedType: const FullType(int),
    );
    yield r'conversions';
    yield serializers.serialize(
      object.conversions,
      specifiedType: const FullType(int),
    );
    yield r'lost';
    yield serializers.serialize(
      object.lost,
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
    TrendPoint object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required TrendPointBuilder result,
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
        case r'newLeads':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.newLeads = valueDes;
          break;
        case r'conversions':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.conversions = valueDes;
          break;
        case r'lost':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.lost = valueDes;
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
  TrendPoint deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = TrendPointBuilder();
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


