// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'stage_order_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$StageOrderRequest extends StageOrderRequest {
  @override
  final BuiltList<String> stageIds;

  factory _$StageOrderRequest([
    void Function(StageOrderRequestBuilder)? updates,
  ]) => (StageOrderRequestBuilder()..update(updates))._build();

  _$StageOrderRequest._({required this.stageIds}) : super._();
  @override
  StageOrderRequest rebuild(void Function(StageOrderRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  StageOrderRequestBuilder toBuilder() =>
      StageOrderRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is StageOrderRequest && stageIds == other.stageIds;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, stageIds.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(
      r'StageOrderRequest',
    )..add('stageIds', stageIds)).toString();
  }
}

class StageOrderRequestBuilder
    implements Builder<StageOrderRequest, StageOrderRequestBuilder> {
  _$StageOrderRequest? _$v;

  ListBuilder<String>? _stageIds;
  ListBuilder<String> get stageIds =>
      _$this._stageIds ??= ListBuilder<String>();
  set stageIds(ListBuilder<String>? stageIds) => _$this._stageIds = stageIds;

  StageOrderRequestBuilder() {
    StageOrderRequest._defaults(this);
  }

  StageOrderRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _stageIds = $v.stageIds.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(StageOrderRequest other) {
    _$v = other as _$StageOrderRequest;
  }

  @override
  void update(void Function(StageOrderRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  StageOrderRequest build() => _build();

  _$StageOrderRequest _build() {
    _$StageOrderRequest _$result;
    try {
      _$result = _$v ?? _$StageOrderRequest._(stageIds: stageIds.build());
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'stageIds';
        stageIds.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
          r'StageOrderRequest',
          _$failedField,
          e.toString(),
        );
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
