import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../widgets/internet_speed_card.dart';
import '../widgets/port_status_card.dart';
import '../widgets/router_card.dart';
import '../widgets/device_tile.dart';
import '../widgets/info_row.dart';
import '../widgets/wifi_access_card.dart';
class StatusScreen extends StatefulWidget {
  const StatusScreen({super.key});

  @override
  State<StatusScreen> createState() => _StatusScreenState();
}

class _StatusScreenState extends State<StatusScreen> {


  bool _isTestingSpeed = false;
  double _downloadSpeed = 0;
  double _uploadSpeed = 0;
  int _ping = 0;

  void _testInternetSpeed() async {
    setState(() => _isTestingSpeed = true);

    // Имитация теста скорости
    await Future.delayed(const Duration(seconds: 2));

    setState(() {
      _downloadSpeed = 85.7;
      _uploadSpeed = 32.4;
      _ping = 24;
      _isTestingSpeed = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'System Status',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 20),

                  // Карточки состояния системы
                  GridView.count(
                    crossAxisCount: MediaQuery.of(context).size.width > 600 ? 4 : 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    childAspectRatio: 1.2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    children: const [
                      RouterCard(
                        icon: Icons.memory,
                        title: 'CPU Usage',
                        value: '12%',
                        color: Colors.blue,
                      ),
                      RouterCard(
                        icon: Icons.storage,
                        title: 'Memory',
                        value: '256/512 MB',
                        color: Colors.green,
                      ),
                      RouterCard(
                        icon: Icons.timer,
                        title: 'Uptime',
                        value: '2 days 4h',
                        color: Colors.orange,
                      ),
                      RouterCard(
                        icon: Icons.network_check,
                        title: 'WAN IP',
                        value: '123.45.67.89',
                        color: Colors.purple,
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // Виджет скорости интернета
                  InternetSpeedCard(
                    downloadSpeed: _downloadSpeed,
                    uploadSpeed: _uploadSpeed,
                    ping: _ping,
                    isTesting: _isTestingSpeed,
                    onTestPressed: _testInternetSpeed,
                  ),

                  const SizedBox(height: 24),

                  // Виджет статуса портов
                  const Text(
                    'Ethernet Ports',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  GridView.count(
                    crossAxisCount: MediaQuery.of(context).size.width > 600 ? 4 : 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    childAspectRatio: 1.5,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                    children: const [
                      PortStatusCard(
                        portNumber: 1,
                        status: '1000 Mbps FDX',
                        speed: '1 Gbps',
                        isConnected: true,
                      ),
                      PortStatusCard(
                        portNumber: 2,
                        status: '100 Mbps HDX',
                        speed: '100 Mbps',
                        isConnected: true,
                      ),
                      PortStatusCard(
                        portNumber: 3,
                        status: 'Disconnected',
                        speed: '0 Mbps',
                        isConnected: false,
                      ),
                      PortStatusCard(
                        portNumber: 4,
                        status: 'Disconnected',
                        speed: '0 Mbps',
                        isConnected: false,
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),
                  _buildNetworkInfoSection(context),
                  const SizedBox(height: 24),
                  _buildWifiAccessSection(context),
                ],
              ),
            ),
          ),

          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                const Text(
                  'Connected Devices (3)',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                DeviceTile(
                  name: 'Smartphone',
                  ip: '192.168.0.105',
                  icon: Icons.phone_android,
                  isActive: true,
                  connectionType: 'Wi-Fi 5',
                  onPressed: () => _showDeviceDetails(context, 'Smartphone'),
                ),
                DeviceTile(
                  name: 'Laptop',
                  ip: '192.168.0.110',
                  icon: Icons.laptop,
                  isActive: true,
                  connectionType: 'Ethernet',
                  onPressed: () => _showDeviceDetails(context, 'Laptop'),
                ),
                DeviceTile(
                  name: 'Smart TV',
                  ip: '192.168.0.115',
                  icon: Icons.tv,
                  isActive: false,
                  connectionType: 'Wi-Fi 4',
                  onPressed: () => _showDeviceDetails(context, 'Smart TV'),
                ),
                const SizedBox(height: 24),
                _buildTrafficUsageSection(context),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  void _showDeviceDetails(BuildContext context, String deviceName) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('$deviceName Details'),
        content: const Text('Detailed device information would appear here'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _buildNetworkInfoSection(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Network Information',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            const InfoRow(title: 'Router Model', value: 'AX6000 Dual-Band', icon: Icons.router),
            const InfoRow(title: 'Firmware Version', value: 'v2.1.8', icon: Icons.system_update),
            const InfoRow(title: 'MAC Address', value: 'A4:3B:76:89:12:CD', icon: Icons.network_wifi),
            const InfoRow(title: 'DNS Server', value: '8.8.8.8, 8.8.4.4', icon: Icons.dns),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.copy, size: 18),
                label: const Text('Copy Network Info'),
                onPressed: () {
                  Clipboard.setData(const ClipboardData(
                    text: 'Router: AX6000\nMAC: A4:3B:76:89:12:CD\nIP: 192.168.0.1',
                  ));
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Network info copied'),
                      duration: Duration(seconds: 1),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWifiAccessSection(BuildContext context) {
    return WifiAccessCard(
      wifiName: 'MyHomeWiFi',
      wifiPassword: 'SecurePass123',
      encryptionType: 'WPA2',
    );
  }

  Widget _buildTrafficUsageSection(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Traffic Usage (Last 24h)',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            const InfoRow(title: 'Download', value: '3.2 GB', icon: Icons.download),
            const InfoRow(title: 'Upload', value: '1.1 GB', icon: Icons.upload),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: 0.65,
              backgroundColor: Colors.grey[200],
              valueColor: AlwaysStoppedAnimation<Color>(Colors.blue.shade600),
              minHeight: 8,
              borderRadius: BorderRadius.circular(4),
            ),
            const SizedBox(height: 8),
            const Text(
              '65% of monthly limit used',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  // Навигация к детальной статистике
                },
                child: const Text('View Detailed Statistics'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}