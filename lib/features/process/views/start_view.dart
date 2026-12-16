import 'package:flutter/material.dart';
import 'package:scan_products_noon_app/features/process/widgets/start_view_body.dart';

class StartView extends StatelessWidget {
  const StartView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(body: SafeArea(child: const StartViewBody()));
  }
}