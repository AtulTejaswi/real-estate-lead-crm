// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'import_row_error.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ImportRowError extends ImportRowError {
  @override
  final int rowNumber;
  @override
  final String? columnName;
  @override
  final String code;
  @override
  final String message;

  factory _$ImportRowError([void Function(ImportRowErrorBuilder)? updates]) =>
      (ImportRowErrorBuilder()..update(updates))._build();

  _$ImportRowError._({
    required this.rowNumber,
    this.columnName,
    required this.code,
    required this.message,
  }) : super._();
  @override
  ImportRowError rebuild(void Function(ImportRowErrorBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ImportRowErrorBuilder toBuilder() => ImportRowErrorBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ImportRowError &&
        rowNumber == other.rowNumber &&
        columnName == other.columnName &&
        code == other.code &&
        message == other.message;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, rowNumber.hashCode);
    _$hash = $jc(_$hash, columnName.hashCode);
    _$hash = $jc(_$hash, code.hashCode);
    _$hash = $jc(_$hash, message.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ImportRowError')
          ..add('rowNumber', rowNumber)
          ..add('columnName', columnName)
          ..add('code', code)
          ..add('message', message))
        .toString();
  }
}

class ImportRowErrorBuilder
    implements Builder<ImportRowError, ImportRowErrorBuilder> {
  _$ImportRowError? _$v;

  int? _rowNumber;
  int? get rowNumber => _$this._rowNumber;
  set rowNumber(int? rowNumber) => _$this._rowNumber = rowNumber;

  String? _columnName;
  String? get columnName => _$this._columnName;
  set columnName(String? columnName) => _$this._columnName = columnName;

  String? _code;
  String? get code => _$this._code;
  set code(String? code) => _$this._code = code;

  String? _message;
  String? get message => _$this._message;
  set message(String? message) => _$this._message = message;

  ImportRowErrorBuilder() {
    ImportRowError._defaults(this);
  }

  ImportRowErrorBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _rowNumber = $v.rowNumber;
      _columnName = $v.columnName;
      _code = $v.code;
      _message = $v.message;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ImportRowError other) {
    _$v = other as _$ImportRowError;
  }

  @override
  void update(void Function(ImportRowErrorBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ImportRowError build() => _build();

  _$ImportRowError _build() {
    final _$result =
        _$v ??
        _$ImportRowError._(
          rowNumber: BuiltValueNullFieldError.checkNotNull(
            rowNumber,
            r'ImportRowError',
            'rowNumber',
          ),
          columnName: columnName,
          code: BuiltValueNullFieldError.checkNotNull(
            code,
            r'ImportRowError',
            'code',
          ),
          message: BuiltValueNullFieldError.checkNotNull(
            message,
            r'ImportRowError',
            'message',
          ),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
