import 'package:flutter/material.dart';
import 'package:scan_products_noon_app/features/process/views/start_view.dart';

void main() {
  runApp(const SPN());
}

class SPN extends StatelessWidget {
  const SPN({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home:StartView() ,
    );
  }
}