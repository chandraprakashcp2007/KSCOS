import 'package:flutter/material.dart';

/// AppSpacing - Centralized spacing registry for the KSCOS application.
/// 
/// This class provides standardized EdgeInsets and gaps to maintain
/// consistent white space and alignment throughout the UI.
final class AppSpacing {
  AppSpacing._();

  // ====================================================
  // EDGE INSETS (PADDING / MARGIN)
  // ====================================================
  
  static const EdgeInsets p4 = EdgeInsets.all(4.0);
  static const EdgeInsets p8 = EdgeInsets.all(8.0);
  static const EdgeInsets p12 = EdgeInsets.all(12.0);
  static const EdgeInsets p16 = EdgeInsets.all(16.0);
  static const EdgeInsets p20 = EdgeInsets.all(20.0);
  static const EdgeInsets p24 = EdgeInsets.all(24.0);
  static const EdgeInsets p32 = EdgeInsets.all(32.0);

  static const EdgeInsets h8 = EdgeInsets.symmetric(horizontal: 8.0);
  static const EdgeInsets h16 = EdgeInsets.symmetric(horizontal: 16.0);
  static const EdgeInsets h24 = EdgeInsets.symmetric(horizontal: 24.0);
  
  static const EdgeInsets v8 = EdgeInsets.symmetric(vertical: 8.0);
  static const EdgeInsets v16 = EdgeInsets.symmetric(vertical: 16.0);
  static const EdgeInsets v24 = EdgeInsets.symmetric(vertical: 24.0);

  static const EdgeInsets screenPadding = EdgeInsets.all(20.0);
  static const EdgeInsets cardPadding = EdgeInsets.all(16.0);

  // ====================================================
  // GAPS (FOR SIZED BOXES)
  // ====================================================

  static const Widget vGap4 = SizedBox(height: 4.0);
  static const Widget vGap8 = SizedBox(height: 8.0);
  static const Widget vGap12 = SizedBox(height: 12.0);
  static const Widget vGap16 = SizedBox(height: 16.0);
  static const Widget vGap24 = SizedBox(height: 24.0);
  static const Widget vGap32 = SizedBox(height: 32.0);
  static const Widget vGap48 = SizedBox(height: 48.0);

  static const Widget hGap4 = SizedBox(width: 4.0);
  static const Widget hGap8 = SizedBox(width: 8.0);
  static const Widget hGap12 = SizedBox(width: 12.0);
  static const Widget hGap16 = SizedBox(width: 16.0);
  static const Widget hGap24 = SizedBox(width: 24.0);
  static const Widget hGap32 = SizedBox(width: 32.0);

  // ====================================================
  // SLIVER GAPS
  // ====================================================

  static const Widget sliverGap8 = SliverToBoxAdapter(child: SizedBox(height: 8.0));
  static const Widget sliverGap16 = SliverToBoxAdapter(child: SizedBox(height: 16.0));
  static const Widget sliverGap24 = SliverToBoxAdapter(child: SizedBox(height: 24.0));
}
