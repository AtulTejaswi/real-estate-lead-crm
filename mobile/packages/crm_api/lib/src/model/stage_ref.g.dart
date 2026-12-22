// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'stage_ref.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$StageRef extends StageRef {
  @override
  final String id;
  @override
  final String name;
  @override
  final StageCategory category;

  factory _$StageRef([void Function(StageRefBuilder)? updates]) =>
      (StageRefBuilder()..update(updates))._build();

  _$StageRef._({required this.id, required this.name, required this.category})
    : super._();
  @override
  StageRef rebuild(void Function(StageRefBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  StageRefBuilder toBuilder() => StageRefBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is StageRef &&
        id == other.id &&
        name == other.name &&
        category == other.category;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, category.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'StageRef')
          ..add('id', id)
          ..add('name', name)
          ..add('category', category))
        .toString();
  }
}

class StageRefBuilder implements Builder<StageRef, StageRefBuilder> {
  _$StageRef? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  StageCategory? _category;
  StageCategory? get category => _$this._category;
  set category(StageCategory? category) => _$this._category = category;

  StageRefBuilder() {
    StageRef._defaults(this);
  }

  StageRefBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _name = $v.name;
      _category = $v.category;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(StageRef other) {
    _$v = other as _$StageRef;
  }

  @override
  void update(void Function(StageRefBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  StageRef build() => _build();

  _$StageRef _build() {
    final _$result =
        _$v ??
        _$StageRef._(
          id: BuiltValueNullFieldError.checkNotNull(id, r'StageRef', 'id'),
          name: BuiltValueNullFieldError.checkNotNull(
            name,
            r'StageRef',
            'name',
          ),
          category: BuiltValueNullFieldError.checkNotNull(
            category,
            r'StageRef',
            'category',
          ),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
