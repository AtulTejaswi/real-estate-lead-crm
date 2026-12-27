import 'package:crm_mobile/core/api/api_client.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

const List<String> propertyStatuses = [
  'PLANNED',
  'UNDER_CONSTRUCTION',
  'READY',
  'SOLD_OUT',
  'INACTIVE',
];

class PropertyFormScreen extends ConsumerStatefulWidget {
  const PropertyFormScreen({super.key, this.propertyId});

  final String? propertyId;

  @override
  ConsumerState<PropertyFormScreen> createState() => _PropertyFormScreenState();
}

class _PropertyFormScreenState extends ConsumerState<PropertyFormScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _priceMinController = TextEditingController();
  final TextEditingController _priceMaxController = TextEditingController();
  final TextEditingController _currencyController = TextEditingController(
    text: 'INR',
  );
  final TextEditingController _notesController = TextEditingController();
  String _status = 'PLANNED';
  int _version = 0;
  bool _loading = true;
  bool _saving = false;
  String? _error;

  bool get _isEdit => widget.propertyId != null;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _locationController.dispose();
    _priceMinController.dispose();
    _priceMaxController.dispose();
    _currencyController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    if (!_isEdit) {
      setState(() => _loading = false);
      return;
    }
    try {
      final response = await ref
          .read(dioProvider)
          .get<Map<String, dynamic>>('/properties/${widget.propertyId}');
      final property = response.data ?? const <String, dynamic>{};
      if (!mounted) return;
      setState(() {
        _nameController.text = '${property['name'] ?? ''}';
        _locationController.text = '${property['location'] ?? ''}';
        _priceMinController.text = '${property['priceMin'] ?? ''}';
        _priceMaxController.text = '${property['priceMax'] ?? ''}';
        final currency = property['currency'];
        if (currency is String && currency.isNotEmpty) {
          _currencyController.text = currency;
        }
        _notesController.text = '${property['notes'] ?? ''}';
        final status = property['status'];
        if (status is String && propertyStatuses.contains(status)) {
          _status = status;
        }
        final version = property['version'];
        if (version is int) _version = version;
        _loading = false;
        _error = null;
      });
    } on DioException catch (e) {
      if (!mounted) return;
      final problem = ApiProblem.fromDioException(e);
      setState(() {
        _error = problem.detail.isNotEmpty
            ? problem.detail
            : 'Could not load the property.';
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Could not load the property.';
        _loading = false;
      });
    }
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() => _error = 'Property name is required.');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final location = _locationController.text.trim();
      final currency = _currencyController.text.trim();
      final notes = _notesController.text.trim();
      final body = <String, dynamic>{
        'name': name,
        'location': location.isEmpty ? null : location,
        'status': _status,
        'priceMin': num.tryParse(_priceMinController.text.trim()),
        'priceMax': num.tryParse(_priceMaxController.text.trim()),
        'currency': currency.isEmpty ? 'INR' : currency,
        'notes': notes.isEmpty ? null : notes,
      };
      final dio = ref.read(dioProvider);
      if (_isEdit) {
        await dio.patch<Map<String, dynamic>>(
          '/properties/${widget.propertyId}',
          data: body,
          options: Options(headers: {'If-Match': '"$_version"'}),
        );
      } else {
        await dio.post<Map<String, dynamic>>('/properties', data: body);
      }
      if (!mounted) return;
      context.pop(true);
    } on DioException catch (e) {
      if (!mounted) return;
      final problem = ApiProblem.fromDioException(e);
      setState(() {
        _error = problem.detail.isNotEmpty
            ? problem.detail
            : 'Could not save the property.';
      });
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Could not save the property.');
      }
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'Edit property' : 'Add property')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                TextField(
                  controller: _nameController,
                  decoration: const InputDecoration(labelText: 'Name'),
                ),
                TextField(
                  controller: _locationController,
                  decoration: const InputDecoration(labelText: 'Location'),
                ),
                DropdownButtonFormField<String>(
                  initialValue: _status,
                  decoration: const InputDecoration(labelText: 'Status'),
                  items: propertyStatuses
                      .map(
                        (status) => DropdownMenuItem(
                          value: status,
                          child: Text(status),
                        ),
                      )
                      .toList(growable: false),
                  onChanged: _saving
                      ? null
                      : (value) {
                          if (value != null) {
                            setState(() => _status = value);
                          }
                        },
                ),
                TextField(
                  controller: _priceMinController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Price min'),
                ),
                TextField(
                  controller: _priceMaxController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Price max'),
                ),
                TextField(
                  controller: _currencyController,
                  maxLength: 3,
                  decoration: const InputDecoration(labelText: 'Currency'),
                ),
                TextField(
                  controller: _notesController,
                  maxLines: 3,
                  decoration: const InputDecoration(labelText: 'Notes'),
                ),
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(
                      _error!,
                      style: TextStyle(color: theme.colorScheme.error),
                    ),
                  ),
                FilledButton(
                  onPressed: _saving ? null : _save,
                  child: Text(
                    _saving
                        ? 'Saving…'
                        : (_isEdit ? 'Save property' : 'Create property'),
                  ),
                ),
              ],
            ),
    );
  }
}
