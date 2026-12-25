import 'dart:math';

import 'package:crm_mobile/core/api/api_client.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

const List<String> _priorities = ['LOW', 'MEDIUM', 'HIGH', 'URGENT'];

class LeadFormScreen extends ConsumerStatefulWidget {
  const LeadFormScreen({super.key, this.leadId});

  final String? leadId;

  @override
  ConsumerState<LeadFormScreen> createState() => _LeadFormScreenState();
}

class _LeadFormScreenState extends ConsumerState<LeadFormScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  List<Map<String, dynamic>> _sources = const [];
  String? _sourceId;
  String _priority = 'MEDIUM';
  int _version = 0;
  bool _loading = true;
  bool _saving = false;
  String? _error;

  bool get _isEdit => widget.leadId != null;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _locationController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final dio = ref.read(dioProvider);
      final sourcesResponse = await dio.get<List<dynamic>>('/sources');
      final sources = (sourcesResponse.data ?? const <dynamic>[])
          .whereType<Map<String, dynamic>>()
          .toList(growable: false);
      if (_isEdit) {
        final leadResponse = await dio.get<Map<String, dynamic>>(
          '/leads/${widget.leadId}',
        );
        final lead = leadResponse.data ?? const <String, dynamic>{};
        if (mounted) {
          _nameController.text = '${lead['name'] ?? ''}';
          _phoneController.text = '${lead['phoneRaw'] ?? lead['phone'] ?? ''}';
          _emailController.text = '${lead['email'] ?? ''}';
          _locationController.text = '${lead['location'] ?? ''}';
          _notesController.text = '${lead['notes'] ?? ''}';
          final priority = lead['priority'];
          if (priority is String && _priorities.contains(priority)) {
            _priority = priority;
          }
          final source = lead['source'];
          if (source is Map<String, dynamic> && source['id'] is String) {
            _sourceId = source['id'] as String;
          }
          final version = lead['version'];
          if (version is int) {
            _version = version;
          }
        }
      }
      if (!mounted) return;
      setState(() {
        _sources = sources;
        if (_sourceId == null && sources.isNotEmpty) {
          final firstId = sources.first['id'];
          _sourceId = firstId is String ? firstId : null;
        }
        _loading = false;
      });
    } on DioException catch (e) {
      if (!mounted) return;
      final problem = ApiProblem.fromDioException(e);
      setState(() {
        _error = problem.detail.isNotEmpty
            ? problem.detail
            : 'Could not load the lead.';
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Could not load the lead.';
        _loading = false;
      });
    }
  }

  Future<bool> _confirmDuplicate(String phone, String email) async {
    if (phone.isEmpty) return true;
    try {
      final response = await ref
          .read(dioProvider)
          .post<Map<String, dynamic>>(
            '/leads/duplicate-check',
            data: {'phone': phone, if (email.isNotEmpty) 'email': email},
          );
      final data = response.data ?? const <String, dynamic>{};
      if (data['duplicateExists'] != true) return true;
      if (!mounted) return true;
      final result = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Possible duplicate'),
          content: const Text(
            'A lead with this phone or email already exists. Save this lead anyway?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Save anyway'),
            ),
          ],
        ),
      );
      return result == true;
    } catch (_) {
      return true;
    }
  }

  Future<void> _save() async {
    final phone = _phoneController.text.trim();
    final email = _emailController.text.trim();
    if (!_isEdit) {
      final proceed = await _confirmDuplicate(phone, email);
      if (!proceed) return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final dio = ref.read(dioProvider);
      final body = <String, dynamic>{
        'name': _nameController.text.trim(),
        'phone': phone,
        'email': email.isEmpty ? null : email,
        'location': _locationController.text.trim().isEmpty
            ? null
            : _locationController.text.trim(),
        'notes': _notesController.text.isEmpty ? null : _notesController.text,
        'priority': _priority,
        if (_sourceId != null) 'sourceId': _sourceId,
      };
      if (_isEdit) {
        await dio.patch<Map<String, dynamic>>(
          '/leads/${widget.leadId}',
          data: body,
          options: Options(headers: {'If-Match': '"$_version"'}),
        );
      } else {
        final key =
            'mobile-${DateTime.now().microsecondsSinceEpoch}-${Random().nextInt(9999)}';
        await dio.post<Map<String, dynamic>>(
          '/leads',
          data: body,
          options: Options(headers: {'Idempotency-Key': key}),
        );
      }
      if (!mounted) return;
      context.pop(true);
    } on DioException catch (e) {
      if (!mounted) return;
      final problem = ApiProblem.fromDioException(e);
      setState(() {
        _error = problem.detail.isNotEmpty
            ? problem.detail
            : 'Could not save the lead.';
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = 'Could not save the lead.');
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'Edit lead' : 'Add lead')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(
                      _error!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ),
                TextField(
                  controller: _nameController,
                  decoration: const InputDecoration(labelText: 'Name'),
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _phoneController,
                  decoration: const InputDecoration(labelText: 'Phone'),
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _emailController,
                  decoration: const InputDecoration(labelText: 'Email'),
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _locationController,
                  decoration: const InputDecoration(labelText: 'Location'),
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: 12),
                if (!_isEdit)
                  DropdownButtonFormField<String>(
                    initialValue: _sourceId,
                    decoration: const InputDecoration(labelText: 'Source'),
                    items: _sources
                        .map(
                          (source) => DropdownMenuItem<String>(
                            value: '${source['id']}',
                            child: Text('${source['name']}'),
                          ),
                        )
                        .toList(growable: false),
                    onChanged: (value) => setState(() => _sourceId = value),
                  ),
                if (!_isEdit) const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _priority,
                  decoration: const InputDecoration(labelText: 'Priority'),
                  items: _priorities
                      .map(
                        (item) => DropdownMenuItem<String>(
                          value: item,
                          child: Text(item),
                        ),
                      )
                      .toList(growable: false),
                  onChanged: (value) =>
                      setState(() => _priority = value ?? 'MEDIUM'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _notesController,
                  decoration: const InputDecoration(labelText: 'Notes'),
                  maxLines: 3,
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: _saving ? null : _save,
                  child: Text(_saving ? 'Saving…' : 'Save lead'),
                ),
              ],
            ),
    );
  }
}
