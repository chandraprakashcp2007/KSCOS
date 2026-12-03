class InventoryOverviewSummary {
  const InventoryOverviewSummary({
    required this.trackedProducts,
    required this.lowStockProducts,
    required this.outOfStockProducts,
    required this.trackedUnits,
  });

  final int trackedProducts;
  final int lowStockProducts;
  final int outOfStockProducts;
  final int trackedUnits;

  factory InventoryOverviewSummary.fromStockLevels(
    Iterable<({int quantity, int lowStockThreshold})> stockLevels,
  ) {
    var low = 0;
    var out = 0;
    var units = 0;
    var tracked = 0;
    for (final stock in stockLevels) {
      tracked++;
      units += stock.quantity;
      if (stock.quantity == 0) {
        out++;
      } else if (stock.quantity <= stock.lowStockThreshold) {
        low++;
      }
    }
    return InventoryOverviewSummary(
      trackedProducts: tracked,
      lowStockProducts: low,
      outOfStockProducts: out,
      trackedUnits: units,
    );
  }
}
