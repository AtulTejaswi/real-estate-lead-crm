// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'period.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$Period extends Period {
  @override
  final Date from;
  @override
  final Date to;

  factory _$Period([void Function(PeriodBuilder)? updates]) =>
      (PeriodBuilder()..update(updates))._build();

  _$Period._({required this.from, required this.to}) : super._();
  @override
  Period rebuild(void Function(PeriodBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  PeriodBuilder toBuilder() => PeriodBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is Period && from == other.from && to == other.to;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, from.hashCode);
    _$hash = $jc(_$hash, to.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'Period')
          ..add('from', from)
          ..add('to', to))
        .toString();
  }
}

class PeriodBuilder implements Builder<Period, PeriodBuilder> {
  _$Period? _$v;

  Date? _from;
  Date? get from => _$this._from;
  set from(Date? from) => _$this._from = from;

  Date? _to;
  Date? get to => _$this._to;
  set to(Date? to) => _$this._to = to;

  PeriodBuilder() {
    Period._defaults(this);
  }

  PeriodBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _from = $v.from;
      _to = $v.to;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(Period other) {
    _$v = other as _$Period;
  }

  @override
  void update(void Function(PeriodBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  Period build() => _build();

  _$Period _build() {
    final _$result =
        _$v ??
        _$Period._(
          from: BuiltValueNullFieldError.checkNotNull(from, r'Period', 'from'),
          to: BuiltValueNullFieldError.checkNotNull(to, r'Period', 'to'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
