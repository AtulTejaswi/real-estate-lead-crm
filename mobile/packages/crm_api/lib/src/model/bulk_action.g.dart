// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bulk_action.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const BulkAction _$ASSIGN = const BulkAction._('ASSIGN');
const BulkAction _$CHANGE_STAGE = const BulkAction._('CHANGE_STAGE');
const BulkAction _$ADD_TAGS = const BulkAction._('ADD_TAGS');
const BulkAction _$REMOVE_TAGS = const BulkAction._('REMOVE_TAGS');

BulkAction _$valueOf(String name) {
  switch (name) {
    case 'ASSIGN':
      return _$ASSIGN;
    case 'CHANGE_STAGE':
      return _$CHANGE_STAGE;
    case 'ADD_TAGS':
      return _$ADD_TAGS;
    case 'REMOVE_TAGS':
      return _$REMOVE_TAGS;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<BulkAction> _$values = BuiltSet<BulkAction>(const <BulkAction>[
  _$ASSIGN,
  _$CHANGE_STAGE,
  _$ADD_TAGS,
  _$REMOVE_TAGS,
]);

class _$BulkActionMeta {
  const _$BulkActionMeta();
  BulkAction get ASSIGN => _$ASSIGN;
  BulkAction get CHANGE_STAGE => _$CHANGE_STAGE;
  BulkAction get ADD_TAGS => _$ADD_TAGS;
  BulkAction get REMOVE_TAGS => _$REMOVE_TAGS;
  BulkAction valueOf(String name) => _$valueOf(name);
  BuiltSet<BulkAction> get values => _$values;
}

mixin _$BulkActionMixin {
  // ignore: non_constant_identifier_names
  _$BulkActionMeta get BulkAction => const _$BulkActionMeta();
}

Serializer<BulkAction> _$bulkActionSerializer = _$BulkActionSerializer();

class _$BulkActionSerializer implements PrimitiveSerializer<BulkAction> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'ASSIGN': 'ASSIGN',
    'CHANGE_STAGE': 'CHANGE_STAGE',
    'ADD_TAGS': 'ADD_TAGS',
    'REMOVE_TAGS': 'REMOVE_TAGS',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'ASSIGN': 'ASSIGN',
    'CHANGE_STAGE': 'CHANGE_STAGE',
    'ADD_TAGS': 'ADD_TAGS',
    'REMOVE_TAGS': 'REMOVE_TAGS',
  };

  @override
  final Iterable<Type> types = const <Type>[BulkAction];
  @override
  final String wireName = 'BulkAction';

  @override
  Object serialize(
    Serializers serializers,
    BulkAction object, {
    FullType specifiedType = FullType.unspecified,
  }) => _toWire[object.name] ?? object.name;

  @override
  BulkAction deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) => BulkAction.valueOf(
    _fromWire[serialized] ?? (serialized is String ? serialized : ''),
  );
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
