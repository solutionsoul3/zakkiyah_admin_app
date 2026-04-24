import 'package:flutter/material.dart';
import 'package:zakkiyah_admin_app/Views/home/tile_items_screen.dart';
import 'package:zakkiyah_admin_app/constants/images/images.dart';

class TherapyScreen extends StatelessWidget {
  const TherapyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const TileItemsScreen(
      title: 'Therapy',
      defaultAddImagePath: AppImages.therapy,
    );
  }
}
