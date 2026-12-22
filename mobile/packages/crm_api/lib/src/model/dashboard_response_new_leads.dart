//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'dashboard_response_new_leads.g.dart';

/// DashboardResponseNewLeads
///
/// Properties:
/// * [total] - REP-02
/// * [imported] - Created by import in period; included in total
@BuiltValue()
abstract class DashboardResponseNewLeads implements Built<DashboardResponseNewLeads, DashboardResponseNewLeadsBuilder> {
  /// REP-02
  @BuiltValueField(wireName: r'total')
  int get total;

  /// Created by import in period; included in total
  @BuiltValueField(wireName: r'imported')
  int get imported;

  DashboardResponseNewLeads._();

  factory DashboardResponseNewLeads([void updates(DashboardResponseNewLeadsBuilder b)]) = _$DashboardResponseNewLeads;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(DashboardResponseNewLeadsBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<DashboardResponseNewLeads> get serializer => _$DashboardResponseNewLeadsSerializer();
}

class _$DashboardResponseNewLeadsSerializer implements PrimitiveSerializer<DashboardResponseNewLeads> {
  @override
  final Iterable<Type> types = const [DashboardResponseNewLeads, _$DashboardResponseNewLeads];

  @override
  final String wireName = r'DashboardResponseNewLeads';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    DashboardResponseNewLeads object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'total';
    yield serializers.serialize(
      object.total,
      specifiedType: const FullType(int),
    );
    yield r'imported';
    yield serializers.serialize(
      object.imported,
      specifiedType: const FullType(int),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    DashboardResponseNewLeads object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required DashboardResponseNewLeadsBuilder result,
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
        case r'imported':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.imported = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  DashboardResponseNewLeads deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = DashboardResponseNewLeadsBuilder();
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


