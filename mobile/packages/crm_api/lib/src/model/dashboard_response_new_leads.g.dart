// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'dashboard_response_new_leads.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$DashboardResponseNewLeads extends DashboardResponseNewLeads {
  @override
  final int total;
  @override
  final int imported;

  factory _$DashboardResponseNewLeads([
    void Function(DashboardResponseNewLeadsBuilder)? updates,
  ]) => (DashboardResponseNewLeadsBuilder()..update(updates))._build();

  _$DashboardResponseNewLeads._({required this.total, required this.imported})
    : super._();
  @override
  DashboardResponseNewLeads rebuild(
    void Function(DashboardResponseNewLeadsBuilder) updates,
  ) => (toBuilder()..update(updates)).build();

  @override
  DashboardResponseNewLeadsBuilder toBuilder() =>
      DashboardResponseNewLeadsBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is DashboardResponseNewLeads &&
        total == other.total &&
        imported == other.imported;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, total.hashCode);
    _$hash = $jc(_$hash, imported.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'DashboardResponseNewLeads')
          ..add('total', total)
          ..add('imported', imported))
        .toString();
  }
}

class DashboardResponseNewLeadsBuilder
    implements
        Builder<DashboardResponseNewLeads, DashboardResponseNewLeadsBuilder> {
  _$DashboardResponseNewLeads? _$v;

  int? _total;
  int? get total => _$this._total;
  set total(int? total) => _$this._total = total;

  int? _imported;
  int? get imported => _$this._imported;
  set imported(int? imported) => _$this._imported = imported;

  DashboardResponseNewLeadsBuilder() {
    DashboardResponseNewLeads._defaults(this);
  }

  DashboardResponseNewLeadsBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _total = $v.total;
      _imported = $v.imported;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(DashboardResponseNewLeads other) {
    _$v = other as _$DashboardResponseNewLeads;
  }

  @override
  void update(void Function(DashboardResponseNewLeadsBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  DashboardResponseNewLeads build() => _build();

  _$DashboardResponseNewLeads _build() {
    final _$result =
        _$v ??
        _$DashboardResponseNewLeads._(
          total: BuiltValueNullFieldError.checkNotNull(
            total,
            r'DashboardResponseNewLeads',
            'total',
          ),
          imported: BuiltValueNullFieldError.checkNotNull(
            imported,
            r'DashboardResponseNewLeads',
            'imported',
          ),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
