//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'agent_report_row.g.dart';

/// AgentReportRow
///
/// Properties:
/// * [userId] 
/// * [name] 
/// * [activeLeads] 
/// * [newLeads] 
/// * [followUpsCompleted] 
/// * [followUpDisciplineRate] 
/// * [visitsCompleted] 
/// * [conversions] 
/// * [firstResponseMinutesMedian] 
@BuiltValue()
abstract class AgentReportRow implements Built<AgentReportRow, AgentReportRowBuilder> {
  @BuiltValueField(wireName: r'userId')
  String get userId;

  @BuiltValueField(wireName: r'name')
  String get name;

  @BuiltValueField(wireName: r'activeLeads')
  int get activeLeads;

  @BuiltValueField(wireName: r'newLeads')
  int get newLeads;

  @BuiltValueField(wireName: r'followUpsCompleted')
  int get followUpsCompleted;

  @BuiltValueField(wireName: r'followUpDisciplineRate')
  num? get followUpDisciplineRate;

  @BuiltValueField(wireName: r'visitsCompleted')
  int get visitsCompleted;

  @BuiltValueField(wireName: r'conversions')
  int get conversions;

  @BuiltValueField(wireName: r'firstResponseMinutesMedian')
  num? get firstResponseMinutesMedian;

  AgentReportRow._();

  factory AgentReportRow([void updates(AgentReportRowBuilder b)]) = _$AgentReportRow;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AgentReportRowBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AgentReportRow> get serializer => _$AgentReportRowSerializer();
}

class _$AgentReportRowSerializer implements PrimitiveSerializer<AgentReportRow> {
  @override
  final Iterable<Type> types = const [AgentReportRow, _$AgentReportRow];

  @override
  final String wireName = r'AgentReportRow';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AgentReportRow object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'userId';
    yield serializers.serialize(
      object.userId,
      specifiedType: const FullType(String),
    );
    yield r'name';
    yield serializers.serialize(
      object.name,
      specifiedType: const FullType(String),
    );
    yield r'activeLeads';
    yield serializers.serialize(
      object.activeLeads,
      specifiedType: const FullType(int),
    );
    yield r'newLeads';
    yield serializers.serialize(
      object.newLeads,
      specifiedType: const FullType(int),
    );
    yield r'followUpsCompleted';
    yield serializers.serialize(
      object.followUpsCompleted,
      specifiedType: const FullType(int),
    );
    yield r'followUpDisciplineRate';
    yield object.followUpDisciplineRate == null ? null : serializers.serialize(
      object.followUpDisciplineRate,
      specifiedType: const FullType.nullable(num),
    );
    yield r'visitsCompleted';
    yield serializers.serialize(
      object.visitsCompleted,
      specifiedType: const FullType(int),
    );
    yield r'conversions';
    yield serializers.serialize(
      object.conversions,
      specifiedType: const FullType(int),
    );
    yield r'firstResponseMinutesMedian';
    yield object.firstResponseMinutesMedian == null ? null : serializers.serialize(
      object.firstResponseMinutesMedian,
      specifiedType: const FullType.nullable(num),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    AgentReportRow object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AgentReportRowBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'userId':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.userId = valueDes;
          break;
        case r'name':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.name = valueDes;
          break;
        case r'activeLeads':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.activeLeads = valueDes;
          break;
        case r'newLeads':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.newLeads = valueDes;
          break;
        case r'followUpsCompleted':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.followUpsCompleted = valueDes;
          break;
        case r'followUpDisciplineRate':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(num),
          ) as num?;
          if (valueDes == null) continue;
          result.followUpDisciplineRate = valueDes;
          break;
        case r'visitsCompleted':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.visitsCompleted = valueDes;
          break;
        case r'conversions':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.conversions = valueDes;
          break;
        case r'firstResponseMinutesMedian':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(num),
          ) as num?;
          if (valueDes == null) continue;
          result.firstResponseMinutesMedian = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  AgentReportRow deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AgentReportRowBuilder();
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


