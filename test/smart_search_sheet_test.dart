import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:kscos_canteen/features/home/smart_search_sheet.dart';
import 'package:kscos_canteen/shared/models/menu_item.dart';
import 'package:kscos_canteen/shared/models/shop.dart';
import 'package:kscos_canteen/shared/providers/campus_providers.dart';
import 'package:kscos_canteen/shared/repositories/catalog_cache.dart';
import 'package:kscos_canteen/shared/repositories/catalog_search.dart';
import 'package:kscos_canteen/shared/repositories/supabase_campus_repository.dart';

void main() {
  const foodShop = Shop(
    id: 'shop-food-1',
    name: 'Main Food Court',
    type: ShopType.mainFoodCourt,
    location: 'Amenities Block',
    timing: '8am - 8pm',
    rating: 4.8,
    totalReviews: 100,
    isOpen: true,
    bannerUrl: '',
    description: 'Main food court stall',
    tags: ['Food'],
  );

  const closedFoodShop = Shop(
    id: 'shop-food-2',
    name: 'B Block Food Court',
    type: ShopType.bBlockFoodCourt,
    location: 'B Block',
    timing: '8am - 6pm',
    rating: 4.5,
    totalReviews: 50,
    isOpen: false,
    bannerUrl: '',
    description: 'B block stall',
    tags: ['Fast Food'],
  );

  const xeroxShop = Shop(
    id: 'shop-xerox-1',
    name: 'Xerox Centre',
    type: ShopType.xeroxCentre,
    location: 'Library',
    timing: '9am - 7pm',
    rating: 4.9,
    totalReviews: 200,
    isOpen: true,
    bannerUrl: '',
    description: 'Printing stall',
    tags: ['Print'],
  );

  const dosaItem = MenuItem(
    id: 'item-dosa',
    shopId: 'shop-food-1',
    name: 'Masala Dosa',
    description: 'Crispy rice crepe with potato masala',
    price: 55.0,
    category: 'Breakfast',
    imageUrl: '',
    isVeg: true,
    isAvailable: true,
    preparationTimeMinutes: 10,
    rating: 4.8,
  );

  const chickenItem = MenuItem(
    id: 'item-chicken',
    shopId: 'shop-food-1',
    name: 'Chicken Noodles',
    description: 'Spicy chicken fried noodles',
    price: 120.0,
    category: 'Chinese',
    imageUrl: '',
    isVeg: false,
    isAvailable: true,
    preparationTimeMinutes: 15,
    rating: 4.6,
  );

  const closedShopItem = MenuItem(
    id: 'item-puff',
    shopId: 'shop-food-2',
    name: 'Egg Puff',
    description: 'Fresh baked egg puff',
    price: 25.0,
    category: 'Snacks',
    imageUrl: '',
    isVeg: false,
    isAvailable: true,
    preparationTimeMinutes: 5,
    rating: 4.3,
  );

  const printItem = MenuItem(
    id: 'item-print',
    shopId: 'shop-xerox-1',
    name: 'A4 B&W Print',
    description: 'Laser black and white print',
    price: 2.0,
    category: 'Printing',
    imageUrl: '',
    isVeg: true,
    isAvailable: true,
    preparationTimeMinutes: 5,
    rating: 4.9,
  );

  final testEntries = [
    CampusCatalogEntry(
      shop: foodShop,
      item: dosaItem,
      source: CatalogSource.server,
    ),
    CampusCatalogEntry(
      shop: foodShop,
      item: chickenItem,
      source: CatalogSource.cache,
    ),
    CampusCatalogEntry(
      shop: closedFoodShop,
      item: closedShopItem,
      source: CatalogSource.server,
    ),
    CampusCatalogEntry(
      shop: xeroxShop,
      item: printItem,
      source: CatalogSource.fixture,
    ),
  ];

  Widget buildTestWidget({
    required List<CampusCatalogEntry> entries,
    Future<List<CampusCatalogEntry>> Function()? customFuture,
  }) {
    return ProviderScope(
      overrides: [
        searchableCampusCatalogProvider.overrideWith(
          (ref) =>
              customFuture != null ? customFuture() : Future.value(entries),
        ),
      ],
      child: const MaterialApp(
        home: Scaffold(
          body: Padding(padding: EdgeInsets.all(16), child: SmartSearchSheet()),
        ),
      ),
    );
  }

  testWidgets('renders search field and initial guidance message', (
    tester,
  ) async {
    await tester.pumpWidget(buildTestWidget(entries: testEntries));
    await tester.pumpAndSettle();

    expect(find.byType(TextField), findsOneWidget);
    expect(
      find.text('Search current campus shops and their catalogs.'),
      findsOneWidget,
    );
    expect(find.text('Available now'), findsOneWidget);
    expect(find.text('Vegetarian'), findsOneWidget);
    expect(find.text('Under ₹50'), findsOneWidget);
    expect(find.text('Under ₹100'), findsOneWidget);
  });

  testWidgets('filters items by query text, shows owning shop and price', (
    tester,
  ) async {
    await tester.pumpWidget(buildTestWidget(entries: testEntries));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Dosa');
    await tester.pumpAndSettle();

    expect(find.text('Masala Dosa'), findsOneWidget);
    expect(find.text('Main Food Court'), findsOneWidget);
    expect(find.text('₹55.00 · Breakfast'), findsOneWidget);
    expect(find.text('Current catalog'), findsOneWidget);
    expect(find.text('Chicken Noodles'), findsNothing);
  });

  testWidgets('clear search button resets query', (tester) async {
    await tester.pumpWidget(buildTestWidget(entries: testEntries));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Dosa');
    await tester.pumpAndSettle();
    expect(find.text('Masala Dosa'), findsOneWidget);

    final clearButton = find.byTooltip('Clear search');
    expect(clearButton, findsOneWidget);
    await tester.tap(clearButton);
    await tester.pumpAndSettle();

    expect(
      find.text('Search current campus shops and their catalogs.'),
      findsOneWidget,
    );
  });

  testWidgets('availability, vegetarian and max price filters work properly', (
    tester,
  ) async {
    await tester.pumpWidget(buildTestWidget(entries: testEntries));
    await tester.pumpAndSettle();

    // Tap Vegetarian filter chip
    await tester.tap(find.text('Vegetarian'));
    await tester.pumpAndSettle();

    expect(find.text('Masala Dosa'), findsOneWidget);
    expect(find.text('Chicken Noodles'), findsNothing);
    // Xerox item is excluded under vegetarian filter even if marked isVeg
    expect(find.text('A4 B&W Print'), findsNothing);

    // Tap Under ₹50 chip
    await tester.tap(find.text('Under ₹50'));
    await tester.pumpAndSettle();

    // Masala Dosa is 55.0, so under ₹50 should exclude it
    expect(find.text('Masala Dosa'), findsNothing);
  });

  testWidgets(
    'prevents adding sample fixture item or closed shop item to cart',
    (tester) async {
      await tester.pumpWidget(buildTestWidget(entries: testEntries));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'Print');
      await tester.pumpAndSettle();

      expect(find.text('A4 B&W Print'), findsOneWidget);
      expect(find.text('Sample catalog'), findsOneWidget);

      // The add to cart button should be disabled for sample item
      final iconButtons = tester.widgetList<IconButton>(
        find.byType(IconButton),
      );
      final addCartButton = iconButtons.firstWhere(
        (btn) => btn.tooltip == 'Sample item cannot be ordered',
      );
      expect(addCartButton.onPressed, isNull);

      // Check closed shop item
      await tester.enterText(find.byType(TextField), 'Puff');
      await tester.pumpAndSettle();

      expect(find.text('Egg Puff'), findsOneWidget);
      expect(find.text('Currently unavailable'), findsOneWidget);

      final closedIconButton = tester
          .widgetList<IconButton>(find.byType(IconButton))
          .firstWhere((btn) => btn.tooltip == 'Shop is closed');
      expect(closedIconButton.onPressed, isNull);
    },
  );

  testWidgets('adds orderable item to cart with correct shop identity', (
    tester,
  ) async {
    final container = ProviderContainer(
      overrides: [
        searchableCampusCatalogProvider.overrideWith(
          (ref) async => testEntries,
        ),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          home: Scaffold(
            body: Padding(
              padding: EdgeInsets.all(16),
              child: SmartSearchSheet(),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Dosa');
    await tester.pumpAndSettle();

    final addButton = find.byTooltip('Add to cart');
    expect(addButton, findsOneWidget);
    await tester.tap(addButton);
    await tester.pumpAndSettle();

    final cart = container.read(cartProvider);
    expect(cart.items, hasLength(1));
    expect(cart.items.first.item.id, 'item-dosa');
    expect(cart.activeShopName, 'Main Food Court');
    expect(cart.activeShopId, 'shop-food-1');
  });

  testWidgets('handles error state and retry action', (tester) async {
    var attempts = 0;
    final testRepo = _FailingCatalogRepository(
      onLoad: () {
        attempts++;
        if (attempts == 1) {
          throw Exception('Network error');
        }
      },
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          cachedCatalogRepositoryProvider.overrideWithValue(testRepo),
        ],
        child: const MaterialApp(
          home: Scaffold(
            body: Padding(
              padding: EdgeInsets.all(16),
              child: SmartSearchSheet(),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(
      find.text('Campus catalog is unavailable. Check your connection.'),
      findsOneWidget,
    );
    final retryButton = find.text('Retry');
    expect(retryButton, findsOneWidget);

    await tester.tap(retryButton);
    await tester.pumpAndSettle();

    expect(attempts, 2);
  });
}

class _FailingCatalogRepository extends CachedCatalogRepository {
  _FailingCatalogRepository({required this.onLoad})
    : super(
        remote: _DummyCampusRepository(),
        cache: SharedPreferencesCatalogCache(),
      );

  final VoidCallback onLoad;

  @override
  Future<CatalogSnapshot<Shop>> loadShops() async {
    onLoad();
    return CatalogSnapshot(
      items: [
        const Shop(
          id: 'shop-1',
          name: 'Food Stall',
          type: ShopType.mainFoodCourt,
          location: 'Block A',
          timing: '9-5',
          rating: 4.5,
          totalReviews: 10,
          isOpen: true,
          bannerUrl: '',
          description: '',
          tags: [],
        ),
      ],
      source: CatalogSource.server,
      updatedAt: DateTime.now(),
    );
  }

  @override
  Future<CatalogSnapshot<MenuItem>> loadMenuItems(String shopId) async {
    return CatalogSnapshot(
      items: [],
      source: CatalogSource.server,
      updatedAt: DateTime.now(),
    );
  }
}

class _DummyCampusRepository extends SupabaseCampusRepository {
  @override
  bool get isSupabaseInitialized => false;
}
