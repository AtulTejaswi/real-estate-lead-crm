//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:crm_api/src/model/source_report_row.dart';
import 'package:crm_api/src/model/period.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'source_report_response.g.dart';

/// SourceReportResponse
///
/// Properties:
/// * [period] 
/// * [timezone] 
/// * [items] 
@BuiltValue()
abstract class SourceReportResponse implements Built<SourceReportResponse, SourceReportResponseBuilder> {
  @BuiltValueField(wireName: r'period')
  Period get period;

  @BuiltValueField(wireName: r'timezone')
  String get timezone;

  @BuiltValueField(wireName: r'items')
  BuiltList<SourceReportRow> get items;

  SourceReportResponse._();

  factory SourceReportResponse([void updates(SourceReportResponseBuilder b)]) = _$SourceReportResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(SourceReportResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<SourceReportResponse> get serializer => _$SourceReportResponseSerializer();
}

class _$SourceReportResponseSerializer implements PrimitiveSerializer<SourceReportResponse> {
  @override
  final Iterable<Type> types = const [SourceReportResponse, _$SourceReportResponse];

  @override
  final String wireName = r'SourceReportResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    SourceReportResponse object, {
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
    yield r'items';
    yield serializers.serialize(
      object.items,
      specifiedType: const FullType(BuiltList, [FullType(SourceReportRow)]),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    SourceReportResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required SourceReportResponseBuilder result,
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
        case r'items':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(SourceReportRow)]),
          ) as BuiltList<SourceReportRow>;
          result.items.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  SourceReportResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = SourceReportResponseBuilder();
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


