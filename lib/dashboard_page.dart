import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'chart_widget.dart';
import 'control_page.dart';
import 'core/device_repository.dart';
import 'mode_page.dart';
import 'ui/nike_style.dart';

// ==============================
// 🔗 FIREBASE DATABASE URL
// ==============================
const String firebaseDatabaseUrl =
    "https://assesstment-3-default-rtdb.asia-southeast1.firebasedatabase.app/";

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final _repository = DeviceRepository();
  final List<ChartPoint> _temperatureSeries = [];
  final List<ChartPoint> _humiditySeries = [];

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final displayName = (user?.displayName?.trim().isNotEmpty ?? false)
        ? user!.displayName!.trim()
        : (user?.email ?? 'Operator');

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Dashboard',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            if (user != null)
              Text(
                displayName,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.white60,
                ),
              ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.tune),
            tooltip: 'Control',
            onPressed: () {
              Navigator.of(context)
                  .push(MaterialPageRoute(builder: (_) => const ControlPage()));
            },
          ),
          IconButton(
            icon: const Icon(Icons.auto_mode),
            tooltip: 'Mode / Threshold',
            onPressed: () {
              Navigator.of(context)
                  .push(MaterialPageRoute(builder: (_) => const ModePage()));
            },
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.account_circle),
            onSelected: (value) {
              if (value == 'logout') {
                FirebaseAuth.instance.signOut();
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'user',
                enabled: false,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Signed in as',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    Text(
                      displayName,
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
              const PopupMenuDivider(),
              const PopupMenuItem(
                value: 'logout',
                child: Row(
                  children: [
                    Icon(Icons.logout, size: 18),
                    SizedBox(width: 8),
                    Text('Sign Out'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: StreamBuilder<DeviceSnapshot>(
        stream: _repository.deviceStream(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final device = snapshot.data;
          if (device == null) {
            return const _EmptyState(
              message: 'No RTDB data. Make sure ESP32 is running.',
            );
          }

          if (device.hasSensorData) {
            _pushHistory(device);
          }

          final surface =
              Theme.of(context).cardTheme.color ?? NikeStyle.surface;

          return RefreshIndicator(
            onRefresh: () async {
              setState(() {});
            },
            child: ListView(
              padding: const EdgeInsets.all(20),
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                _HeroHeader(device: device, userName: displayName),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: _SensorCard(
                        title: 'Temperature (°C)',
                        valueText:
                        device.temperature?.toStringAsFixed(1) ?? '--',
                        color: Colors.orangeAccent,
                        icon: Icons.thermostat,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: _SensorCard(
                        title: 'Humidity (%)',
                        valueText: device.humidity?.toStringAsFixed(1) ?? '--',
                        color: Colors.blueAccent,
                        icon: Icons.water_drop,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: surface,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _StatusChip(
                        label: 'Lamp House',
                        value: device.ledOn == true ? 'MATI' : 'MENYALA',
                        active: device.ledOn == true,
                        icon: Icons.lightbulb_circle,
                      ),
                      _StatusChip(
                        label: 'Buzzer',
                        value: device.buzzerOn == true ? 'AKTIF' : 'MATI',
                        active: device.buzzerOn == true,
                        icon: Icons.campaign,
                      ),
                      _StatusChip(
                        label: 'Stream',
                        value: device.hasSensorData ? 'LIVE' : 'IDLE',
                        active: device.hasSensorData,
                        icon: Icons.ssid_chart,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                ChartWidget(
                  points: List<ChartPoint>.from(_temperatureSeries),
                  color: Colors.orangeAccent,
                  label: 'Trend Tempeture',
                ),
                const SizedBox(height: 16),
                ChartWidget(
                  points: List<ChartPoint>.from(_humiditySeries),
                  color: Colors.blueAccent,
                  label: 'Trend Humidity',
                ),
                const SizedBox(height: 16),
                if (device.lastUpdated != null)
                  Text(
                    'Last Updated: ${device.lastUpdated}',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _pushHistory(DeviceSnapshot device) {
    final timestamp = device.lastUpdated ?? DateTime.now();

    if (device.temperature != null) {
      _temperatureSeries.add((time: timestamp, value: device.temperature!));
      if (_temperatureSeries.length > 30) {
        _temperatureSeries.removeAt(0);
      }
    }

    if (device.humidity != null) {
      _humiditySeries.add((time: timestamp, value: device.humidity!));
      if (_humiditySeries.length > 30) {
        _humiditySeries.removeAt(0);
      }
    }
  }
}

class _SensorCard extends StatelessWidget {
  const _SensorCard({
    required this.title,
    required this.valueText,
    required this.color,
    required this.icon,
  });

  final String title;
  final String valueText;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: NikeStyle.cardShell(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 18),
          Text(
            valueText,
            style: Theme.of(context).textTheme.displaySmall?.copyWith(
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title.toUpperCase(),
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              letterSpacing: 1.5,
              color: Colors.white70,
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroHeader extends StatelessWidget {
  const _HeroHeader({required this.device, required this.userName});

  final DeviceSnapshot device;
  final String userName;

  @override
  Widget build(BuildContext context) {
    final temperature = device.temperature?.toStringAsFixed(1) ?? '--';
    final humidity = device.humidity?.toStringAsFixed(1) ?? '--';

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: NikeStyle.cardShell(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Welcome , $userName',
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: Colors.white60,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Living Room',
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: NikeStyle.accentSecondary,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Smart Living Room And Security',
            style: Theme.of(context)
                .textTheme
                .headlineMedium
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _HeroStat(label: 'Temperature', value: '$temperature°C'),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _HeroStat(label: 'Humidity', value: '$humidity%'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeroStat extends StatelessWidget {
  const _HeroStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.03),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: Colors.white70,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: Theme.of(context)
                .textTheme
                .headlineSmall
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({
    required this.label,
    required this.value,
    required this.active,
    required this.icon,
  });

  final String label;
  final String value;
  final bool active;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final color = active ? NikeStyle.accent : Colors.white24;
    return Column(
      children: [
        Icon(icon, color: color),
        const SizedBox(height: 8),
        Text(
          label.toUpperCase(),
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: Colors.white54,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Text(message, textAlign: TextAlign.center),
      ),
    );
  }
}
