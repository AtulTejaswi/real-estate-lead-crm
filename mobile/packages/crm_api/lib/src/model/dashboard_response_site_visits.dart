//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'dashboard_response_site_visits.g.dart';

/// REP-05
///
/// Properties:
/// * [total] 
/// * [completed] 
/// * [noShow] 
/// * [cancelled] 
/// * [rescheduled] 
/// * [scheduled] 
@BuiltValue()
abstract class DashboardResponseSiteVisits implements Built<DashboardResponseSiteVisits, DashboardResponseSiteVisitsBuilder> {
  @BuiltValueField(wireName: r'total')
  int get total;

  @BuiltValueField(wireName: r'completed')
  int get completed;

  @BuiltValueField(wireName: r'noShow')
  int get noShow;

  @BuiltValueField(wireName: r'cancelled')
  int get cancelled;

  @BuiltValueField(wireName: r'rescheduled')
  int get rescheduled;

  @BuiltValueField(wireName: r'scheduled')
  int get scheduled;

  DashboardResponseSiteVisits._();

  factory DashboardResponseSiteVisits([void updates(DashboardResponseSiteVisitsBuilder b)]) = _$DashboardResponseSiteVisits;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(DashboardResponseSiteVisitsBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<DashboardResponseSiteVisits> get serializer => _$DashboardResponseSiteVisitsSerializer();
}

class _$DashboardResponseSiteVisitsSerializer implements PrimitiveSerializer<DashboardResponseSiteVisits> {
  @override
  final Iterable<Type> types = const [DashboardResponseSiteVisits, _$DashboardResponseSiteVisits];

  @override
  final String wireName = r'DashboardResponseSiteVisits';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    DashboardResponseSiteVisits object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'total';
    yield serializers.serialize(
      object.total,
      specifiedType: const FullType(int),
    );
    yield r'completed';
    yield serializers.serialize(
      object.completed,
      specifiedType: const FullType(int),
    );
    yield r'noShow';
    yield serializers.serialize(
      object.noShow,
      specifiedType: const FullType(int),
    );
    yield r'cancelled';
    yield serializers.serialize(
      object.cancelled,
      specifiedType: const FullType(int),
    );
    yield r'rescheduled';
    yield serializers.serialize(
      object.rescheduled,
      specifiedType: const FullType(int),
    );
    yield r'scheduled';
    yield serializers.serialize(
      object.scheduled,
      specifiedType: const FullType(int),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    DashboardResponseSiteVisits object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required DashboardResponseSiteVisitsBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'total':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.total = valueDes;
          break;
        case r'completed':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.completed = valueDes;
          break;
        case r'noShow':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.noShow = valueDes;
          break;
        case r'cancelled':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.cancelled = valueDes;
          break;
        case r'rescheduled':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.rescheduled = valueDes;
          break;
        case r'scheduled':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.scheduled = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  DashboardResponseSiteVisits deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = DashboardResponseSiteVisitsBuilder();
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


