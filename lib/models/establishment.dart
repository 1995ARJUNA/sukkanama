class Establishment {
  final String id;
  final String name;
  final int availableRooms;
  final double totalPrice;
  final double rating;
  final int reviewCount;
  final double advancePercentage;
  final bool isAdvanceRefundable;
  final List<String> facilities;

  Establishment({
    required this.id,
    required this.name,
    required this.availableRooms,
    required this.totalPrice,
    required this.rating,
    required this.reviewCount,
    required this.advancePercentage,
    required this.isAdvanceRefundable,
    required this.facilities,
  });
}
