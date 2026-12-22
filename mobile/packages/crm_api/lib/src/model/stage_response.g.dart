// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'stage_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$StageResponse extends StageResponse {
  @override
  final String id;
  @override
  final String name;
  @override
  final StageCategory category;
  @override
  final int sortOrder;
  @override
  final bool active;
  @override
  final bool requiresLostReason;
  @override
  final int leadCount;

  factory _$StageResponse([void Function(StageResponseBuilder)? updates]) =>
      (StageResponseBuilder()..update(updates))._build();

  _$StageResponse._({
    required this.id,
    required this.name,
    required this.category,
    required this.sortOrder,
    required this.active,
    required this.requiresLostReason,
    required this.leadCount,
  }) : super._();
  @override
  StageResponse rebuild(void Function(StageResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  StageResponseBuilder toBuilder() => StageResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is StageResponse &&
        id == other.id &&
        name == other.name &&
        category == other.category &&
        sortOrder == other.sortOrder &&
        active == other.active &&
        requiresLostReason == other.requiresLostReason &&
        leadCount == other.leadCount;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, category.hashCode);
    _$hash = $jc(_$hash, sortOrder.hashCode);
    _$hash = $jc(_$hash, active.hashCode);
    _$hash = $jc(_$hash, requiresLostReason.hashCode);
    _$hash = $jc(_$hash, leadCount.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'StageResponse')
          ..add('id', id)
          ..add('name', name)
          ..add('category', category)
          ..add('sortOrder', sortOrder)
          ..add('active', active)
          ..add('requiresLostReason', requiresLostReason)
          ..add('leadCount', leadCount))
        .toString();
  }
}

class StageResponseBuilder
    implements Builder<StageResponse, StageResponseBuilder> {
  _$StageResponse? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  StageCategory? _category;
  StageCategory? get category => _$this._category;
  set category(StageCategory? category) => _$this._category = category;

  int? _sortOrder;
  int? get sortOrder => _$this._sortOrder;
  set sortOrder(int? sortOrder) => _$this._sortOrder = sortOrder;

  bool? _active;
  bool? get active => _$this._active;
  set active(bool? active) => _$this._active = active;

  bool? _requiresLostReason;
  bool? get requiresLostReason => _$this._requiresLostReason;
  set requiresLostReason(bool? requiresLostReason) =>
      _$this._requiresLostReason = requiresLostReason;

  int? _leadCount;
  int? get leadCount => _$this._leadCount;
  set leadCount(int? leadCount) => _$this._leadCount = leadCount;

  StageResponseBuilder() {
    StageResponse._defaults(this);
  }

  StageResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _name = $v.name;
      _category = $v.category;
      _sortOrder = $v.sortOrder;
      _active = $v.active;
      _requiresLostReason = $v.requiresLostReason;
      _leadCount = $v.leadCount;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(StageResponse other) {
    _$v = other as _$StageResponse;
  }

  @override
  void update(void Function(StageResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  StageResponse build() => _build();

  _$StageResponse _build() {
    final _$result =
        _$v ??
        _$StageResponse._(
          id: BuiltValueNullFieldError.checkNotNull(id, r'StageResponse', 'id'),
          name: BuiltValueNullFieldError.checkNotNull(
            name,
            r'StageResponse',
            'name',
          ),
          category: BuiltValueNullFieldError.checkNotNull(
            category,
            r'StageResponse',
            'category',
          ),
          sortOrder: BuiltValueNullFieldError.checkNotNull(
            sortOrder,
            r'StageResponse',
            'sortOrder',
          ),
          active: BuiltValueNullFieldError.checkNotNull(
            active,
            r'StageResponse',
            'active',
          ),
          requiresLostReason: BuiltValueNullFieldError.checkNotNull(
            requiresLostReason,
            r'StageResponse',
            'requiresLostReason',
          ),
          leadCount: BuiltValueNullFieldError.checkNotNull(
            leadCount,
            r'StageResponse',
            'leadCount',
          ),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
