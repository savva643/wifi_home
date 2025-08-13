import 'package:flutter/material.dart';

class InternetSpeedCard extends StatelessWidget {
  final double downloadSpeed;
  final double uploadSpeed;
  final int ping;
  final bool isTesting;
  final VoidCallback onTestPressed;

  const InternetSpeedCard({
    super.key,
    required this.downloadSpeed,
    required this.uploadSpeed,
    required this.ping,
    required this.isTesting,
    required this.onTestPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.all(4),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Internet Speed',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildSpeedIndicator(
                  icon: Icons.download,
                  value: downloadSpeed,
                  label: 'Download',
                  color: Colors.blue,
                ),
                _buildSpeedIndicator(
                  icon: Icons.upload,
                  value: uploadSpeed,
                  label: 'Upload',
                  color: Colors.green,
                ),
                _buildPingIndicator(),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: isTesting
                    ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
                    : const Icon(Icons.speed),
                label: Text(isTesting ? 'Testing...' : 'Test Speed'),
                onPressed: isTesting ? null : onTestPressed,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSpeedIndicator({
    required IconData icon,
    required double value,
    required String label,
    required Color color,
  }) {
    return Column(
      children: [
        Icon(icon, color: color, size: 30),
        const SizedBox(height: 4),
        Text(
          '${value.toStringAsFixed(1)} Mbps',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: color,
            fontSize: 16,
          ),
        ),
        Text(
          label,
          style: const TextStyle(fontSize: 12),
        ),
      ],
    );
  }

  Widget _buildPingIndicator() {
    Color pingColor;
    if (ping < 50) {
      pingColor = Colors.green;
    } else if (ping < 100) {
      pingColor = Colors.orange;
    } else {
      pingColor = Colors.red;
    }

    return Column(
      children: [
        Icon(Icons.network_check, color: pingColor, size: 30),
        const SizedBox(height: 4),
        Text(
          '$ping ms',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: pingColor,
            fontSize: 16,
          ),
        ),
        const Text(
          'Ping',
          style: TextStyle(fontSize: 12),
        ),
      ],
    );
  }
}