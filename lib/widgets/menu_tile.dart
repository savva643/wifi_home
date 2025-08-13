import 'package:flutter/material.dart';
import '../widgets/menu_item.dart';

class MenuTile extends StatelessWidget {
  final RouterMenuItem item;
  final bool isSelected;
  final VoidCallback onTap;

  const MenuTile({
    super.key,
    required this.item,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(item.icon),
      title: Text(item.title),
      selected: isSelected,
      selectedTileColor: Colors.blue.withOpacity(0.1),
      onTap: onTap,
    );
  }
}