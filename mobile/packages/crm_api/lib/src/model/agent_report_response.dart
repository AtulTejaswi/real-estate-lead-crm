//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:crm_api/src/model/agent_report_row.dart';
import 'package:crm_api/src/model/period.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'agent_report_response.g.dart';

/// AgentReportResponse
///
/// Properties:
/// * [period] 
/// * [timezone] 
/// * [items] 
@BuiltValue()
abstract class AgentReportResponse implements Built<AgentReportResponse, AgentReportResponseBuilder> {
  @BuiltValueField(wireName: r'period')
  Period get period;

  @BuiltValueField(wireName: r'timezone')
  String get timezone;

  @BuiltValueField(wireName: r'items')
  BuiltList<AgentReportRow> get items;

  AgentReportResponse._();

  factory AgentReportResponse([void updates(AgentReportResponseBuilder b)]) = _$AgentReportResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AgentReportResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AgentReportResponse> get serializer => _$AgentReportResponseSerializer();
}

class _$AgentReportResponseSerializer implements PrimitiveSerializer<AgentReportResponse> {
  @override
  final Iterable<Type> types = const [AgentReportResponse, _$AgentReportResponse];

  @override
  final String wireName = r'AgentReportResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AgentReportResponse object, {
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
      specifiedType: const FullType(BuiltList, [FullType(AgentReportRow)]),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    AgentReportResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AgentReportResponseBuilder result,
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
            specifiedType: const FullType(BuiltList, [FullType(AgentReportRow)]),
          ) as BuiltList<AgentReportRow>;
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
  AgentReportResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AgentReportResponseBuilder();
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


