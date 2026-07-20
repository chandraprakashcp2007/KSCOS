import 'package:flutter/material.dart';

class CampusMapService {
  // Logic for campus route coordinates
  static List<Offset> getBlockCRoute() {
    return [
      const Offset(50, 200),
      const Offset(100, 180),
      const Offset(150, 220),
      const Offset(200, 150),
      const Offset(250, 100),
    ];
  }
}
