import 'package:flutter/material.dart';
import 'package:wifi/screens/settings/admin_settings.dart';
import 'package:wifi/screens/settings/settings_screen.dart';
import 'package:wifi/screens/wireless/guest_network.dart';
import 'package:wifi/screens/wireless/wireless_advanced_screen.dart';
import '../widgets/menu_item.dart';
import '../widgets/adaptive_sidebar.dart';
import '../screens/status.dart';
import 'modules/installed_modules_screen.dart';
import 'network/dhcp_screen.dart';
import 'network/lan.dart';
import 'wireless/wireless.dart';
import 'vpn/vpn.dart';
import 'modules/modules.dart';
import 'network/wan_screen.dart';

class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey();
  final List<RouterMenuItem> _menuItems = const [
    RouterMenuItem(
      title: 'Status',
      icon: Icons.dashboard,
      screen: StatusScreen(),
    ),
    RouterMenuItem(
      title: 'Network',
      icon: Icons.lan,
      children: [
        RouterMenuItem(
          title: 'LAN Settings',
          icon: Icons.settings_ethernet,
          screen: LanScreen(),
        ),
        RouterMenuItem(
          title: 'WAN Settings',
          icon: Icons.public,
          screen: WanScreen(),
        ),
        RouterMenuItem(
          title: 'DHCP',
          icon: Icons.dns,
          screen: DhcpScreen(),
        ),
      ],
    ),
    RouterMenuItem(
      title: 'Wireless',
      icon: Icons.wifi,
      children: [
        RouterMenuItem(
          title: 'Basic Settings',
          icon: Icons.settings,
          screen: WirelessBasicScreen(),
        ),
        RouterMenuItem(
          title: 'Guest Network',
          icon: Icons.people,
          screen: GuestNetworkScreen(),
        ),
        RouterMenuItem(
          title: 'Advanced',
          icon: Icons.tune,
          screen: WirelessAdvancedScreen(),
        ),
      ],
    ),
    RouterMenuItem(
      title: 'VPN',
      icon: Icons.vpn_lock,
      children: [],
    ),
    RouterMenuItem(
      title: 'Modules',
      icon: Icons.extension,
      children: [
        RouterMenuItem(
          title: 'Market',
          icon: Icons.shop,
          screen: ModulesMarketScreen(),
        ),
        RouterMenuItem(
          title: 'Installed',
          icon: Icons.apps,
          screen: InstalledModulesScreen(),
        ),
      ],
    ),
  ];

  RouterMenuItem? _selectedItem;

  @override
  void initState() {
    super.initState();
    _selectedItem = _menuItems.first;
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 768;

    return Scaffold(
      key: _scaffoldKey,
      appBar: AppBar(
        title: Text(_selectedItem?.title ?? 'Router Admin'),
        leading: isMobile
            ? IconButton(
          icon: const Icon(Icons.menu),
          onPressed: () => _scaffoldKey.currentState?.openDrawer(),
        )
            : null,
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const SettingsScreen(),
              ),
            );},
          ),
        ],
      ),
      drawer: isMobile ? _buildMobileDrawer() : null,
      body: _buildBody(isMobile),
    );
  }

  Widget _buildBody(bool isMobile) {
    if (isMobile) {
      return _selectedItem?.screen ?? Container();
    } else {
      return Row(
        children: [
          _buildDesktopMenu(),
          Expanded(
            child: _selectedItem?.screen ?? Container(),
          ),
        ],
      );
    }
  }

  Widget _buildMobileDrawer() {
    return Drawer(
      width: 280,
      child: ListView(
        children: [
          const DrawerHeader(
            child: Text('Router Menu'),
          ),
          ..._buildMenuItems(_menuItems),
        ],
      ),
    );
  }

  Widget _buildDesktopMenu() {
    return Container(
      width: 280,
      decoration: BoxDecoration(
        border: Border(
          right: BorderSide(
            color: Colors.grey.shade300,
            width: 1,
          ),
        ),
      ),
      child: ListView(
        children: _buildMenuItems(_menuItems),
      ),
    );
  }

  List<Widget> _buildMenuItems(List<RouterMenuItem> items) {
    return items.map((item) {
      if (item.children != null) {
        return ExpansionTile(
          leading: Icon(item.icon),
          title: Text(item.title),
          children: _buildMenuItems(item.children!),
        );
      } else {
        return ListTile(
          leading: Icon(item.icon),
          title: Text(item.title),
          selected: _selectedItem == item,
          onTap: () {
            setState(() => _selectedItem = item);
            if (MediaQuery.of(context).size.width < 768) {
              Navigator.pop(context);
            }
          },
        );
      }
    }).toList();
  }
}