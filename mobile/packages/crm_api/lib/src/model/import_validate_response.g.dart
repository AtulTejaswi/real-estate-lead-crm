// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'import_validate_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ImportValidateResponse extends ImportValidateResponse {
  @override
  final ImportJobResponse job;
  @override
  final BuiltList<ImportRowError>? sampleErrors;
  @override
  final BuiltList<ImportValidateResponseDuplicateSampleInner>? duplicateSample;

  factory _$ImportValidateResponse([
    void Function(ImportValidateResponseBuilder)? updates,
  ]) => (ImportValidateResponseBuilder()..update(updates))._build();

  _$ImportValidateResponse._({
    required this.job,
    this.sampleErrors,
    this.duplicateSample,
  }) : super._();
  @override
  ImportValidateResponse rebuild(
    void Function(ImportValidateResponseBuilder) updates,
  ) => (toBuilder()..update(updates)).build();

  @override
  ImportValidateResponseBuilder toBuilder() =>
      ImportValidateResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ImportValidateResponse &&
        job == other.job &&
        sampleErrors == other.sampleErrors &&
        duplicateSample == other.duplicateSample;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, job.hashCode);
    _$hash = $jc(_$hash, sampleErrors.hashCode);
    _$hash = $jc(_$hash, duplicateSample.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ImportValidateResponse')
          ..add('job', job)
          ..add('sampleErrors', sampleErrors)
          ..add('duplicateSample', duplicateSample))
        .toString();
  }
}

class ImportValidateResponseBuilder
    implements Builder<ImportValidateResponse, ImportValidateResponseBuilder> {
  _$ImportValidateResponse? _$v;

  ImportJobResponseBuilder? _job;
  ImportJobResponseBuilder get job =>
      _$this._job ??= ImportJobResponseBuilder();
  set job(ImportJobResponseBuilder? job) => _$this._job = job;

  ListBuilder<ImportRowError>? _sampleErrors;
  ListBuilder<ImportRowError> get sampleErrors =>
      _$this._sampleErrors ??= ListBuilder<ImportRowError>();
  set sampleErrors(ListBuilder<ImportRowError>? sampleErrors) =>
      _$this._sampleErrors = sampleErrors;

  ListBuilder<ImportValidateResponseDuplicateSampleInner>? _duplicateSample;
  ListBuilder<ImportValidateResponseDuplicateSampleInner> get duplicateSample =>
      _$this._duplicateSample ??=
          ListBuilder<ImportValidateResponseDuplicateSampleInner>();
  set duplicateSample(
    ListBuilder<ImportValidateResponseDuplicateSampleInner>? duplicateSample,
  ) => _$this._duplicateSample = duplicateSample;

  ImportValidateResponseBuilder() {
    ImportValidateResponse._defaults(this);
  }

  ImportValidateResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _job = $v.job.toBuilder();
      _sampleErrors = $v.sampleErrors?.toBuilder();
      _duplicateSample = $v.duplicateSample?.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ImportValidateResponse other) {
    _$v = other as _$ImportValidateResponse;
  }

  @override
  void update(void Function(ImportValidateResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ImportValidateResponse build() => _build();

  _$ImportValidateResponse _build() {
    _$ImportValidateResponse _$result;
    try {
      _$result =
          _$v ??
          _$ImportValidateResponse._(
            job: job.build(),
            sampleErrors: _sampleErrors?.build(),
            duplicateSample: _duplicateSample?.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'job';
        job.build();
        _$failedField = 'sampleErrors';
        _sampleErrors?.build();
        _$failedField = 'duplicateSample';
        _duplicateSample?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
          r'ImportValidateResponse',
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
