// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'stage_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$StageRequest extends StageRequest {
  @override
  final String name;
  @override
  final StageCategory category;
  @override
  final bool? active;
  @override
  final bool? requiresLostReason;

  factory _$StageRequest([void Function(StageRequestBuilder)? updates]) =>
      (StageRequestBuilder()..update(updates))._build();

  _$StageRequest._({
    required this.name,
    required this.category,
    this.active,
    this.requiresLostReason,
  }) : super._();
  @override
  StageRequest rebuild(void Function(StageRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  StageRequestBuilder toBuilder() => StageRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is StageRequest &&
        name == other.name &&
        category == other.category &&
        active == other.active &&
        requiresLostReason == other.requiresLostReason;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, category.hashCode);
    _$hash = $jc(_$hash, active.hashCode);
    _$hash = $jc(_$hash, requiresLostReason.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'StageRequest')
          ..add('name', name)
          ..add('category', category)
          ..add('active', active)
          ..add('requiresLostReason', requiresLostReason))
        .toString();
  }
}

class StageRequestBuilder
    implements Builder<StageRequest, StageRequestBuilder> {
  _$StageRequest? _$v;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  StageCategory? _category;
  StageCategory? get category => _$this._category;
  set category(StageCategory? category) => _$this._category = category;

  bool? _active;
  bool? get active => _$this._active;
  set active(bool? active) => _$this._active = active;

  bool? _requiresLostReason;
  bool? get requiresLostReason => _$this._requiresLostReason;
  set requiresLostReason(bool? requiresLostReason) =>
      _$this._requiresLostReason = requiresLostReason;

  StageRequestBuilder() {
    StageRequest._defaults(this);
  }

  StageRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _name = $v.name;
      _category = $v.category;
      _active = $v.active;
      _requiresLostReason = $v.requiresLostReason;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(StageRequest other) {
    _$v = other as _$StageRequest;
  }

  @override
  void update(void Function(StageRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  StageRequest build() => _build();

  _$StageRequest _build() {
    final _$result =
        _$v ??
        _$StageRequest._(
          name: BuiltValueNullFieldError.checkNotNull(
            name,
            r'StageRequest',
            'name',
          ),
          category: BuiltValueNullFieldError.checkNotNull(
            category,
            r'StageRequest',
            'category',
          ),
          active: active,
          requiresLostReason: requiresLostReason,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
