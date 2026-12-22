// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'named_item_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$NamedItemResponse extends NamedItemResponse {
  @override
  final String id;
  @override
  final String name;
  @override
  final bool active;
  @override
  final int? sortOrder;

  factory _$NamedItemResponse([
    void Function(NamedItemResponseBuilder)? updates,
  ]) => (NamedItemResponseBuilder()..update(updates))._build();

  _$NamedItemResponse._({
    required this.id,
    required this.name,
    required this.active,
    this.sortOrder,
  }) : super._();
  @override
  NamedItemResponse rebuild(void Function(NamedItemResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  NamedItemResponseBuilder toBuilder() =>
      NamedItemResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is NamedItemResponse &&
        id == other.id &&
        name == other.name &&
        active == other.active &&
        sortOrder == other.sortOrder;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, active.hashCode);
    _$hash = $jc(_$hash, sortOrder.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'NamedItemResponse')
          ..add('id', id)
          ..add('name', name)
          ..add('active', active)
          ..add('sortOrder', sortOrder))
        .toString();
  }
}

class NamedItemResponseBuilder
    implements Builder<NamedItemResponse, NamedItemResponseBuilder> {
  _$NamedItemResponse? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  bool? _active;
  bool? get active => _$this._active;
  set active(bool? active) => _$this._active = active;

  int? _sortOrder;
  int? get sortOrder => _$this._sortOrder;
  set sortOrder(int? sortOrder) => _$this._sortOrder = sortOrder;

  NamedItemResponseBuilder() {
    NamedItemResponse._defaults(this);
  }

  NamedItemResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _name = $v.name;
      _active = $v.active;
      _sortOrder = $v.sortOrder;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(NamedItemResponse other) {
    _$v = other as _$NamedItemResponse;
  }

  @override
  void update(void Function(NamedItemResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  NamedItemResponse build() => _build();

  _$NamedItemResponse _build() {
    final _$result =
        _$v ??
        _$NamedItemResponse._(
          id: BuiltValueNullFieldError.checkNotNull(
            id,
            r'NamedItemResponse',
            'id',
          ),
          name: BuiltValueNullFieldError.checkNotNull(
            name,
            r'NamedItemResponse',
            'name',
          ),
          active: BuiltValueNullFieldError.checkNotNull(
            active,
            r'NamedItemResponse',
            'active',
          ),
          sortOrder: sortOrder,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
