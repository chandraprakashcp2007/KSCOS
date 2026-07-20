import 'package:audioplayers/audioplayers.dart';

class AudioService {
  static final AudioPlayer _player = AudioPlayer();

  static Future<void> playOrderAccepted() async {
    await _player.play(AssetSource('sounds/order_accepted.mp3'));
  }

  static Future<void> playCookingStarted() async {
    await _player.play(AssetSource('sounds/cooking_started.mp3'));
  }

  static Future<void> playFoodReady() async {
    await _player.play(AssetSource('sounds/food_ready.mp3'));
  }

  static Future<void> playDelivered() async {
    await _player.play(AssetSource('sounds/delivered_success.mp3'));
  }

  static Future<void> playAISuggestion() async {
    await _player.play(AssetSource('sounds/ai_suggestion.mp3'));
  }
}
