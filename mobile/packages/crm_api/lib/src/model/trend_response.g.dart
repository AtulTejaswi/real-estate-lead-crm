// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'trend_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$TrendResponse extends TrendResponse {
  @override
  final Period period;
  @override
  final String timezone;
  @override
  final BuiltList<TrendPoint> points;

  factory _$TrendResponse([void Function(TrendResponseBuilder)? updates]) =>
      (TrendResponseBuilder()..update(updates))._build();

  _$TrendResponse._({
    required this.period,
    required this.timezone,
    required this.points,
  }) : super._();
  @override
  TrendResponse rebuild(void Function(TrendResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  TrendResponseBuilder toBuilder() => TrendResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is TrendResponse &&
        period == other.period &&
        timezone == other.timezone &&
        points == other.points;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, period.hashCode);
    _$hash = $jc(_$hash, timezone.hashCode);
    _$hash = $jc(_$hash, points.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'TrendResponse')
          ..add('period', period)
          ..add('timezone', timezone)
          ..add('points', points))
        .toString();
  }
}

class TrendResponseBuilder
    implements Builder<TrendResponse, TrendResponseBuilder> {
  _$TrendResponse? _$v;

  PeriodBuilder? _period;
  PeriodBuilder get period => _$this._period ??= PeriodBuilder();
  set period(PeriodBuilder? period) => _$this._period = period;

  String? _timezone;
  String? get timezone => _$this._timezone;
  set timezone(String? timezone) => _$this._timezone = timezone;

  ListBuilder<TrendPoint>? _points;
  ListBuilder<TrendPoint> get points =>
      _$this._points ??= ListBuilder<TrendPoint>();
  set points(ListBuilder<TrendPoint>? points) => _$this._points = points;

  TrendResponseBuilder() {
    TrendResponse._defaults(this);
  }

  TrendResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _period = $v.period.toBuilder();
      _timezone = $v.timezone;
      _points = $v.points.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(TrendResponse other) {
    _$v = other as _$TrendResponse;
  }

  @override
  void update(void Function(TrendResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  TrendResponse build() => _build();

  _$TrendResponse _build() {
    _$TrendResponse _$result;
    try {
      _$result =
          _$v ??
          _$TrendResponse._(
            period: period.build(),
            timezone: BuiltValueNullFieldError.checkNotNull(
              timezone,
              r'TrendResponse',
              'timezone',
            ),
            points: points.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'period';
        period.build();

        _$failedField = 'points';
        points.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
          r'TrendResponse',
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
