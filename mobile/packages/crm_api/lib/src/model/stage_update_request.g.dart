// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'stage_update_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$StageUpdateRequest extends StageUpdateRequest {
  @override
  final String? name;
  @override
  final bool? active;
  @override
  final bool? requiresLostReason;
  @override
  final String? moveLeadsToStageId;

  factory _$StageUpdateRequest([
    void Function(StageUpdateRequestBuilder)? updates,
  ]) => (StageUpdateRequestBuilder()..update(updates))._build();

  _$StageUpdateRequest._({
    this.name,
    this.active,
    this.requiresLostReason,
    this.moveLeadsToStageId,
  }) : super._();
  @override
  StageUpdateRequest rebuild(
    void Function(StageUpdateRequestBuilder) updates,
  ) => (toBuilder()..update(updates)).build();

  @override
  StageUpdateRequestBuilder toBuilder() =>
      StageUpdateRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is StageUpdateRequest &&
        name == other.name &&
        active == other.active &&
        requiresLostReason == other.requiresLostReason &&
        moveLeadsToStageId == other.moveLeadsToStageId;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, active.hashCode);
    _$hash = $jc(_$hash, requiresLostReason.hashCode);
    _$hash = $jc(_$hash, moveLeadsToStageId.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'StageUpdateRequest')
          ..add('name', name)
          ..add('active', active)
          ..add('requiresLostReason', requiresLostReason)
          ..add('moveLeadsToStageId', moveLeadsToStageId))
        .toString();
  }
}

class StageUpdateRequestBuilder
    implements Builder<StageUpdateRequest, StageUpdateRequestBuilder> {
  _$StageUpdateRequest? _$v;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  bool? _active;
  bool? get active => _$this._active;
  set active(bool? active) => _$this._active = active;

  bool? _requiresLostReason;
  bool? get requiresLostReason => _$this._requiresLostReason;
  set requiresLostReason(bool? requiresLostReason) =>
      _$this._requiresLostReason = requiresLostReason;

  String? _moveLeadsToStageId;
  String? get moveLeadsToStageId => _$this._moveLeadsToStageId;
  set moveLeadsToStageId(String? moveLeadsToStageId) =>
      _$this._moveLeadsToStageId = moveLeadsToStageId;

  StageUpdateRequestBuilder() {
    StageUpdateRequest._defaults(this);
  }

  StageUpdateRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _name = $v.name;
      _active = $v.active;
      _requiresLostReason = $v.requiresLostReason;
      _moveLeadsToStageId = $v.moveLeadsToStageId;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(StageUpdateRequest other) {
    _$v = other as _$StageUpdateRequest;
  }

  @override
  void update(void Function(StageUpdateRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  StageUpdateRequest build() => _build();

  _$StageUpdateRequest _build() {
    final _$result =
        _$v ??
        _$StageUpdateRequest._(
          name: name,
          active: active,
          requiresLostReason: requiresLostReason,
          moveLeadsToStageId: moveLeadsToStageId,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
