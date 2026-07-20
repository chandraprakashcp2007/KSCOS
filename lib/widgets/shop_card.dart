import 'package:flutter/material.dart';

class ShopCard extends StatelessWidget {
  final String shopName;
  final String description;
  final String imageUrl;
  final double rating;
  final bool isOpen;
  final String deliveryTime;
  final VoidCallback? onTap;

  const ShopCard({
    super.key,
    required this.shopName,
    required this.description,
    required this.imageUrl,
    required this.rating,
    required this.isOpen,
    required this.deliveryTime,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(25),
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 10,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(25),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 15,
              spreadRadius: 2,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [

            /// Shop Image
            ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(25),
                bottomLeft: Radius.circular(25),
              ),
              child: Image.network(
                imageUrl,
                width: 120,
                height: 120,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    width: 120,
                    height: 120,
                    color: Colors.grey.shade300,
                    child: const Icon(
                      Icons.store,
                      size: 50,
                      color: Colors.grey,
                    ),
                  );
                },
              ),
            ),

            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(15),
                child: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,
                  children: [

                    Text(
                      shopName,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 6),

                    Text(
                      description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.grey.shade700,
                        fontSize: 14,
                      ),
                    ),

                    const SizedBox(height: 12),

                    Row(
                      children: [

                        Container(
                          padding:
                          const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.orange,
                            borderRadius:
                            BorderRadius.circular(20),
                          ),
                          child: Row(
                            children: [

                              const Icon(
                                Icons.star,
                                color: Colors.white,
                                size: 14,
                              ),

                              const SizedBox(width: 3),

                              Text(
                                rating.toString(),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight:
                                  FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(width: 10),

                        Icon(
                          Icons.access_time,
                          size: 18,
                          color: Colors.grey.shade700,
                        ),

                        const SizedBox(width: 4),

                        Text(deliveryTime),
                      ],
                    ),

                    const SizedBox(height: 12),

                    Row(
                      children: [

                        Container(
                          padding:
                          const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: isOpen
                                ? Colors.green.shade100
                                : Colors.red.shade100,
                            borderRadius:
                            BorderRadius.circular(20),
                          ),
                          child: Text(
                            isOpen
                                ? "OPEN"
                                : "CLOSED",
                            style: TextStyle(
                              color: isOpen
                                  ? Colors.green
                                  : Colors.red,
                              fontWeight:
                              FontWeight.bold,
                            ),
                          ),
                        ),

                        const Spacer(),

                        const Icon(
                          Icons.arrow_forward_ios,
                          size: 18,
                          color: Colors.grey,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}