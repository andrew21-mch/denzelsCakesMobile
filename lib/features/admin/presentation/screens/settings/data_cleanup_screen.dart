import 'package:flutter/material.dart';

import '../../../../../core/services/api_service.dart';

/// Removes old, finished orders (delivered / cancelled / refunded) and old
/// notification history. Open orders are never touched. Backed by
/// /admin/cleanup on the API, which enforces the same rules.
class DataCleanupScreen extends StatefulWidget {
  const DataCleanupScreen({super.key});

  @override
  State<DataCleanupScreen> createState() => _DataCleanupScreenState();
}

class _DataCleanupScreenState extends State<DataCleanupScreen> {
  static const _ages = {
    90: '3 months',
    180: '6 months',
    365: '1 year',
    730: '2 years',
  };
  static const _statuses = {
    'delivered': 'Delivered',
    'cancelled': 'Cancelled',
    'refunded': 'Refunded',
  };

  int _olderThanDays = 180;
  final Set<String> _selected = {..._statuses.keys};
  bool _includeNotifications = true;

  bool _busy = false;
  Map<String, dynamic>? _preview;
  String? _error;
  String? _done;

  Map<String, dynamic> get _options => {
        'olderThanDays': _olderThanDays,
        'statuses': _selected.toList(),
        'includeNotifications': _includeNotifications,
      };

  void _changed(VoidCallback update) {
    setState(() {
      update();
      _preview = null;
      _error = null;
      _done = null;
    });
  }

  Future<void> _check() async {
    if (_selected.isEmpty) {
      setState(() => _error = 'Choose at least one kind of order.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
      _done = null;
    });
    try {
      final response = await ApiService.get(
        '/admin/cleanup/preview',
        queryParameters: {
          'olderThanDays': _olderThanDays,
          'statuses': _selected.join(','),
          'includeNotifications': _includeNotifications,
        },
      );
      setState(() => _preview =
          Map<String, dynamic>.from(response.data['data'] as Map));
    } catch (e) {
      setState(() => _error = ApiService.readableError(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _delete() async {
    final preview = _preview;
    if (preview == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => _TypeDeleteDialog(
        message: 'Permanently delete ${preview['orders']} order(s)'
            '${_includeNotifications ? ' and ${preview['notifications']} notification(s)' : ''}'
            '? This cannot be undone.',
      ),
    );
    if (confirmed != true) return;

    setState(() => _busy = true);
    try {
      final response = await ApiService.post(
        '/admin/cleanup',
        data: {..._options, 'confirm': 'DELETE'},
      );
      final r = response.data['data'] as Map;
      setState(() {
        _preview = null;
        _done = 'Removed ${r['orders']} order(s), '
            '${r['paymentRecords']} payment record(s)'
            '${_includeNotifications ? ' and ${r['notifications']} notification(s)' : ''}.';
      });
    } catch (e) {
      setState(() => _error = ApiService.readableError(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Clear old data')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Remove old orders that are finished. Orders that are still open '
            '(pending, accepted, being made, out for delivery) are never removed.',
            style: theme.textTheme.bodyMedium
                ?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 20),
          Text('Older than', style: theme.textTheme.titleSmall),
          const SizedBox(height: 8),
          SegmentedButton<int>(
            segments: [
              for (final entry in _ages.entries)
                ButtonSegment(value: entry.key, label: Text(entry.value)),
            ],
            selected: {_olderThanDays},
            showSelectedIcon: false,
            onSelectionChanged: (value) =>
                _changed(() => _olderThanDays = value.first),
          ),
          const SizedBox(height: 20),
          Text('Which orders', style: theme.textTheme.titleSmall),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              for (final entry in _statuses.entries)
                FilterChip(
                  label: Text(entry.value),
                  selected: _selected.contains(entry.key),
                  onSelected: (on) => _changed(() =>
                      on ? _selected.add(entry.key) : _selected.remove(entry.key)),
                ),
            ],
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Also remove old notification history'),
            value: _includeNotifications,
            onChanged: (v) => _changed(() => _includeNotifications = v),
          ),
          const SizedBox(height: 8),
          FilledButton.tonalIcon(
            onPressed: _busy ? null : _check,
            icon: const Icon(Icons.search),
            label: const Text('Check what will be removed'),
          ),
          if (_busy) ...[
            const SizedBox(height: 16),
            const LinearProgressIndicator(),
          ],
          if (_error != null) ...[
            const SizedBox(height: 16),
            Text(_error!, style: TextStyle(color: scheme.error)),
          ],
          if (_done != null) ...[
            const SizedBox(height: 16),
            Card(
              child: ListTile(
                leading: const Icon(Icons.check_circle, color: Colors.green),
                title: const Text('Done'),
                subtitle: Text(_done!),
              ),
            ),
          ],
          if (_preview != null) ...[
            const SizedBox(height: 16),
            _previewCard(_preview!),
          ],
        ],
      ),
    );
  }

  Widget _previewCard(Map<String, dynamic> p) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final cutoff = DateTime.tryParse(p['cutoff']?.toString() ?? '');
    final byStatus = Map<String, dynamic>.from(p['ordersByStatus'] as Map? ?? {});
    final orders = (p['orders'] as num?)?.toInt() ?? 0;
    final notifications = (p['notifications'] as num?)?.toInt() ?? 0;
    final openOld = (p['activeOrdersOlderThanCutoff'] as num?)?.toInt() ?? 0;
    final nothing = orders == 0 && (!_includeNotifications || notifications == 0);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              cutoff == null
                  ? 'Old data'
                  : 'Before ${cutoff.day}/${cutoff.month}/${cutoff.year}',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            if (nothing)
              const Text('Nothing to remove.')
            else ...[
              Text('$orders orders',
                  style: theme.textTheme.headlineSmall
                      ?.copyWith(color: scheme.error)),
              for (final entry in byStatus.entries)
                Text('${entry.value} ${entry.key}'),
              if (_includeNotifications) Text('$notifications notifications'),
            ],
            if (openOld > 0) ...[
              const SizedBox(height: 8),
              Text(
                '$openOld older order(s) are still open and will be kept.',
                style: theme.textTheme.bodySmall
                    ?.copyWith(color: scheme.onSurfaceVariant),
              ),
            ],
            if (!nothing) ...[
              const SizedBox(height: 8),
              Text(
                'To keep a backup, use "Data cleanup" in the web admin and '
                'download it before deleting.',
                style: theme.textTheme.bodySmall
                    ?.copyWith(color: scheme.onSurfaceVariant),
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: scheme.error,
                  foregroundColor: scheme.onError,
                ),
                onPressed: _busy ? null : _delete,
                icon: const Icon(Icons.delete_forever),
                label: const Text('Delete permanently'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _TypeDeleteDialog extends StatefulWidget {
  const _TypeDeleteDialog({required this.message});

  final String message;

  @override
  State<_TypeDeleteDialog> createState() => _TypeDeleteDialogState();
}

class _TypeDeleteDialogState extends State<_TypeDeleteDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ok = _controller.text.trim() == 'DELETE';
    return AlertDialog(
      title: const Text('Delete old data?'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(widget.message),
          const SizedBox(height: 12),
          TextField(
            controller: _controller,
            autofocus: true,
            decoration: const InputDecoration(labelText: 'Type DELETE to confirm'),
            onChanged: (_) => setState(() {}),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
          onPressed: ok ? () => Navigator.pop(context, true) : null,
          child: const Text('Delete'),
        ),
      ],
    );
  }
}
