// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'conversion_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ConversionResponse extends ConversionResponse {
  @override
  final Period period;
  @override
  final String timezone;
  @override
  final BuiltList<ConversionCohort> cohorts;

  factory _$ConversionResponse([
    void Function(ConversionResponseBuilder)? updates,
  ]) => (ConversionResponseBuilder()..update(updates))._build();

  _$ConversionResponse._({
    required this.period,
    required this.timezone,
    required this.cohorts,
  }) : super._();
  @override
  ConversionResponse rebuild(
    void Function(ConversionResponseBuilder) updates,
  ) => (toBuilder()..update(updates)).build();

  @override
  ConversionResponseBuilder toBuilder() =>
      ConversionResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ConversionResponse &&
        period == other.period &&
        timezone == other.timezone &&
        cohorts == other.cohorts;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, period.hashCode);
    _$hash = $jc(_$hash, timezone.hashCode);
    _$hash = $jc(_$hash, cohorts.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ConversionResponse')
          ..add('period', period)
          ..add('timezone', timezone)
          ..add('cohorts', cohorts))
        .toString();
  }
}

class ConversionResponseBuilder
    implements Builder<ConversionResponse, ConversionResponseBuilder> {
  _$ConversionResponse? _$v;

  PeriodBuilder? _period;
  PeriodBuilder get period => _$this._period ??= PeriodBuilder();
  set period(PeriodBuilder? period) => _$this._period = period;

  String? _timezone;
  String? get timezone => _$this._timezone;
  set timezone(String? timezone) => _$this._timezone = timezone;

  ListBuilder<ConversionCohort>? _cohorts;
  ListBuilder<ConversionCohort> get cohorts =>
      _$this._cohorts ??= ListBuilder<ConversionCohort>();
  set cohorts(ListBuilder<ConversionCohort>? cohorts) =>
      _$this._cohorts = cohorts;

  ConversionResponseBuilder() {
    ConversionResponse._defaults(this);
  }

  ConversionResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _period = $v.period.toBuilder();
      _timezone = $v.timezone;
      _cohorts = $v.cohorts.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ConversionResponse other) {
    _$v = other as _$ConversionResponse;
  }

  @override
  void update(void Function(ConversionResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ConversionResponse build() => _build();

  _$ConversionResponse _build() {
    _$ConversionResponse _$result;
    try {
      _$result =
          _$v ??
          _$ConversionResponse._(
            period: period.build(),
            timezone: BuiltValueNullFieldError.checkNotNull(
              timezone,
              r'ConversionResponse',
              'timezone',
            ),
            cohorts: cohorts.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'period';
        period.build();

        _$failedField = 'cohorts';
        cohorts.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
          r'ConversionResponse',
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
