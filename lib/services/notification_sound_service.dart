import 'package:audioplayers/audioplayers.dart';

class NotificationSoundService {
  NotificationSoundService._();

  /// Generic method to play any asset sound
  static Future<void> playNotificationSound(String assetPath) async {
    try {
      final AudioPlayer player = AudioPlayer();

      await player.setReleaseMode(ReleaseMode.release);
      await player.play(AssetSource(assetPath));

      player.onPlayerComplete.listen((_) async {
        await player.dispose();
      });
    } catch (e) {
      // ignore: avoid_print
      print("Sound Error: $e");
    }
  }

  /// Order Placed
  static Future<void> playOrderSound() async {
    await playNotificationSound('sounds/kscos_order.mp3');
  }

  /// Order Ready
  static Future<void> playReadySound() async {
    await playNotificationSound('sounds/kscos_ready.mp3');
  }

  /// AI Assistant
  static Future<void> playAISound() async {
    await playNotificationSound('sounds/kscos_ai.mp3');
  }

  /// Offer
  static Future<void> playOfferSound() async {
    await playNotificationSound('sounds/kscos_offer.mp3');
  }

  /// Alert
  static Future<void> playAlertSound() async {
    await playNotificationSound('sounds/kscos_alert.mp3');
  }
}