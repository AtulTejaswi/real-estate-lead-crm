// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'import_validate_response_duplicate_sample_inner.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const ImportValidateResponseDuplicateSampleInnerMatchedOnEnum
_$importValidateResponseDuplicateSampleInnerMatchedOnEnum_PHONE =
    const ImportValidateResponseDuplicateSampleInnerMatchedOnEnum._('PHONE');
const ImportValidateResponseDuplicateSampleInnerMatchedOnEnum
_$importValidateResponseDuplicateSampleInnerMatchedOnEnum_EMAIL =
    const ImportValidateResponseDuplicateSampleInnerMatchedOnEnum._('EMAIL');

ImportValidateResponseDuplicateSampleInnerMatchedOnEnum
_$importValidateResponseDuplicateSampleInnerMatchedOnEnumValueOf(String name) {
  switch (name) {
    case 'PHONE':
      return _$importValidateResponseDuplicateSampleInnerMatchedOnEnum_PHONE;
    case 'EMAIL':
      return _$importValidateResponseDuplicateSampleInnerMatchedOnEnum_EMAIL;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<ImportValidateResponseDuplicateSampleInnerMatchedOnEnum>
_$importValidateResponseDuplicateSampleInnerMatchedOnEnumValues =
    BuiltSet<ImportValidateResponseDuplicateSampleInnerMatchedOnEnum>(
      const <ImportValidateResponseDuplicateSampleInnerMatchedOnEnum>[
        _$importValidateResponseDuplicateSampleInnerMatchedOnEnum_PHONE,
        _$importValidateResponseDuplicateSampleInnerMatchedOnEnum_EMAIL,
      ],
    );

Serializer<ImportValidateResponseDuplicateSampleInnerMatchedOnEnum>
_$importValidateResponseDuplicateSampleInnerMatchedOnEnumSerializer =
    _$ImportValidateResponseDuplicateSampleInnerMatchedOnEnumSerializer();

class _$ImportValidateResponseDuplicateSampleInnerMatchedOnEnumSerializer
    implements
        PrimitiveSerializer<
          ImportValidateResponseDuplicateSampleInnerMatchedOnEnum
        > {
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
    ImportValidateResponseDuplicateSampleInnerMatchedOnEnum,
  ];
  @override
  final String wireName =
      'ImportValidateResponseDuplicateSampleInnerMatchedOnEnum';

  @override
  Object serialize(
    Serializers serializers,
    ImportValidateResponseDuplicateSampleInnerMatchedOnEnum object, {
    FullType specifiedType = FullType.unspecified,
  }) => _toWire[object.name] ?? object.name;

  @override
  ImportValidateResponseDuplicateSampleInnerMatchedOnEnum deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) => ImportValidateResponseDuplicateSampleInnerMatchedOnEnum.valueOf(
    _fromWire[serialized] ?? (serialized is String ? serialized : ''),
  );
}

class _$ImportValidateResponseDuplicateSampleInner
    extends ImportValidateResponseDuplicateSampleInner {
  @override
  final int? rowNumber;
  @override
  final ImportValidateResponseDuplicateSampleInnerMatchedOnEnum? matchedOn;
  @override
  final String? existingLeadNumber;

  factory _$ImportValidateResponseDuplicateSampleInner([
    void Function(ImportValidateResponseDuplicateSampleInnerBuilder)? updates,
  ]) => (ImportValidateResponseDuplicateSampleInnerBuilder()..update(updates))
      ._build();

  _$ImportValidateResponseDuplicateSampleInner._({
    this.rowNumber,
    this.matchedOn,
    this.existingLeadNumber,
  }) : super._();
  @override
  ImportValidateResponseDuplicateSampleInner rebuild(
    void Function(ImportValidateResponseDuplicateSampleInnerBuilder) updates,
  ) => (toBuilder()..update(updates)).build();

  @override
  ImportValidateResponseDuplicateSampleInnerBuilder toBuilder() =>
      ImportValidateResponseDuplicateSampleInnerBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ImportValidateResponseDuplicateSampleInner &&
        rowNumber == other.rowNumber &&
        matchedOn == other.matchedOn &&
        existingLeadNumber == other.existingLeadNumber;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, rowNumber.hashCode);
    _$hash = $jc(_$hash, matchedOn.hashCode);
    _$hash = $jc(_$hash, existingLeadNumber.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(
            r'ImportValidateResponseDuplicateSampleInner',
          )
          ..add('rowNumber', rowNumber)
          ..add('matchedOn', matchedOn)
          ..add('existingLeadNumber', existingLeadNumber))
        .toString();
  }
}

class ImportValidateResponseDuplicateSampleInnerBuilder
    implements
        Builder<
          ImportValidateResponseDuplicateSampleInner,
          ImportValidateResponseDuplicateSampleInnerBuilder
        > {
  _$ImportValidateResponseDuplicateSampleInner? _$v;

  int? _rowNumber;
  int? get rowNumber => _$this._rowNumber;
  set rowNumber(int? rowNumber) => _$this._rowNumber = rowNumber;

  ImportValidateResponseDuplicateSampleInnerMatchedOnEnum? _matchedOn;
  ImportValidateResponseDuplicateSampleInnerMatchedOnEnum? get matchedOn =>
      _$this._matchedOn;
  set matchedOn(
    ImportValidateResponseDuplicateSampleInnerMatchedOnEnum? matchedOn,
  ) => _$this._matchedOn = matchedOn;

  String? _existingLeadNumber;
  String? get existingLeadNumber => _$this._existingLeadNumber;
  set existingLeadNumber(String? existingLeadNumber) =>
      _$this._existingLeadNumber = existingLeadNumber;

  ImportValidateResponseDuplicateSampleInnerBuilder() {
    ImportValidateResponseDuplicateSampleInner._defaults(this);
  }

  ImportValidateResponseDuplicateSampleInnerBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _rowNumber = $v.rowNumber;
      _matchedOn = $v.matchedOn;
      _existingLeadNumber = $v.existingLeadNumber;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ImportValidateResponseDuplicateSampleInner other) {
    _$v = other as _$ImportValidateResponseDuplicateSampleInner;
  }

  @override
  void update(
    void Function(ImportValidateResponseDuplicateSampleInnerBuilder)? updates,
  ) {
    if (updates != null) updates(this);
  }

  @override
  ImportValidateResponseDuplicateSampleInner build() => _build();

  _$ImportValidateResponseDuplicateSampleInner _build() {
    final _$result =
        _$v ??
        _$ImportValidateResponseDuplicateSampleInner._(
          rowNumber: rowNumber,
          matchedOn: matchedOn,
          existingLeadNumber: existingLeadNumber,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
