//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:crm_api/src/model/dashboard_response_site_visits.dart';
import 'package:crm_api/src/model/dashboard_response_new_leads.dart';
import 'package:crm_api/src/model/period.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'dashboard_response.g.dart';

/// DashboardResponse
///
/// Properties:
/// * [period] 
/// * [timezone] 
/// * [activeLeads] - REP-01
/// * [newLeads] 
/// * [dueToday] - REP-03
/// * [overdue] - REP-04
/// * [siteVisits] 
/// * [conversions] - REP-06
/// * [lost] - REP-06
/// * [conversionRate] - REP-07 cohort rate
/// * [firstResponseMinutesMedian] - REP-08
/// * [followUpDisciplineRate] - REP-09
@BuiltValue()
abstract class DashboardResponse implements Built<DashboardResponse, DashboardResponseBuilder> {
  @BuiltValueField(wireName: r'period')
  Period get period;

  @BuiltValueField(wireName: r'timezone')
  String get timezone;

  /// REP-01
  @BuiltValueField(wireName: r'activeLeads')
  int get activeLeads;

  @BuiltValueField(wireName: r'newLeads')
  DashboardResponseNewLeads get newLeads;

  /// REP-03
  @BuiltValueField(wireName: r'dueToday')
  int get dueToday;

  /// REP-04
  @BuiltValueField(wireName: r'overdue')
  int get overdue;

  @BuiltValueField(wireName: r'siteVisits')
  DashboardResponseSiteVisits get siteVisits;

  /// REP-06
  @BuiltValueField(wireName: r'conversions')
  int get conversions;

  /// REP-06
  @BuiltValueField(wireName: r'lost')
  int get lost;

  /// REP-07 cohort rate
  @BuiltValueField(wireName: r'conversionRate')
  num? get conversionRate;

  /// REP-08
  @BuiltValueField(wireName: r'firstResponseMinutesMedian')
  num? get firstResponseMinutesMedian;

  /// REP-09
  @BuiltValueField(wireName: r'followUpDisciplineRate')
  num? get followUpDisciplineRate;

  DashboardResponse._();

  factory DashboardResponse([void updates(DashboardResponseBuilder b)]) = _$DashboardResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(DashboardResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<DashboardResponse> get serializer => _$DashboardResponseSerializer();
}

class _$DashboardResponseSerializer implements PrimitiveSerializer<DashboardResponse> {
  @override
  final Iterable<Type> types = const [DashboardResponse, _$DashboardResponse];

  @override
  final String wireName = r'DashboardResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    DashboardResponse object, {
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
    yield r'activeLeads';
    yield serializers.serialize(
      object.activeLeads,
      specifiedType: const FullType(int),
    );
    yield r'newLeads';
    yield serializers.serialize(
      object.newLeads,
      specifiedType: const FullType(DashboardResponseNewLeads),
    );
    yield r'dueToday';
    yield serializers.serialize(
      object.dueToday,
      specifiedType: const FullType(int),
    );
    yield r'overdue';
    yield serializers.serialize(
      object.overdue,
      specifiedType: const FullType(int),
    );
    yield r'siteVisits';
    yield serializers.serialize(
      object.siteVisits,
      specifiedType: const FullType(DashboardResponseSiteVisits),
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
    yield r'firstResponseMinutesMedian';
    yield object.firstResponseMinutesMedian == null ? null : serializers.serialize(
      object.firstResponseMinutesMedian,
      specifiedType: const FullType.nullable(num),
    );
    yield r'followUpDisciplineRate';
    yield object.followUpDisciplineRate == null ? null : serializers.serialize(
      object.followUpDisciplineRate,
      specifiedType: const FullType.nullable(num),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    DashboardResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required DashboardResponseBuilder result,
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
            specifiedType: const FullType(DashboardResponseNewLeads),
          ) as DashboardResponseNewLeads;
          result.newLeads.replace(valueDes);
          break;
        case r'dueToday':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.dueToday = valueDes;
          break;
        case r'overdue':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.overdue = valueDes;
          break;
        case r'siteVisits':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(DashboardResponseSiteVisits),
          ) as DashboardResponseSiteVisits;
          result.siteVisits.replace(valueDes);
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
        case r'firstResponseMinutesMedian':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(num),
          ) as num?;
          if (valueDes == null) continue;
          result.firstResponseMinutesMedian = valueDes;
          break;
        case r'followUpDisciplineRate':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(num),
          ) as num?;
          if (valueDes == null) continue;
          result.followUpDisciplineRate = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  DashboardResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = DashboardResponseBuilder();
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


