import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../config/app_theme.dart';

/// Panel gelap dengan ujung bawah melengkung. Ciri khas tampilan aplikasi.
/// Isi diberi jarak dari ujung lengkung agar tidak terpotong.
class PanelLengkung extends StatelessWidget {
  final Widget child;

  const PanelLengkung({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          color: AppColors.rimba,
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(40)),
        ),
        padding: EdgeInsets.fromLTRB(
          24,
          MediaQuery.paddingOf(context).top + 12,
          24,
          28,
        ),
        child: child,
      ),
    );
  }
}
