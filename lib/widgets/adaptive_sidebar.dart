import 'package:flutter/material.dart';
import 'menu_item.dart';
import 'menu_tile.dart';

class AdaptiveSidebar extends StatelessWidget {
  final List<RouterMenuItem> menuItems;
  final RouterMenuItem? selectedItem;
  final Function(RouterMenuItem) onItemSelected;

  const AdaptiveSidebar({
    super.key,
    required this.menuItems,
    required this.selectedItem,
    required this.onItemSelected,
  });

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 768;

    return isMobile ? _buildMobileLayout(context) : _buildDesktopLayout(context);
  }

  Widget _buildDesktopLayout(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Боковое меню для ПК
        Container(
          width: 280,
          color: Theme.of(context).colorScheme.surface,
          child: SingleChildScrollView(
            child: Column(
              children: [
                const SizedBox(height: 16),
                ..._buildMenuItems(menuItems, context),
              ],
            ),
          ),
        ),
        // Вертикальный разделитель
        Container(
          width: 1,
          color: Colors.grey.shade300,
        ),
        // Основное содержимое
        Expanded(
          child: selectedItem?.screen ?? const Center(child: Text('Select a menu item')),
        ),
      ],
    );
  }

  Widget _buildMobileLayout(BuildContext context) {
    return Scaffold(
      drawer: Drawer(
        width: 280,
        child: Column(
          children: [
            const DrawerHeader(
              child: Center(
                child: Text(
                  'Router Menu',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: _buildMenuItems(menuItems, context),
                ),
              ),
            ),
          ],
        ),
      ),
      body: selectedItem?.screen ?? const Center(child: Text('Select a menu item')),
    );
  }

  List<Widget> _buildMenuItems(List<RouterMenuItem> items, BuildContext context) {
    return items.map((item) {
      if (item.children != null) {
        return ExpansionTile(
          leading: Icon(item.icon, color: Theme.of(context).iconTheme.color),
          title: Text(item.title),
          initiallyExpanded: true,
          children: _buildMenuItems(item.children!, context),
        );
      } else {
        return MenuTile(
          item: item,
          isSelected: selectedItem == item,
          onTap: () {
            onItemSelected(item);
            if (MediaQuery.of(context).size.width < 768) {
              Navigator.pop(context);
            }
          },
        );
      }
    }).toList();
  }
}