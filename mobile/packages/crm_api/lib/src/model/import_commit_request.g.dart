// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'import_commit_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const ImportCommitRequestDuplicateStrategyEnum
_$importCommitRequestDuplicateStrategyEnum_SKIP =
    const ImportCommitRequestDuplicateStrategyEnum._('SKIP');
const ImportCommitRequestDuplicateStrategyEnum
_$importCommitRequestDuplicateStrategyEnum_IMPORT_ANYWAY =
    const ImportCommitRequestDuplicateStrategyEnum._('IMPORT_ANYWAY');

ImportCommitRequestDuplicateStrategyEnum
_$importCommitRequestDuplicateStrategyEnumValueOf(String name) {
  switch (name) {
    case 'SKIP':
      return _$importCommitRequestDuplicateStrategyEnum_SKIP;
    case 'IMPORT_ANYWAY':
      return _$importCommitRequestDuplicateStrategyEnum_IMPORT_ANYWAY;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<ImportCommitRequestDuplicateStrategyEnum>
_$importCommitRequestDuplicateStrategyEnumValues =
    BuiltSet<ImportCommitRequestDuplicateStrategyEnum>(
      const <ImportCommitRequestDuplicateStrategyEnum>[
        _$importCommitRequestDuplicateStrategyEnum_SKIP,
        _$importCommitRequestDuplicateStrategyEnum_IMPORT_ANYWAY,
      ],
    );

Serializer<ImportCommitRequestDuplicateStrategyEnum>
_$importCommitRequestDuplicateStrategyEnumSerializer =
    _$ImportCommitRequestDuplicateStrategyEnumSerializer();

class _$ImportCommitRequestDuplicateStrategyEnumSerializer
    implements PrimitiveSerializer<ImportCommitRequestDuplicateStrategyEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'SKIP': 'SKIP',
    'IMPORT_ANYWAY': 'IMPORT_ANYWAY',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'SKIP': 'SKIP',
    'IMPORT_ANYWAY': 'IMPORT_ANYWAY',
  };

  @override
  final Iterable<Type> types = const <Type>[
    ImportCommitRequestDuplicateStrategyEnum,
  ];
  @override
  final String wireName = 'ImportCommitRequestDuplicateStrategyEnum';

  @override
  Object serialize(
    Serializers serializers,
    ImportCommitRequestDuplicateStrategyEnum object, {
    FullType specifiedType = FullType.unspecified,
  }) => _toWire[object.name] ?? object.name;

  @override
  ImportCommitRequestDuplicateStrategyEnum deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) => ImportCommitRequestDuplicateStrategyEnum.valueOf(
    _fromWire[serialized] ?? (serialized is String ? serialized : ''),
  );
}

class _$ImportCommitRequest extends ImportCommitRequest {
  @override
  final ImportCommitRequestDuplicateStrategyEnum duplicateStrategy;
  @override
  final String? defaultSourceId;
  @override
  final String? defaultAssigneeId;

  factory _$ImportCommitRequest([
    void Function(ImportCommitRequestBuilder)? updates,
  ]) => (ImportCommitRequestBuilder()..update(updates))._build();

  _$ImportCommitRequest._({
    required this.duplicateStrategy,
    this.defaultSourceId,
    this.defaultAssigneeId,
  }) : super._();
  @override
  ImportCommitRequest rebuild(
    void Function(ImportCommitRequestBuilder) updates,
  ) => (toBuilder()..update(updates)).build();

  @override
  ImportCommitRequestBuilder toBuilder() =>
      ImportCommitRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ImportCommitRequest &&
        duplicateStrategy == other.duplicateStrategy &&
        defaultSourceId == other.defaultSourceId &&
        defaultAssigneeId == other.defaultAssigneeId;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, duplicateStrategy.hashCode);
    _$hash = $jc(_$hash, defaultSourceId.hashCode);
    _$hash = $jc(_$hash, defaultAssigneeId.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ImportCommitRequest')
          ..add('duplicateStrategy', duplicateStrategy)
          ..add('defaultSourceId', defaultSourceId)
          ..add('defaultAssigneeId', defaultAssigneeId))
        .toString();
  }
}

class ImportCommitRequestBuilder
    implements Builder<ImportCommitRequest, ImportCommitRequestBuilder> {
  _$ImportCommitRequest? _$v;

  ImportCommitRequestDuplicateStrategyEnum? _duplicateStrategy;
  ImportCommitRequestDuplicateStrategyEnum? get duplicateStrategy =>
      _$this._duplicateStrategy;
  set duplicateStrategy(
    ImportCommitRequestDuplicateStrategyEnum? duplicateStrategy,
  ) => _$this._duplicateStrategy = duplicateStrategy;

  String? _defaultSourceId;
  String? get defaultSourceId => _$this._defaultSourceId;
  set defaultSourceId(String? defaultSourceId) =>
      _$this._defaultSourceId = defaultSourceId;

  String? _defaultAssigneeId;
  String? get defaultAssigneeId => _$this._defaultAssigneeId;
  set defaultAssigneeId(String? defaultAssigneeId) =>
      _$this._defaultAssigneeId = defaultAssigneeId;

  ImportCommitRequestBuilder() {
    ImportCommitRequest._defaults(this);
  }

  ImportCommitRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _duplicateStrategy = $v.duplicateStrategy;
      _defaultSourceId = $v.defaultSourceId;
      _defaultAssigneeId = $v.defaultAssigneeId;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ImportCommitRequest other) {
    _$v = other as _$ImportCommitRequest;
  }

  @override
  void update(void Function(ImportCommitRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ImportCommitRequest build() => _build();

  _$ImportCommitRequest _build() {
    final _$result =
        _$v ??
        _$ImportCommitRequest._(
          duplicateStrategy: BuiltValueNullFieldError.checkNotNull(
            duplicateStrategy,
            r'ImportCommitRequest',
            'duplicateStrategy',
          ),
          defaultSourceId: defaultSourceId,
          defaultAssigneeId: defaultAssigneeId,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
