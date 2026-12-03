import 'package:flutter_test/flutter_test.dart';
import 'package:kscos_canteen/shared/models/menu_item.dart';
import 'package:kscos_canteen/shared/models/shop.dart';
import 'package:kscos_canteen/shared/repositories/catalog_cache.dart';
import 'package:kscos_canteen/shared/repositories/catalog_search.dart';

void main() {
  const foodShop = Shop(
    id: 'food-a',
    name: 'Main Food Court',
    type: ShopType.mainFoodCourt,
    location: 'A block',
    timing: '9–5',
    isOpen: true,
    bannerUrl: '',
    description: 'Food',
    tags: [],
  );
  const xeroxShop = Shop(
    id: 'xerox-b',
    name: 'Xerox Centre',
    type: ShopType.xeroxCentre,
    location: 'B block',
    timing: '9–5',
    isOpen: false,
    bannerUrl: '',
    description: 'Print',
    tags: [],
  );
  const dosa = MenuItem(
    id: 'dosa-1',
    shopId: 'food-a',
    name: 'Masala Dosa',
    description: 'Crisp rice crepe',
    price: 55,
    category: 'Breakfast',
    imageUrl: '',
    isVeg: true,
    isAvailable: true,
    preparationTimeMinutes: 10,
    rating: 4.5,
  );
  const print = MenuItem(
    id: 'print-1',
    shopId: 'xerox-b',
    name: 'A4 Print',
    description: 'Black and white',
    price: 2,
    category: 'Printing',
    imageUrl: '',
    isVeg: false,
    isAvailable: false,
    preparationTimeMinutes: 5,
    rating: 4,
  );

  final entries = [
    CampusCatalogEntry(
      shop: foodShop,
      item: dosa,
      source: CatalogSource.server,
    ),
    CampusCatalogEntry(
      shop: xeroxShop,
      item: print,
      source: CatalogSource.cache,
    ),
  ];

  test('searches actual item and owning shop fields', () {
    expect(
      searchCampusCatalog(entries, query: 'masala').single.shop.id,
      'food-a',
    );
    expect(
      searchCampusCatalog(entries, query: 'xerox').single.item.id,
      'print-1',
    );
    expect(
      searchCampusCatalog(entries, query: 'printing').single.item.id,
      'print-1',
    );
  });

  test('availability, open-shop, vegetarian and price filters compose', () {
    expect(
      searchCampusCatalog(
        entries,
        query: '',
        availableOnly: true,
      ).map((entry) => entry.item.id),
      ['dosa-1'],
    );
    expect(
      searchCampusCatalog(
        entries,
        query: '',
        vegetarianOnly: true,
      ).map((entry) => entry.item.id),
      ['dosa-1'],
    );
    expect(
      searchCampusCatalog(
        entries,
        query: '',
        maximumPrice: 10,
      ).map((entry) => entry.item.id),
      ['print-1'],
    );
  });

  test('empty query returns catalog without substituting fixture results', () {
    final result = searchCampusCatalog(entries, query: '');
    expect(result.map((entry) => entry.item.id), ['dosa-1', 'print-1']);
    expect(result.last.source, CatalogSource.cache);
  });

  test('vegetarian filter excludes non-food shop items even if marked veg', () {
    const vegXeroxPrint = MenuItem(
      id: 'print-veg',
      shopId: 'xerox-b',
      name: 'Color Print',
      description: 'Color page',
      price: 10,
      category: 'Printing',
      imageUrl: '',
      isVeg: true,
      isAvailable: true,
      preparationTimeMinutes: 5,
      rating: 4.5,
    );
    final entriesWithVegXerox = [
      CampusCatalogEntry(
        shop: foodShop,
        item: dosa,
        source: CatalogSource.server,
      ),
      CampusCatalogEntry(
        shop: xeroxShop,
        item: vegXeroxPrint,
        source: CatalogSource.server,
      ),
    ];
    final results = searchCampusCatalog(
      entriesWithVegXerox,
      query: '',
      vegetarianOnly: true,
    );
    expect(results.map((e) => e.item.id), ['dosa-1']);
  });

  test(
    'deduplicates ids within a shop but isolates identical ids across shops',
    () {
      const secondFoodShop = Shop(
        id: 'food-b',
        name: 'B-Block Food Court',
        type: ShopType.bBlockFoodCourt,
        location: 'B block',
        timing: '9–5',
        bannerUrl: '',
        description: 'Food',
        tags: [],
      );
      const sameIdInSecondShop = MenuItem(
        id: 'dosa-1',
        shopId: 'food-b',
        name: 'B-Block Dosa',
        description: 'Dosa',
        price: 60,
        category: 'Breakfast',
        imageUrl: '',
      );

      final result = deduplicateCampusCatalogEntries([
        entries.first,
        entries.first,
        CampusCatalogEntry(
          shop: secondFoodShop,
          item: sameIdInSecondShop,
          source: CatalogSource.server,
        ),
      ]);

      expect(result, hasLength(2));
      expect(result.map((entry) => entry.shop.id), ['food-a', 'food-b']);
    },
  );

  test('rejects catalog items associated with the wrong shop', () {
    expect(
      () => deduplicateCampusCatalogEntries([
        CampusCatalogEntry(
          shop: foodShop,
          item: print,
          source: CatalogSource.server,
        ),
      ]),
      throwsFormatException,
    );
  });
}
