import 'package:flutter/material.dart';
import 'package:zakkiyah_admin_app/Views/home/tile_items_screen.dart';
import 'package:zakkiyah_admin_app/constants/images/images.dart';

class TypeScreen extends StatelessWidget {
  const TypeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const TileItemsScreen(
      title: 'Type',
      defaultAddImagePath: AppImages.type,
    );
  }
}
