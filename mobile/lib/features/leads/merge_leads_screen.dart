import 'dart:math';

import 'package:crm_mobile/core/api/api_client.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class MergeLeadsScreen extends ConsumerStatefulWidget {
  const MergeLeadsScreen({super.key});

  @override
  ConsumerState<MergeLeadsScreen> createState() => _MergeLeadsScreenState();
}

class _MergeLeadsScreenState extends ConsumerState<MergeLeadsScreen> {
  final _sourceController = TextEditingController();
  final _survivorController = TextEditingController();
  bool _busy = false;
  String? _error;
  String? _notice;

  @override
  void dispose() {
    _sourceController.dispose();
    _survivorController.dispose();
    super.dispose();
  }

  Future<void> _merge() async {
    setState(() {
      _busy = true;
      _error = null;
      _notice = null;
    });
    try {
      final key = 'merge-${Random().nextInt(1 << 30)}';
      final response = await ref
          .read(dioProvider)
          .post<Map<String, dynamic>>(
            '/leads/${_sourceController.text.trim()}/merge',
            data: {'survivorId': _survivorController.text.trim()},
            options: Options(headers: {'Idempotency-Key': key}),
          );
      if (!mounted) return;
      setState(() {
        _notice = 'Merged. Survivor: ${response.data?['id']}';
        _busy = false;
      });
      context.pop(true);
    } on DioException catch (e) {
      if (!mounted) return;
      final problem = ApiProblem.fromDioException(e);
      setState(() {
        _error = problem.detail.isNotEmpty ? problem.detail : 'Merge failed.';
        _busy = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Merge failed.';
        _busy = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Merge leads')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _sourceController,
            decoration: const InputDecoration(
              labelText: 'Source lead ID (will be archived)',
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _survivorController,
            decoration: const InputDecoration(labelText: 'Survivor lead ID'),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _busy ? null : _merge,
            child: Text(_busy ? 'Merging…' : 'Merge'),
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(
              _error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ],
          if (_notice != null) ...[
            const SizedBox(height: 12),
            Text(
              _notice!,
              style: TextStyle(color: Theme.of(context).colorScheme.primary),
            ),
          ],
        ],
      ),
    );
  }
}
