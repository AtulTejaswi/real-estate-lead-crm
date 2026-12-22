// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'conversion_cohort.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ConversionCohort extends ConversionCohort {
  @override
  final String month;
  @override
  final int created;
  @override
  final int won;
  @override
  final num? conversionRate;

  factory _$ConversionCohort([
    void Function(ConversionCohortBuilder)? updates,
  ]) => (ConversionCohortBuilder()..update(updates))._build();

  _$ConversionCohort._({
    required this.month,
    required this.created,
    required this.won,
    this.conversionRate,
  }) : super._();
  @override
  ConversionCohort rebuild(void Function(ConversionCohortBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ConversionCohortBuilder toBuilder() =>
      ConversionCohortBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ConversionCohort &&
        month == other.month &&
        created == other.created &&
        won == other.won &&
        conversionRate == other.conversionRate;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, month.hashCode);
    _$hash = $jc(_$hash, created.hashCode);
    _$hash = $jc(_$hash, won.hashCode);
    _$hash = $jc(_$hash, conversionRate.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ConversionCohort')
          ..add('month', month)
          ..add('created', created)
          ..add('won', won)
          ..add('conversionRate', conversionRate))
        .toString();
  }
}

class ConversionCohortBuilder
    implements Builder<ConversionCohort, ConversionCohortBuilder> {
  _$ConversionCohort? _$v;

  String? _month;
  String? get month => _$this._month;
  set month(String? month) => _$this._month = month;

  int? _created;
  int? get created => _$this._created;
  set created(int? created) => _$this._created = created;

  int? _won;
  int? get won => _$this._won;
  set won(int? won) => _$this._won = won;

  num? _conversionRate;
  num? get conversionRate => _$this._conversionRate;
  set conversionRate(num? conversionRate) =>
      _$this._conversionRate = conversionRate;

  ConversionCohortBuilder() {
    ConversionCohort._defaults(this);
  }

  ConversionCohortBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _month = $v.month;
      _created = $v.created;
      _won = $v.won;
      _conversionRate = $v.conversionRate;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ConversionCohort other) {
    _$v = other as _$ConversionCohort;
  }

  @override
  void update(void Function(ConversionCohortBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ConversionCohort build() => _build();

  _$ConversionCohort _build() {
    final _$result =
        _$v ??
        _$ConversionCohort._(
          month: BuiltValueNullFieldError.checkNotNull(
            month,
            r'ConversionCohort',
            'month',
          ),
          created: BuiltValueNullFieldError.checkNotNull(
            created,
            r'ConversionCohort',
            'created',
          ),
          won: BuiltValueNullFieldError.checkNotNull(
            won,
            r'ConversionCohort',
            'won',
          ),
          conversionRate: conversionRate,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
