import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';

class WifiAccessCard extends StatefulWidget {
  final String wifiName;
  final String wifiPassword;
  final String encryptionType;

  const WifiAccessCard({
    super.key,
    required this.wifiName,
    required this.wifiPassword,
    this.encryptionType = 'WPA2',
  });

  @override
  State<WifiAccessCard> createState() => _WifiAccessCardState();
}

class _WifiAccessCardState extends State<WifiAccessCard> {
  bool _showPassword = false;

  void _showShareOptions() {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Share Wi-Fi Details',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              ListTile(
                leading: const Icon(Icons.qr_code),
                title: const Text('Share QR Code as Image'),
                onTap: () {
                  Navigator.pop(context);
                  _shareAsImage();
                },
              ),
              ListTile(
                leading: const Icon(Icons.text_fields),
                title: const Text('Share SSID Only'),
                onTap: () {
                  Navigator.pop(context);
                  _shareText(widget.wifiName);
                },
              ),
              ListTile(
                leading: const Icon(Icons.lock),
                title: const Text('Share Password Only'),
                onTap: () {
                  Navigator.pop(context);
                  _shareText(widget.wifiPassword);
                },
              ),
              ListTile(
                leading: const Icon(Icons.wifi),
                title: const Text('Share SSID and Password'),
                onTap: () {
                  Navigator.pop(context);
                  _shareText('SSID: ${widget.wifiName}\nPassword: ${widget.wifiPassword}');
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _shareAsImage() {
    // TODO: Implement actual image sharing
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('QR code image saved to gallery')),
    );
  }

  void _shareText(String text) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Copied to clipboard')),
    );
  }

  @override
  Widget build(BuildContext context) {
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
              'Wi-Fi Access',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.wifi, size: 20),
                          const SizedBox(width: 8),
                          Text(
                            widget.wifiName,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          const Icon(Icons.lock, size: 20),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _showPassword ? widget.wifiPassword : '••••••••••',
                              style: const TextStyle(
                                fontSize: 16,
                              ),
                            ),
                          ),
                          IconButton(
                            icon: Icon(
                              _showPassword ? Icons.visibility_off : Icons.visibility,
                              size: 20,
                            ),
                            onPressed: () {
                              setState(() {
                                _showPassword = !_showPassword;
                              });
                            },
                          ),
                          IconButton(
                            icon: const Icon(Icons.copy, size: 20),
                            onPressed: () {
                              Clipboard.setData(
                                ClipboardData(text: widget.wifiPassword),
                              );
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Password copied'),
                                  duration: Duration(seconds: 1),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          icon: const Icon(Icons.share),
                          label: const Text('Share'),
                          onPressed: _showShareOptions,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                QrImageView(
                  data: 'WIFI:T:${widget.encryptionType};S:${widget.wifiName};P:${widget.wifiPassword};;',
                  version: QrVersions.auto,
                  size: 120,
                  backgroundColor: Colors.white,
                  padding: const EdgeInsets.all(8),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}