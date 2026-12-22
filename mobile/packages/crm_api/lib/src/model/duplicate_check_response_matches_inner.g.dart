// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'duplicate_check_response_matches_inner.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const DuplicateCheckResponseMatchesInnerMatchedOnEnum
_$duplicateCheckResponseMatchesInnerMatchedOnEnum_PHONE =
    const DuplicateCheckResponseMatchesInnerMatchedOnEnum._('PHONE');
const DuplicateCheckResponseMatchesInnerMatchedOnEnum
_$duplicateCheckResponseMatchesInnerMatchedOnEnum_EMAIL =
    const DuplicateCheckResponseMatchesInnerMatchedOnEnum._('EMAIL');

DuplicateCheckResponseMatchesInnerMatchedOnEnum
_$duplicateCheckResponseMatchesInnerMatchedOnEnumValueOf(String name) {
  switch (name) {
    case 'PHONE':
      return _$duplicateCheckResponseMatchesInnerMatchedOnEnum_PHONE;
    case 'EMAIL':
      return _$duplicateCheckResponseMatchesInnerMatchedOnEnum_EMAIL;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<DuplicateCheckResponseMatchesInnerMatchedOnEnum>
_$duplicateCheckResponseMatchesInnerMatchedOnEnumValues =
    BuiltSet<DuplicateCheckResponseMatchesInnerMatchedOnEnum>(
      const <DuplicateCheckResponseMatchesInnerMatchedOnEnum>[
        _$duplicateCheckResponseMatchesInnerMatchedOnEnum_PHONE,
        _$duplicateCheckResponseMatchesInnerMatchedOnEnum_EMAIL,
      ],
    );

Serializer<DuplicateCheckResponseMatchesInnerMatchedOnEnum>
_$duplicateCheckResponseMatchesInnerMatchedOnEnumSerializer =
    _$DuplicateCheckResponseMatchesInnerMatchedOnEnumSerializer();

class _$DuplicateCheckResponseMatchesInnerMatchedOnEnumSerializer
    implements
        PrimitiveSerializer<DuplicateCheckResponseMatchesInnerMatchedOnEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'PHONE': 'PHONE',
    'EMAIL': 'EMAIL',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'PHONE': 'PHONE',
    'EMAIL': 'EMAIL',
  };

  @override
  final Iterable<Type> types = const <Type>[
    DuplicateCheckResponseMatchesInnerMatchedOnEnum,
  ];
  @override
  final String wireName = 'DuplicateCheckResponseMatchesInnerMatchedOnEnum';

  @override
  Object serialize(
    Serializers serializers,
    DuplicateCheckResponseMatchesInnerMatchedOnEnum object, {
    FullType specifiedType = FullType.unspecified,
  }) => _toWire[object.name] ?? object.name;

  @override
  DuplicateCheckResponseMatchesInnerMatchedOnEnum deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) => DuplicateCheckResponseMatchesInnerMatchedOnEnum.valueOf(
    _fromWire[serialized] ?? (serialized is String ? serialized : ''),
  );
}

class _$DuplicateCheckResponseMatchesInner
    extends DuplicateCheckResponseMatchesInner {
  @override
  final String? leadId;
  @override
  final String? leadNumber;
  @override
  final String? name;
  @override
  final DuplicateCheckResponseMatchesInnerMatchedOnEnum? matchedOn;
  @override
  final String? assignedUserName;

  factory _$DuplicateCheckResponseMatchesInner([
    void Function(DuplicateCheckResponseMatchesInnerBuilder)? updates,
  ]) => (DuplicateCheckResponseMatchesInnerBuilder()..update(updates))._build();

  _$DuplicateCheckResponseMatchesInner._({
    this.leadId,
    this.leadNumber,
    this.name,
    this.matchedOn,
    this.assignedUserName,
  }) : super._();
  @override
  DuplicateCheckResponseMatchesInner rebuild(
    void Function(DuplicateCheckResponseMatchesInnerBuilder) updates,
  ) => (toBuilder()..update(updates)).build();

  @override
  DuplicateCheckResponseMatchesInnerBuilder toBuilder() =>
      DuplicateCheckResponseMatchesInnerBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is DuplicateCheckResponseMatchesInner &&
        leadId == other.leadId &&
        leadNumber == other.leadNumber &&
        name == other.name &&
        matchedOn == other.matchedOn &&
        assignedUserName == other.assignedUserName;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, leadId.hashCode);
    _$hash = $jc(_$hash, leadNumber.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, matchedOn.hashCode);
    _$hash = $jc(_$hash, assignedUserName.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'DuplicateCheckResponseMatchesInner')
          ..add('leadId', leadId)
          ..add('leadNumber', leadNumber)
          ..add('name', name)
          ..add('matchedOn', matchedOn)
          ..add('assignedUserName', assignedUserName))
        .toString();
  }
}

class DuplicateCheckResponseMatchesInnerBuilder
    implements
        Builder<
          DuplicateCheckResponseMatchesInner,
          DuplicateCheckResponseMatchesInnerBuilder
        > {
  _$DuplicateCheckResponseMatchesInner? _$v;

  String? _leadId;
  String? get leadId => _$this._leadId;
  set leadId(String? leadId) => _$this._leadId = leadId;

  String? _leadNumber;
  String? get leadNumber => _$this._leadNumber;
  set leadNumber(String? leadNumber) => _$this._leadNumber = leadNumber;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  DuplicateCheckResponseMatchesInnerMatchedOnEnum? _matchedOn;
  DuplicateCheckResponseMatchesInnerMatchedOnEnum? get matchedOn =>
      _$this._matchedOn;
  set matchedOn(DuplicateCheckResponseMatchesInnerMatchedOnEnum? matchedOn) =>
      _$this._matchedOn = matchedOn;

  String? _assignedUserName;
  String? get assignedUserName => _$this._assignedUserName;
  set assignedUserName(String? assignedUserName) =>
      _$this._assignedUserName = assignedUserName;

  DuplicateCheckResponseMatchesInnerBuilder() {
    DuplicateCheckResponseMatchesInner._defaults(this);
  }

  DuplicateCheckResponseMatchesInnerBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _leadId = $v.leadId;
      _leadNumber = $v.leadNumber;
      _name = $v.name;
      _matchedOn = $v.matchedOn;
      _assignedUserName = $v.assignedUserName;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(DuplicateCheckResponseMatchesInner other) {
    _$v = other as _$DuplicateCheckResponseMatchesInner;
  }

  @override
  void update(
    void Function(DuplicateCheckResponseMatchesInnerBuilder)? updates,
  ) {
    if (updates != null) updates(this);
  }

  @override
  DuplicateCheckResponseMatchesInner build() => _build();

  _$DuplicateCheckResponseMatchesInner _build() {
    final _$result =
        _$v ??
        _$DuplicateCheckResponseMatchesInner._(
          leadId: leadId,
          leadNumber: leadNumber,
          name: name,
          matchedOn: matchedOn,
          assignedUserName: assignedUserName,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
