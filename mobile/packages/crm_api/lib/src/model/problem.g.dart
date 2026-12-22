// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'problem.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

abstract mixin class ProblemBuilder {
  void replace(Problem other);
  void update(void Function(ProblemBuilder) updates);
  String? get type;
  set type(String? type);

  String? get title;
  set title(String? title);

  int? get status;
  set status(int? status);

  String? get detail;
  set detail(String? detail);

  String? get instance;
  set instance(String? instance);

  String? get code;
  set code(String? code);

  String? get traceId;
  set traceId(String? traceId);
}

class _$$Problem extends $Problem {
  @override
  final String type;
  @override
  final String title;
  @override
  final int status;
  @override
  final String? detail;
  @override
  final String? instance;
  @override
  final String code;
  @override
  final String traceId;

  factory _$$Problem([void Function($ProblemBuilder)? updates]) =>
      ($ProblemBuilder()..update(updates))._build();

  _$$Problem._({
    required this.type,
    required this.title,
    required this.status,
    this.detail,
    this.instance,
    required this.code,
    required this.traceId,
  }) : super._();
  @override
  $Problem rebuild(void Function($ProblemBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  $ProblemBuilder toBuilder() => $ProblemBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is $Problem &&
        type == other.type &&
        title == other.title &&
        status == other.status &&
        detail == other.detail &&
        instance == other.instance &&
        code == other.code &&
        traceId == other.traceId;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, type.hashCode);
    _$hash = $jc(_$hash, title.hashCode);
    _$hash = $jc(_$hash, status.hashCode);
    _$hash = $jc(_$hash, detail.hashCode);
    _$hash = $jc(_$hash, instance.hashCode);
    _$hash = $jc(_$hash, code.hashCode);
    _$hash = $jc(_$hash, traceId.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'$Problem')
          ..add('type', type)
          ..add('title', title)
          ..add('status', status)
          ..add('detail', detail)
          ..add('instance', instance)
          ..add('code', code)
          ..add('traceId', traceId))
        .toString();
  }
}

class $ProblemBuilder
    implements Builder<$Problem, $ProblemBuilder>, ProblemBuilder {
  _$$Problem? _$v;

  String? _type;
  String? get type => _$this._type;
  set type(covariant String? type) => _$this._type = type;

  String? _title;
  String? get title => _$this._title;
  set title(covariant String? title) => _$this._title = title;

  int? _status;
  int? get status => _$this._status;
  set status(covariant int? status) => _$this._status = status;

  String? _detail;
  String? get detail => _$this._detail;
  set detail(covariant String? detail) => _$this._detail = detail;

  String? _instance;
  String? get instance => _$this._instance;
  set instance(covariant String? instance) => _$this._instance = instance;

  String? _code;
  String? get code => _$this._code;
  set code(covariant String? code) => _$this._code = code;

  String? _traceId;
  String? get traceId => _$this._traceId;
  set traceId(covariant String? traceId) => _$this._traceId = traceId;

  $ProblemBuilder() {
    $Problem._defaults(this);
  }

  $ProblemBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _type = $v.type;
      _title = $v.title;
      _status = $v.status;
      _detail = $v.detail;
      _instance = $v.instance;
      _code = $v.code;
      _traceId = $v.traceId;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(covariant $Problem other) {
    _$v = other as _$$Problem;
  }

  @override
  void update(void Function($ProblemBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  $Problem build() => _build();

  _$$Problem _build() {
    final _$result =
        _$v ??
        _$$Problem._(
          type: BuiltValueNullFieldError.checkNotNull(
            type,
            r'$Problem',
            'type',
          ),
          title: BuiltValueNullFieldError.checkNotNull(
            title,
            r'$Problem',
            'title',
          ),
          status: BuiltValueNullFieldError.checkNotNull(
            status,
            r'$Problem',
            'status',
          ),
          detail: detail,
          instance: instance,
          code: BuiltValueNullFieldError.checkNotNull(
            code,
            r'$Problem',
            'code',
          ),
          traceId: BuiltValueNullFieldError.checkNotNull(
            traceId,
            r'$Problem',
            'traceId',
          ),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
