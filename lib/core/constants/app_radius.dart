import 'package:flutter/material.dart';

/// AppRadius - Centralized border radius registry for the KSCOS application.
/// 
/// This class defines standardized corner radii for buttons, cards, 
/// dialogs, and other components to ensure a consistent visual language.
final class AppRadius {
  AppRadius._();

  // ====================================================
  // BASE RADIUS VALUES
  // ====================================================
  
  static const double r4 = 4.0;
  static const double r8 = 8.0;
  static const double r12 = 12.0;
  static const double r16 = 16.0;
  static const double r20 = 20.0;
  static const double r24 = 24.0;
  static const double r32 = 32.0;
  static const double rCircle = 999.0;

  // ====================================================
  // COMPONENT RADIUS
  // ====================================================

  static const double button = r12;
  static const double card = r16;
  static const double dialog = r24;
  static const double bottomSheet = r32;
  static const double chip = rCircle;
  static const double input = r12;

  // ====================================================
  // BORDER RADIUS OBJECTS
  // ====================================================

  static const BorderRadius br4 = BorderRadius.all(Radius.circular(r4));
  static const BorderRadius br8 = BorderRadius.all(Radius.circular(r8));
  static const BorderRadius br12 = BorderRadius.all(Radius.circular(r12));
  static const BorderRadius br16 = BorderRadius.all(Radius.circular(r16));
  static const BorderRadius br24 = BorderRadius.all(Radius.circular(r24));
  static const BorderRadius br32 = BorderRadius.all(Radius.circular(r32));
  static const BorderRadius brCircle = BorderRadius.all(Radius.circular(rCircle));

  static const BorderRadius top16 = BorderRadius.vertical(top: Radius.circular(r16));
  static const BorderRadius top32 = BorderRadius.vertical(top: Radius.circular(r32));
  
  static const BorderRadius bottom16 = BorderRadius.vertical(bottom: Radius.circular(r16));
}
