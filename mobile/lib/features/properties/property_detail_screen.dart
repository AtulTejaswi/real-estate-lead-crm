import 'dart:math';

import 'package:crm_mobile/core/api/api_client.dart';
import 'package:crm_mobile/features/properties/attachment_actions.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class PropertyDetailScreen extends ConsumerStatefulWidget {
  const PropertyDetailScreen({super.key, required this.propertyId});

  final String propertyId;

  @override
  ConsumerState<PropertyDetailScreen> createState() =>
      _PropertyDetailScreenState();
}

class _PropertyDetailScreenState extends ConsumerState<PropertyDetailScreen> {
  Map<String, dynamic>? _property;
  List<Map<String, dynamic>> _attachments = const [];
  bool _loading = true;
  bool _busy = false;
  String? _error;
  String? _status;

  @override
  void initState() {
    super.initState();
    _load();
  }

  String _errorText(Object error, String fallback) {
    if (error is DioException) {
      final detail = ApiProblem.fromDioException(error).detail;
      if (detail.isNotEmpty) return detail;
    }
    return fallback;
  }

  Future<void> _load() async {
    try {
      final response = await ref
          .read(dioProvider)
          .get<Map<String, dynamic>>('/properties/${widget.propertyId}');
      if (!mounted) return;
      setState(() {
        _property = response.data ?? const <String, dynamic>{};
        _loading = false;
        _error = null;
      });
    } on DioException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = _errorText(e, 'Could not load the property.');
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

  Future<void> _edit() async {
    final changed = await context.push<bool>(
      '/properties/${widget.propertyId}/edit',
    );
    if (changed == true) {
      await _load();
    }
  }

  Future<void> _archive() async {
    final property = _property;
    if (property == null) return;
    setState(() {
      _busy = true;
      _error = null;
      _status = null;
    });
    try {
      await ref
          .read(dioProvider)
          .delete<dynamic>(
            '/properties/${widget.propertyId}',
            options: Options(
              headers: {'If-Match': '"${property['version'] ?? 0}"'},
            ),
          );
      if (!mounted) return;
      context.pop(true);
    } on DioException catch (e) {
      if (!mounted) return;
      setState(() => _error = _errorText(e, 'Could not archive the property.'));
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Could not archive the property.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _uploadAttachment() async {
    final picked = await ref.read(attachmentFilePickerProvider).pick();
    if (picked == null) return;
    if (!mounted) return;
    setState(() {
      _busy = true;
      _error = null;
      _status = null;
    });
    try {
      final key =
          'mobile-${DateTime.now().microsecondsSinceEpoch}-${Random().nextInt(999999)}';
      final form = FormData.fromMap({
        'parentType': 'PROPERTY',
        'parentId': widget.propertyId,
        'file': MultipartFile.fromBytes(
          picked.bytes,
          filename: picked.fileName,
        ),
      });
      final response = await ref
          .read(dioProvider)
          .post<Map<String, dynamic>>(
            '/attachments',
            data: form,
            options: Options(headers: {'Idempotency-Key': key}),
          );
      final created = response.data ?? const <String, dynamic>{};
      if (!mounted) return;
      setState(() {
        _attachments = [created, ..._attachments];
        _status = 'Attachment uploaded.';
      });
    } on DioException catch (e) {
      if (!mounted) return;
      setState(
        () => _error = _errorText(e, 'Could not upload the attachment.'),
      );
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Could not upload the attachment.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _downloadAttachment(Map<String, dynamic> attachment) async {
    final id = '${attachment['id']}';
    setState(() {
      _busy = true;
      _error = null;
      _status = null;
    });
    try {
      final response = await ref
          .read(dioProvider)
          .get<Map<String, dynamic>>('/attachments/$id/download-url');
      final url = response.data?['url'];
      if (url is! String || url.isEmpty) {
        throw StateError('Missing download URL');
      }
      final opened = await ref.read(attachmentUrlOpenerProvider).open(url);
      if (!mounted) return;
      setState(() {
        _status = opened
            ? 'Download link opened.'
            : 'Could not open the download link.';
      });
    } on DioException catch (e) {
      if (!mounted) return;
      setState(
        () => _error = _errorText(e, 'Could not get the download link.'),
      );
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Could not get the download link.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _deleteAttachment(Map<String, dynamic> attachment) async {
    final id = '${attachment['id']}';
    setState(() {
      _busy = true;
      _error = null;
      _status = null;
    });
    try {
      await ref.read(dioProvider).delete<dynamic>('/attachments/$id');
      if (!mounted) return;
      setState(() {
        _attachments = _attachments
            .where((item) => '${item['id']}' != id)
            .toList(growable: false);
        _status = 'Attachment deleted.';
      });
    } on DioException catch (e) {
      if (!mounted) return;
      setState(
        () => _error = _errorText(e, 'Could not delete the attachment.'),
      );
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Could not delete the attachment.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (_loading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Property')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    final property = _property;
    if (property == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Property')),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            _error ?? 'Property not found.',
            style: TextStyle(color: theme.colorScheme.error),
          ),
        ),
      );
    }
    final archived = property['archivedAt'] != null;
    final rawLeads = property['linkedLeads'];
    final leads = rawLeads is List
        ? rawLeads.whereType<Map<String, dynamic>>().toList(growable: false)
        : const <Map<String, dynamic>>[];
    final priceMin = property['priceMin'];
    final priceMax = property['priceMax'];
    final currency = property['currency'] ?? 'INR';
    final price = priceMin == null && priceMax == null
        ? '$currency'
        : priceMin != null && priceMax != null
        ? '$currency $priceMin – $priceMax'
        : '$currency ${priceMin ?? priceMax}';

    return Scaffold(
      appBar: AppBar(
        title: Text('${property['name'] ?? 'Property'}'),
        actions: [
          IconButton(
            tooltip: 'Edit property',
            icon: const Icon(Icons.edit),
            onPressed: _busy ? null : _edit,
          ),
          if (!archived)
            IconButton(
              tooltip: 'Archive property',
              icon: const Icon(Icons.archive),
              onPressed: _busy ? null : _archive,
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Status: ${property['status'] ?? ''}',
            style: theme.textTheme.titleMedium,
          ),
          if (archived) const Text('Archived'),
          const SizedBox(height: 8),
          Text('Location: ${property['location'] ?? 'No location'}'),
          Text('Price: $price'),
          if (property['reraRegistrationNumber'] != null)
            Text('RERA: ${property['reraRegistrationNumber']}'),
          if (property['notes'] != null) ...[
            const SizedBox(height: 8),
            Text('Notes: ${property['notes']}'),
          ],
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(
                _error!,
                style: TextStyle(color: theme.colorScheme.error),
              ),
            ),
          if (_status != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(_status!),
            ),
          const SizedBox(height: 16),
          Text('Linked leads', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          if (leads.isEmpty)
            const Text('No linked leads.')
          else
            ...leads.map(
              (lead) => ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  '${lead['leadNumber'] ?? ''} ${lead['name'] ?? ''}'.trim(),
                ),
                onTap: lead['id'] == null
                    ? null
                    : () => context.push('/leads/${lead['id']}'),
              ),
            ),
          const SizedBox(height: 16),
          Text('Attachments', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton.icon(
              onPressed: _busy ? null : _uploadAttachment,
              icon: const Icon(Icons.upload_file),
              label: const Text('Upload attachment'),
            ),
          ),
          const SizedBox(height: 8),
          if (_attachments.isEmpty)
            const Text('No attachments uploaded in this session.')
          else
            ..._attachments.map(
              (attachment) => ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('${attachment['fileName'] ?? ''}'),
                subtitle: Text(
                  '${attachment['contentType'] ?? ''} · '
                  '${attachment['sizeBytes'] ?? 0} bytes · '
                  '${attachment['scanStatus'] ?? ''}',
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextButton(
                      onPressed: _busy
                          ? null
                          : () => _downloadAttachment(attachment),
                      child: const Text('Download'),
                    ),
                    TextButton(
                      onPressed: _busy
                          ? null
                          : () => _deleteAttachment(attachment),
                      child: const Text('Delete'),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
