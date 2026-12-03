import 'package:flutter_test/flutter_test.dart';
import 'package:kscos_canteen/shared/models/menu_item.dart';
import 'package:kscos_canteen/shared/models/shop.dart';
import 'package:kscos_canteen/shared/repositories/catalog_cache.dart';
import 'package:kscos_canteen/shared/repositories/supabase_campus_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const shop = Shop(
    id: 'shop-xerox',
    name: 'Xerox Centre',
    type: ShopType.xeroxCentre,
    location: 'Block A',
    timing: '8:00–17:00',
    rating: 4.5,
    totalReviews: 12,
    isOpen: false,
    bannerUrl: 'https://example.test/banner.png',
    description: 'Print service',
    tags: ['PDF', 'Copies'],
  );

  const product = MenuItem(
    id: 'paper-a4',
    shopId: 'shop-xerox',
    name: 'A4 print',
    description: 'Black and white page',
    price: 2.0,
    category: 'Printing',
    imageUrl: 'https://example.test/paper.png',
    isVeg: true,
    isAvailable: false,
    preparationTimeMinutes: 5,
    rating: 4.2,
    customOptions: {
      'sides': ['single', 'double'],
    },
  );

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('shop and catalog records survive cache instance recreation', () async {
    final firstCache = SharedPreferencesCatalogCache();
    await firstCache.saveShops([shop]);
    await firstCache.saveMenuItems(shop.id, [product]);

    final restoredCache = SharedPreferencesCatalogCache();
    final restoredShop = (await restoredCache.loadShops())!.items.single;
    final restoredProduct = (await restoredCache.loadMenuItems(shop.id))!
        .items
        .single;

    expect(restoredShop.type, ShopType.xeroxCentre);
    expect(restoredShop.isOpen, isFalse);
    expect(restoredShop.tags, ['PDF', 'Copies']);
    expect(restoredProduct.price, 2.0);
    expect(restoredProduct.isAvailable, isFalse);
    expect(restoredProduct.customOptions, product.customOptions);
  });

  test(
    'product caches are isolated by shop and reject cross-shop records',
    () async {
      final cache = SharedPreferencesCatalogCache();
      await cache.saveMenuItems(shop.id, [product]);

      expect(await cache.loadMenuItems('another-shop'), isNull);
      await expectLater(
        () => cache.saveMenuItems('another-shop', [product]),
        throwsArgumentError,
      );
    },
  );

  test('corrupt or outdated cache is discarded instead of restored', () async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('catalog.shops.v1', '{not-json');
    final result = await SharedPreferencesCatalogCache().loadShops();
    expect(result, isNull);
    expect(prefs.containsKey('catalog.shops.v1'), isFalse);
  });

  test('offline repository uses shop cache and marks it stale', () async {
    final cache = SharedPreferencesCatalogCache();
    await cache.saveMenuItems(shop.id, [product]);
    final remote = _OfflineCampusRepository();
    final repository = CachedCatalogRepository(remote: remote, cache: cache);

    final snapshot = await repository.loadMenuItems(shop.id);

    expect(snapshot.source, CatalogSource.cache);
    expect(snapshot.isStale, isTrue);
    expect(snapshot.items.single.id, product.id);
    expect(remote.menuFetchCount, 0);
  });

  test('fixture fallback is identified when no saved catalog exists', () async {
    final repository = CachedCatalogRepository(
      remote: _OfflineCampusRepository(),
      cache: SharedPreferencesCatalogCache(),
    );

    final snapshot = await repository.loadMenuItems(shop.id);

    expect(snapshot.source, CatalogSource.fixture);
    expect(snapshot.updatedAt, isNull);
  });
}

class _OfflineCampusRepository extends SupabaseCampusRepository {
  _OfflineCampusRepository();

  int menuFetchCount = 0;

  @override
  bool get isSupabaseInitialized => false;

  @override
  Future<List<Shop>> fetchShops() async => const [];

  @override
  Future<List<MenuItem>> fetchMenuItemsForShop(String shopId) async {
    menuFetchCount++;
    return const [];
  }
}
