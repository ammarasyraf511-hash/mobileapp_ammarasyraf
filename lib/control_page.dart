import 'package:flutter/material.dart';

// Import DeviceRepository dan DeviceSnapshot dari core/
import '../core/device_repository.dart';
// Asumsi anda ada fail ini untuk styling
import 'ui/nike_style.dart';

class ControlPage extends StatefulWidget {
  const ControlPage({super.key});

  @override
  State<ControlPage> createState() => _ControlPageState();
}

class _ControlPageState extends State<ControlPage> {
  final _repository = DeviceRepository();
  bool _ledBusy = false;
  bool _buzzerBusy = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Control Manual'), elevation: 0),
      body: StreamBuilder<DeviceSnapshot>(
        stream: _repository.deviceStream(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final device = snapshot.data;

          if (device == null || device.isLedManual == null || device.isBuzzerManual == null) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.wifi_off, size: 64, color: Colors.white38),
                    SizedBox(height: 16),
                    Text(
                      'No status from ESP32 or data is incomplete.',
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            );
          }

          // Subtitle yang menunjukkan sama ada Mod Manual sedang aktif (ON) atau Mod Auto
          final ledSubtitle = device.isLedManual == true
              ? 'Manual Control (Override Auto)'
              : 'Auto Mode: Follow IR sensor';

          final buzzerSubtitle = device.isBuzzerManual == true
              ? 'Manual Control (Override Auto)'
              : 'Auto Mode: On when temperature high';

          return ListView(
            padding: const EdgeInsets.all(24),
            children: [
              // Header Card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: NikeStyle.cardShell(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: NikeStyle.accent.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.tune,
                            color: NikeStyle.accent,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          'Manual Control',
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Kawalan Manual mengutamakan semua sensor.',
                      style: Theme.of(
                        context,
                      ).textTheme.bodyMedium?.copyWith(color: Colors.white60),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Kawalan LED
              _ControlTile(
                title: 'Indicator LED',
                subtitle: ledSubtitle,
                icon: Icons.lightbulb_outline,
                // Nilai suis mengambil dari isLedManual di Firebase
                value: device.isLedManual ?? false,
                busy: _ledBusy,
                onChanged: _toggleLed,
              ),
              const SizedBox(height: 20),

              // Kawalan Buzzer
              _ControlTile(
                title: 'Buzzer Alarm',
                subtitle: buzzerSubtitle,
                icon: Icons.campaign_outlined,
                // Nilai suis mengambil dari isBuzzerManual di Firebase
                value: device.isBuzzerManual ?? false,
                busy: _buzzerBusy,
                onChanged: _toggleBuzzer,
              ),

              if (_ledBusy || _buzzerBusy) ...[
                const SizedBox(height: 32),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: NikeStyle.cardShell(),
                  child: const Column(
                    children: [
                      LinearProgressIndicator(),
                      SizedBox(height: 12),
                      Text('Updating...'),
                    ],
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  Future<void> _toggleLed(bool value) async {
    if (_ledBusy) return;
    setState(() => _ledBusy = true);
    try {
      await _repository.setLed(value);
    } catch (e) {
      _showError('Failed to change LED: $e');
    } finally {
      if (mounted) setState(() => _ledBusy = false);
    }
  }

  Future<void> _toggleBuzzer(bool value) async {
    if (_buzzerBusy) return;
    setState(() => _buzzerBusy = true);
    try {
      await _repository.setBuzzer(value);
    } catch (e) {
      _showError('Failed to change buzzer: $e');
    } finally {
      if (mounted) setState(() => _buzzerBusy = false);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }
}

class _ControlTile extends StatelessWidget {
  const _ControlTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.value,
    required this.onChanged,
    required this.busy,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final bool value;
  final bool busy;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      decoration: NikeStyle.cardShell(),
      child: Row(
        children: [
          Icon(icon, size: 32, color: NikeStyle.accentSecondary),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: Colors.white70),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            activeColor: NikeStyle.accent,
            onChanged: busy ? null : onChanged,
          ),
        ],
      ),
    );
  }
}