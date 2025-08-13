import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

class AdaptiveScaffold extends StatefulWidget {
  final int currentIndex;
  final ValueChanged<int> onNavigationChanged;
  final Widget child;
  final String? title;

  const AdaptiveScaffold({
    super.key,
    required this.currentIndex,
    required this.onNavigationChanged,
    required this.child,
    this.title,
  });

  @override
  State<AdaptiveScaffold> createState() => _AdaptiveScaffoldState();
}

class _AdaptiveScaffoldState extends State<AdaptiveScaffold> {
  final ScrollController _scrollController = ScrollController();
  bool _showAppBar = true;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_handleScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _handleScroll() {
    if (_scrollController.position.userScrollDirection == ScrollDirection.forward) {
      if (!_showAppBar) setState(() => _showAppBar = true);
    } else if (_scrollController.position.userScrollDirection == ScrollDirection.reverse) {
      if (_showAppBar) setState(() => _showAppBar = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;

    return Scaffold(
      appBar: _showAppBar ? _buildAppBar(context) : null,
      body: isMobile ? _buildMobileBody() : _buildDesktopLayout(context),
      drawer: isMobile ? _buildMobileDrawer(context) : null,
    );
  }

  AppBar _buildAppBar(BuildContext context) {
    return AppBar(
      title: Text(widget.title ?? 'Router Admin'),
      actions: _buildAppBarActions(),
    );
  }

  Widget _buildMobileBody() {
    return NotificationListener<UserScrollNotification>(
      onNotification: (notification) {
        final direction = notification.direction;
        if (direction == ScrollDirection.forward && !_showAppBar) {
          setState(() => _showAppBar = true);
        } else if (direction == ScrollDirection.reverse && _showAppBar) {
          setState(() => _showAppBar = false);
        }
        return true;
      },
      child: widget.child,
    );
  }

  Widget _buildDesktopLayout(BuildContext context) {
    return Row(
      children: [
        NavigationRail(
          selectedIndex: widget.currentIndex,
          onDestinationSelected: widget.onNavigationChanged,
          labelType: NavigationRailLabelType.all,
          destinations: const [
            NavigationRailDestination(
              icon: Icon(Icons.dashboard),
              label: Text('Status'),
            ),
            NavigationRailDestination(
              icon: Icon(Icons.lan),
              label: Text('Network'),
            ),
            NavigationRailDestination(
              icon: Icon(Icons.wifi),
              label: Text('Wireless'),
            ),
            NavigationRailDestination(
              icon: Icon(Icons.vpn_lock),
              label: Text('VPN'),
            ),
            NavigationRailDestination(
              icon: Icon(Icons.extension),
              label: Text('Modules'),
            ),
          ],
        ),
        const VerticalDivider(thickness: 1, width: 1),
        Expanded(child: widget.child),
      ],
    );
  }


  Widget _buildMobileDrawer(BuildContext context) {
    return Drawer(
      child: ListView(
        children: [
          const DrawerHeader(
            child: Text('Router Menu'),
          ),
          ..._buildDrawerItems(context),
        ],
      ),
    );
  }

  List<Widget> _buildDrawerItems(BuildContext context) {
    return [
      _buildDrawerItem(Icons.dashboard, 'Status', 0, context),
      _buildDrawerItem(Icons.lan, 'Network', 1, context),
      _buildDrawerItem(Icons.wifi, 'Wireless', 2, context),
      _buildDrawerItem(Icons.vpn_lock, 'VPN', 3, context),
      _buildDrawerItem(Icons.extension, 'Modules', 4, context),
    ];
  }

  Widget _buildDrawerItem(IconData icon, String label, int index, BuildContext context) {
    return ListTile(
      leading: Icon(icon),
      title: Text(label),
      selected: widget.currentIndex == index,
      onTap: () {
        Navigator.pop(context);
        widget.onNavigationChanged(index);
      },
    );
  }

  List<Widget> _buildAppBarActions() {
    return [
      IconButton(
        icon: const Icon(Icons.refresh),
        onPressed: () {},
      ),
      IconButton(
        icon: const Icon(Icons.settings),
        onPressed: () {},
      ),
    ];
  }
}