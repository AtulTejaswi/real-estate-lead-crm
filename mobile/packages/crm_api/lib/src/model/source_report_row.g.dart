// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'source_report_row.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$SourceReportRow extends SourceReportRow {
  @override
  final String? sourceId;
  @override
  final String sourceName;
  @override
  final int newLeads;
  @override
  final int conversions;
  @override
  final int lost;
  @override
  final num? conversionRate;

  factory _$SourceReportRow([void Function(SourceReportRowBuilder)? updates]) =>
      (SourceReportRowBuilder()..update(updates))._build();

  _$SourceReportRow._({
    this.sourceId,
    required this.sourceName,
    required this.newLeads,
    required this.conversions,
    required this.lost,
    this.conversionRate,
  }) : super._();
  @override
  SourceReportRow rebuild(void Function(SourceReportRowBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  SourceReportRowBuilder toBuilder() => SourceReportRowBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is SourceReportRow &&
        sourceId == other.sourceId &&
        sourceName == other.sourceName &&
        newLeads == other.newLeads &&
        conversions == other.conversions &&
        lost == other.lost &&
        conversionRate == other.conversionRate;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, sourceId.hashCode);
    _$hash = $jc(_$hash, sourceName.hashCode);
    _$hash = $jc(_$hash, newLeads.hashCode);
    _$hash = $jc(_$hash, conversions.hashCode);
    _$hash = $jc(_$hash, lost.hashCode);
    _$hash = $jc(_$hash, conversionRate.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'SourceReportRow')
          ..add('sourceId', sourceId)
          ..add('sourceName', sourceName)
          ..add('newLeads', newLeads)
          ..add('conversions', conversions)
          ..add('lost', lost)
          ..add('conversionRate', conversionRate))
        .toString();
  }
}

class SourceReportRowBuilder
    implements Builder<SourceReportRow, SourceReportRowBuilder> {
  _$SourceReportRow? _$v;

  String? _sourceId;
  String? get sourceId => _$this._sourceId;
  set sourceId(String? sourceId) => _$this._sourceId = sourceId;

  String? _sourceName;
  String? get sourceName => _$this._sourceName;
  set sourceName(String? sourceName) => _$this._sourceName = sourceName;

  int? _newLeads;
  int? get newLeads => _$this._newLeads;
  set newLeads(int? newLeads) => _$this._newLeads = newLeads;

  int? _conversions;
  int? get conversions => _$this._conversions;
  set conversions(int? conversions) => _$this._conversions = conversions;

  int? _lost;
  int? get lost => _$this._lost;
  set lost(int? lost) => _$this._lost = lost;

  num? _conversionRate;
  num? get conversionRate => _$this._conversionRate;
  set conversionRate(num? conversionRate) =>
      _$this._conversionRate = conversionRate;

  SourceReportRowBuilder() {
    SourceReportRow._defaults(this);
  }

  SourceReportRowBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _sourceId = $v.sourceId;
      _sourceName = $v.sourceName;
      _newLeads = $v.newLeads;
      _conversions = $v.conversions;
      _lost = $v.lost;
      _conversionRate = $v.conversionRate;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(SourceReportRow other) {
    _$v = other as _$SourceReportRow;
  }

  @override
  void update(void Function(SourceReportRowBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  SourceReportRow build() => _build();

  _$SourceReportRow _build() {
    final _$result =
        _$v ??
        _$SourceReportRow._(
          sourceId: sourceId,
          sourceName: BuiltValueNullFieldError.checkNotNull(
            sourceName,
            r'SourceReportRow',
            'sourceName',
          ),
          newLeads: BuiltValueNullFieldError.checkNotNull(
            newLeads,
            r'SourceReportRow',
            'newLeads',
          ),
          conversions: BuiltValueNullFieldError.checkNotNull(
            conversions,
            r'SourceReportRow',
            'conversions',
          ),
          lost: BuiltValueNullFieldError.checkNotNull(
            lost,
            r'SourceReportRow',
            'lost',
          ),
          conversionRate: conversionRate,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
