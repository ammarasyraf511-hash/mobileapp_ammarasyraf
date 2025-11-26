import 'package:flutter/material.dart';

import 'core/device_repository.dart';
import 'ui/nike_style.dart';

class ModePage extends StatefulWidget {
  const ModePage({super.key});

  @override
  State<ModePage> createState() => _ModePageState();
}

class _ModePageState extends State<ModePage> {
  final _repository = DeviceRepository();
  double _threshold = 30;
  bool _loading = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _loadThreshold();
  }

  Future<void> _loadThreshold() async {
    setState(() => _loading = true);
    final fetched = await _repository.fetchThreshold();
    setState(() {
      _threshold = fetched ?? 30;
      _loading = false;
    });
  }

  Future<void> _saveThreshold() async {
    setState(() => _saving = true);
    try {
      await _repository.setThreshold(_threshold);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Threshold updated ${_threshold.toStringAsFixed(1)}°C',
            ),
          ),
        );
      }
    } catch (e) {
      _showError('Failed to save threshold: $e');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mode & Threshold')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(24),
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: NikeStyle.cardShell(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Tune like a Nike campaign',
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        letterSpacing: 2,
                        color: NikeStyle.accentSecondary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'ESP32 buzzer threshold',
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'This value will be sent to Firebase RTDB at the path '
                          '`/settings/tempThreshold`. Firmware can read it to '
                          'replace the original `tempThreshold`.',
                      style: Theme.of(
                        context,
                      ).textTheme.bodyMedium?.copyWith(color: Colors.white70),
                    ),
                    const SizedBox(height: 32),
                    Text(
                      '${_threshold.toStringAsFixed(1)}°C',
                      style: Theme.of(context).textTheme.displayLarge?.copyWith(
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    Slider(
                      min: 20,
                      max: 60,
                      divisions: 40,
                      value: _threshold,
                      label: '${_threshold.toStringAsFixed(1)}°C',
                      onChanged: (value) {
                        setState(() => _threshold = value);
                      },
                    ),
                    const SizedBox(height: 24),
                    FilledButton.icon(
                      onPressed: _saving ? null : _saveThreshold,
                      icon: _saving
                          ? const SizedBox(
                              height: 16,
                              width: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.save_outlined),
                      label: const Text('Save at Firebase'),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  void _showError(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }
}
