// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'lead_ref.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$LeadRef extends LeadRef {
  @override
  final String id;
  @override
  final String name;
  @override
  final String leadNumber;

  factory _$LeadRef([void Function(LeadRefBuilder)? updates]) =>
      (LeadRefBuilder()..update(updates))._build();

  _$LeadRef._({required this.id, required this.name, required this.leadNumber})
    : super._();
  @override
  LeadRef rebuild(void Function(LeadRefBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  LeadRefBuilder toBuilder() => LeadRefBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is LeadRef &&
        id == other.id &&
        name == other.name &&
        leadNumber == other.leadNumber;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, leadNumber.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'LeadRef')
          ..add('id', id)
          ..add('name', name)
          ..add('leadNumber', leadNumber))
        .toString();
  }
}

class LeadRefBuilder implements Builder<LeadRef, LeadRefBuilder> {
  _$LeadRef? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  String? _leadNumber;
  String? get leadNumber => _$this._leadNumber;
  set leadNumber(String? leadNumber) => _$this._leadNumber = leadNumber;

  LeadRefBuilder() {
    LeadRef._defaults(this);
  }

  LeadRefBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _name = $v.name;
      _leadNumber = $v.leadNumber;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(LeadRef other) {
    _$v = other as _$LeadRef;
  }

  @override
  void update(void Function(LeadRefBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  LeadRef build() => _build();

  _$LeadRef _build() {
    final _$result =
        _$v ??
        _$LeadRef._(
          id: BuiltValueNullFieldError.checkNotNull(id, r'LeadRef', 'id'),
          name: BuiltValueNullFieldError.checkNotNull(name, r'LeadRef', 'name'),
          leadNumber: BuiltValueNullFieldError.checkNotNull(
            leadNumber,
            r'LeadRef',
            'leadNumber',
          ),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
