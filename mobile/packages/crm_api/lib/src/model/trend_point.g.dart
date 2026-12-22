// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'trend_point.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$TrendPoint extends TrendPoint {
  @override
  final String month;
  @override
  final int newLeads;
  @override
  final int conversions;
  @override
  final int lost;
  @override
  final num? conversionRate;

  factory _$TrendPoint([void Function(TrendPointBuilder)? updates]) =>
      (TrendPointBuilder()..update(updates))._build();

  _$TrendPoint._({
    required this.month,
    required this.newLeads,
    required this.conversions,
    required this.lost,
    this.conversionRate,
  }) : super._();
  @override
  TrendPoint rebuild(void Function(TrendPointBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  TrendPointBuilder toBuilder() => TrendPointBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is TrendPoint &&
        month == other.month &&
        newLeads == other.newLeads &&
        conversions == other.conversions &&
        lost == other.lost &&
        conversionRate == other.conversionRate;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, month.hashCode);
    _$hash = $jc(_$hash, newLeads.hashCode);
    _$hash = $jc(_$hash, conversions.hashCode);
    _$hash = $jc(_$hash, lost.hashCode);
    _$hash = $jc(_$hash, conversionRate.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'TrendPoint')
          ..add('month', month)
          ..add('newLeads', newLeads)
          ..add('conversions', conversions)
          ..add('lost', lost)
          ..add('conversionRate', conversionRate))
        .toString();
  }
}

class TrendPointBuilder implements Builder<TrendPoint, TrendPointBuilder> {
  _$TrendPoint? _$v;

  String? _month;
  String? get month => _$this._month;
  set month(String? month) => _$this._month = month;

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

  TrendPointBuilder() {
    TrendPoint._defaults(this);
  }

  TrendPointBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _month = $v.month;
      _newLeads = $v.newLeads;
      _conversions = $v.conversions;
      _lost = $v.lost;
      _conversionRate = $v.conversionRate;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(TrendPoint other) {
    _$v = other as _$TrendPoint;
  }

  @override
  void update(void Function(TrendPointBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  TrendPoint build() => _build();

  _$TrendPoint _build() {
    final _$result =
        _$v ??
        _$TrendPoint._(
          month: BuiltValueNullFieldError.checkNotNull(
            month,
            r'TrendPoint',
            'month',
          ),
          newLeads: BuiltValueNullFieldError.checkNotNull(
            newLeads,
            r'TrendPoint',
            'newLeads',
          ),
          conversions: BuiltValueNullFieldError.checkNotNull(
            conversions,
            r'TrendPoint',
            'conversions',
          ),
          lost: BuiltValueNullFieldError.checkNotNull(
            lost,
            r'TrendPoint',
            'lost',
          ),
          conversionRate: conversionRate,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
