//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'source_report_row.g.dart';

/// SourceReportRow
///
/// Properties:
/// * [sourceId] 
/// * [sourceName] 
/// * [newLeads] 
/// * [conversions] 
/// * [lost] 
/// * [conversionRate] 
@BuiltValue()
abstract class SourceReportRow implements Built<SourceReportRow, SourceReportRowBuilder> {
  @BuiltValueField(wireName: r'sourceId')
  String? get sourceId;

  @BuiltValueField(wireName: r'sourceName')
  String get sourceName;

  @BuiltValueField(wireName: r'newLeads')
  int get newLeads;

  @BuiltValueField(wireName: r'conversions')
  int get conversions;

  @BuiltValueField(wireName: r'lost')
  int get lost;

  @BuiltValueField(wireName: r'conversionRate')
  num? get conversionRate;

  SourceReportRow._();

  factory SourceReportRow([void updates(SourceReportRowBuilder b)]) = _$SourceReportRow;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(SourceReportRowBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<SourceReportRow> get serializer => _$SourceReportRowSerializer();
}

class _$SourceReportRowSerializer implements PrimitiveSerializer<SourceReportRow> {
  @override
  final Iterable<Type> types = const [SourceReportRow, _$SourceReportRow];

  @override
  final String wireName = r'SourceReportRow';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    SourceReportRow object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'sourceId';
    yield object.sourceId == null ? null : serializers.serialize(
      object.sourceId,
      specifiedType: const FullType.nullable(String),
    );
    yield r'sourceName';
    yield serializers.serialize(
      object.sourceName,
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
    SourceReportRow object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required SourceReportRowBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'sourceId':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.sourceId = valueDes;
          break;
        case r'sourceName':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.sourceName = valueDes;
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
  SourceReportRow deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = SourceReportRowBuilder();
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


