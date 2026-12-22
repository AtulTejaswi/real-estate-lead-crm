// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'stage_report_row.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$StageReportRow extends StageReportRow {
  @override
  final String stageId;
  @override
  final String stageName;
  @override
  final StageCategory category;
  @override
  final int leadCount;

  factory _$StageReportRow([void Function(StageReportRowBuilder)? updates]) =>
      (StageReportRowBuilder()..update(updates))._build();

  _$StageReportRow._({
    required this.stageId,
    required this.stageName,
    required this.category,
    required this.leadCount,
  }) : super._();
  @override
  StageReportRow rebuild(void Function(StageReportRowBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  StageReportRowBuilder toBuilder() => StageReportRowBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is StageReportRow &&
        stageId == other.stageId &&
        stageName == other.stageName &&
        category == other.category &&
        leadCount == other.leadCount;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, stageId.hashCode);
    _$hash = $jc(_$hash, stageName.hashCode);
    _$hash = $jc(_$hash, category.hashCode);
    _$hash = $jc(_$hash, leadCount.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'StageReportRow')
          ..add('stageId', stageId)
          ..add('stageName', stageName)
          ..add('category', category)
          ..add('leadCount', leadCount))
        .toString();
  }
}

class StageReportRowBuilder
    implements Builder<StageReportRow, StageReportRowBuilder> {
  _$StageReportRow? _$v;

  String? _stageId;
  String? get stageId => _$this._stageId;
  set stageId(String? stageId) => _$this._stageId = stageId;

  String? _stageName;
  String? get stageName => _$this._stageName;
  set stageName(String? stageName) => _$this._stageName = stageName;

  StageCategory? _category;
  StageCategory? get category => _$this._category;
  set category(StageCategory? category) => _$this._category = category;

  int? _leadCount;
  int? get leadCount => _$this._leadCount;
  set leadCount(int? leadCount) => _$this._leadCount = leadCount;

  StageReportRowBuilder() {
    StageReportRow._defaults(this);
  }

  StageReportRowBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _stageId = $v.stageId;
      _stageName = $v.stageName;
      _category = $v.category;
      _leadCount = $v.leadCount;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(StageReportRow other) {
    _$v = other as _$StageReportRow;
  }

  @override
  void update(void Function(StageReportRowBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  StageReportRow build() => _build();

  _$StageReportRow _build() {
    final _$result =
        _$v ??
        _$StageReportRow._(
          stageId: BuiltValueNullFieldError.checkNotNull(
            stageId,
            r'StageReportRow',
            'stageId',
          ),
          stageName: BuiltValueNullFieldError.checkNotNull(
            stageName,
            r'StageReportRow',
            'stageName',
          ),
          category: BuiltValueNullFieldError.checkNotNull(
            category,
            r'StageReportRow',
            'category',
          ),
          leadCount: BuiltValueNullFieldError.checkNotNull(
            leadCount,
            r'StageReportRow',
            'leadCount',
          ),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
