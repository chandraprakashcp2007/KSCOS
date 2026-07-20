import 'package:equatable/equatable.dart';

class DeliveryPartner extends Equatable {
  final String id;
  final String name;
  final String staffId;
  final String imageUrl;
  final double rating;
  final String phoneNumber;
  final bool isOnline;
  final double lat;
  final double lng;

  const DeliveryPartner({
    required this.id,
    required this.name,
    required this.staffId,
    required this.imageUrl,
    required this.rating,
    required this.phoneNumber,
    this.isOnline = true,
    this.lat = 0,
    this.lng = 0,
  });

  @override
  List<Object?> get props => [id, name, staffId, imageUrl, rating, phoneNumber, isOnline, lat, lng];
}
