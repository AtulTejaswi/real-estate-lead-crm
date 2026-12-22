// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bulk_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$BulkRequest extends BulkRequest {
  @override
  final BulkAction action;
  @override
  final BuiltList<String> leadIds;
  @override
  final String? assigneeId;
  @override
  final String? stageId;
  @override
  final BuiltList<String>? tagIds;
  @override
  final String? lostReasonId;
  @override
  final String? reason;

  factory _$BulkRequest([void Function(BulkRequestBuilder)? updates]) =>
      (BulkRequestBuilder()..update(updates))._build();

  _$BulkRequest._({
    required this.action,
    required this.leadIds,
    this.assigneeId,
    this.stageId,
    this.tagIds,
    this.lostReasonId,
    this.reason,
  }) : super._();
  @override
  BulkRequest rebuild(void Function(BulkRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  BulkRequestBuilder toBuilder() => BulkRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is BulkRequest &&
        action == other.action &&
        leadIds == other.leadIds &&
        assigneeId == other.assigneeId &&
        stageId == other.stageId &&
        tagIds == other.tagIds &&
        lostReasonId == other.lostReasonId &&
        reason == other.reason;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, action.hashCode);
    _$hash = $jc(_$hash, leadIds.hashCode);
    _$hash = $jc(_$hash, assigneeId.hashCode);
    _$hash = $jc(_$hash, stageId.hashCode);
    _$hash = $jc(_$hash, tagIds.hashCode);
    _$hash = $jc(_$hash, lostReasonId.hashCode);
    _$hash = $jc(_$hash, reason.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'BulkRequest')
          ..add('action', action)
          ..add('leadIds', leadIds)
          ..add('assigneeId', assigneeId)
          ..add('stageId', stageId)
          ..add('tagIds', tagIds)
          ..add('lostReasonId', lostReasonId)
          ..add('reason', reason))
        .toString();
  }
}

class BulkRequestBuilder implements Builder<BulkRequest, BulkRequestBuilder> {
  _$BulkRequest? _$v;

  BulkAction? _action;
  BulkAction? get action => _$this._action;
  set action(BulkAction? action) => _$this._action = action;

  ListBuilder<String>? _leadIds;
  ListBuilder<String> get leadIds => _$this._leadIds ??= ListBuilder<String>();
  set leadIds(ListBuilder<String>? leadIds) => _$this._leadIds = leadIds;

  String? _assigneeId;
  String? get assigneeId => _$this._assigneeId;
  set assigneeId(String? assigneeId) => _$this._assigneeId = assigneeId;

  String? _stageId;
  String? get stageId => _$this._stageId;
  set stageId(String? stageId) => _$this._stageId = stageId;

  ListBuilder<String>? _tagIds;
  ListBuilder<String> get tagIds => _$this._tagIds ??= ListBuilder<String>();
  set tagIds(ListBuilder<String>? tagIds) => _$this._tagIds = tagIds;

  String? _lostReasonId;
  String? get lostReasonId => _$this._lostReasonId;
  set lostReasonId(String? lostReasonId) => _$this._lostReasonId = lostReasonId;

  String? _reason;
  String? get reason => _$this._reason;
  set reason(String? reason) => _$this._reason = reason;

  BulkRequestBuilder() {
    BulkRequest._defaults(this);
  }

  BulkRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _action = $v.action;
      _leadIds = $v.leadIds.toBuilder();
      _assigneeId = $v.assigneeId;
      _stageId = $v.stageId;
      _tagIds = $v.tagIds?.toBuilder();
      _lostReasonId = $v.lostReasonId;
      _reason = $v.reason;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(BulkRequest other) {
    _$v = other as _$BulkRequest;
  }

  @override
  void update(void Function(BulkRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  BulkRequest build() => _build();

  _$BulkRequest _build() {
    _$BulkRequest _$result;
    try {
      _$result =
          _$v ??
          _$BulkRequest._(
            action: BuiltValueNullFieldError.checkNotNull(
              action,
              r'BulkRequest',
              'action',
            ),
            leadIds: leadIds.build(),
            assigneeId: assigneeId,
            stageId: stageId,
            tagIds: _tagIds?.build(),
            lostReasonId: lostReasonId,
            reason: reason,
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'leadIds';
        leadIds.build();

        _$failedField = 'tagIds';
        _tagIds?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
          r'BulkRequest',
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
