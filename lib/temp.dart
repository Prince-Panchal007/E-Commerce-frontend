// lib/main.dart
// Single-file MonoShop demo
// - Riverpod state
// - SharedPreferences persistence (cart, favorites, profile)
// - Cached network images with hero transitions
// - Responsive to width AND height
// - Monochrome / white-first theme
import 'dart:convert';
import 'dart:math';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ProviderScope(child: MonoShopApp()));
}

/// ----------------- MODELS -----------------
class Product {
  final String id;
  final String title;
  final String description;
  final double price;
  final String category;
  final int rating;
  final String imageUrl; // network image

  Product({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.category,
    required this.rating,
    required this.imageUrl,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'price': price,
    'category': category,
    'rating': rating,
    'imageUrl': imageUrl,
  };

  factory Product.fromJson(Map<String, dynamic> j) => Product(
    id: j['id'],
    title: j['title'],
    description: j['description'],
    price: (j['price'] as num).toDouble(),
    category: j['category'],
    rating: j['rating'],
    imageUrl: j['imageUrl'],
  );
}

class CartItem {
  final String id;
  final Product product;
  int qty;
  CartItem({required this.id, required this.product, this.qty = 1});
  double get total => product.price * qty;

  Map<String, dynamic> toJson() => {'id': id, 'productId': product.id, 'qty': qty};

  factory CartItem.fromJson(Map<String, dynamic> j, Product product) =>
      CartItem(id: j['id'], product: product, qty: j['qty']);
}

enum OrderStatus { placed, processing, shipped, outForDelivery, delivered }

class Order {
  final String id;
  final List<CartItem> items;
  final double total;
  final OrderStatus status;
  final DateTime createdAt;

  Order({required this.id, required this.items, required this.total, required this.status, required this.createdAt});

  Map<String, dynamic> toJson() => {
    'id': id,
    'items': items.map((i) => i.toJson()).toList(),
    'total': total,
    'status': status.index,
    'createdAt': createdAt.toIso8601String(),
  };
}

/// ----------------- DUMMY PRODUCTS (with images) -----------------
/// We use stable placeholder images (picsum). You can swap URLs to real images later.
final List<Product> kDummyProducts = List.generate(14, (i) {
  final rand = Random(i * 31);
  final price = ((rand.nextDouble() * 90) + 10);
  final categories = ['Tech', 'Clothing', 'Home', 'Accessories'];
  final id = 'p_$i';
  // Use picsum.photos with seed to get deterministic images
  final imageUrl = 'https://picsum.photos/seed/mono_$i/600/600';
  return Product(
    id: id,
    title: ['Mono Watch', 'Classic Tee', 'Retro Headset', 'Slate Lamp'][i % 4] + ' ${i + 1}',
    description: 'Minimalist product with clean lines and high attention to detail. Monochrome design. ID $i.',
    price: double.parse(price.toStringAsFixed(2)),
    category: categories[i % categories.length],
    rating: 3 + (i % 3),
    imageUrl: imageUrl,
  );
});

/// ----------------- PROVIDERS & PERSISTENCE -----------------
// Products (read-only)
final productsProvider = Provider<List<Product>>((ref) => kDummyProducts);

/// Favorites (persisted)
final favoritesProvider = StateNotifierProvider<FavoritesNotifier, Set<String>>((ref) => FavoritesNotifier());

class FavoritesNotifier extends StateNotifier<Set<String>> {
  static const _key = 'mono_favs_v2';
  FavoritesNotifier() : super({}) {
    _load();
  }

  Future<void> _load() async {
    try {
      final sp = await SharedPreferences.getInstance();
      final list = sp.getStringList(_key) ?? [];
      state = Set<String>.from(list);
    } catch (_) {}
  }

  Future<void> _save() async {
    final sp = await SharedPreferences.getInstance();
    await sp.setStringList(_key, state.toList());
  }

  void toggle(String id) {
    final s = Set<String>.from(state);
    if (s.contains(id)) s.remove(id);
    else s.add(id);
    state = s;
    _save();
  }
}

/// Cart (persisted as simple map productId -> qty)
final cartProvider = StateNotifierProvider<CartNotifier, Map<String, CartItem>>((ref) => CartNotifier(ref));

class CartNotifier extends StateNotifier<Map<String, CartItem>> {
  static const _key = 'mono_cart_v2';
  final Ref ref;
  CartNotifier(this.ref) : super({}) {
    _load();
  }

  Future<void> _load() async {
    try {
      final sp = await SharedPreferences.getInstance();
      final str = sp.getString(_key);
      if (str == null) return;
      final Map<String, dynamic> map = json.decode(str);
      final products = ref.read(productsProvider);
      final byId = {for (var p in products) p.id: p};
      final restored = <String, CartItem>{};
      map.forEach((productId, qtyVal) {
        final qty = (qtyVal as num).toInt();
        final prod = byId[productId];
        if (prod != null && qty > 0) {
          restored[productId] = CartItem(id: 'c_$productId', product: prod, qty: qty);
        }
      });
      state = restored;
    } catch (_) {}
  }

  Future<void> _save() async {
    final sp = await SharedPreferences.getInstance();
    final toSave = {for (final e in state.entries) e.key: e.value.qty};
    await sp.setString(_key, json.encode(toSave));
  }

  void add(Product p) {
    final k = p.id;
    if (state.containsKey(k)) {
      state = {
        for (final e in state.entries)
          e.key: e.key == k ? CartItem(id: e.value.id, product: e.value.product, qty: e.value.qty + 1) : e.value
      };
    } else {
      state = {...state, k: CartItem(id: 'c_$k', product: p, qty: 1)};
    }
    _save();
  }

  void remove(String pid) {
    if (!state.containsKey(pid)) return;
    final cur = state[pid]!;
    if (cur.qty > 1) {
      state = {
        for (final e in state.entries)
          e.key: e.key == pid ? CartItem(id: e.value.id, product: e.value.product, qty: e.value.qty - 1) : e.value
      };
    } else {
      final copy = {...state}..remove(pid);
      state = copy;
    }
    _save();
  }

  void removeCompletely(String pid) {
    final copy = {...state}..remove(pid);
    state = copy;
    _save();
  }

  void clear() {
    state = {};
    _save();
  }
}

final cartTotalProvider = Provider<double>((ref) {
  final cart = ref.watch(cartProvider);
  return cart.values.fold(0.0, (s, it) => s + it.total);
});

/// Profile persisted
final profileProvider = StateNotifierProvider<ProfileNotifier, Profile>((ref) => ProfileNotifier());

class Profile {
  String name;
  String email;
  String address;
  Profile({required this.name, required this.email, required this.address});

  Map<String, dynamic> toJson() => {'name': name, 'email': email, 'address': address};
  factory Profile.fromJson(Map<String, dynamic> j) => Profile(name: j['name'], email: j['email'], address: j['address']);
}

class ProfileNotifier extends StateNotifier<Profile> {
  static const _key = 'mono_profile_v2';
  ProfileNotifier() : super(Profile(name: 'John Doe', email: 'john@example.com', address: '221B Mono St')) {
    _load();
  }

  Future<void> _load() async {
    try {
      final sp = await SharedPreferences.getInstance();
      final s = sp.getString(_key);
      if (s == null) return;
      final j = json.decode(s);
      state = Profile.fromJson(j);
    } catch (_) {}
  }

  Future<void> _save() async {
    final sp = await SharedPreferences.getInstance();
    await sp.setString(_key, json.encode(state.toJson()));
  }

  void update(Profile newProfile) {
    state = newProfile;
    _save();
  }
}

/// Orders (not persisted for simplicity)
final ordersProvider = StateNotifierProvider<OrdersNotifier, List<Order>>((ref) => OrdersNotifier());

class OrdersNotifier extends StateNotifier<List<Order>> {
  OrdersNotifier() : super([]);
  void placeOrder(List<CartItem> items) {
    final total = items.fold(0.0, (s, it) => s + it.total);
    final o = Order(id: 'o_${DateTime.now().millisecondsSinceEpoch}', items: items.map((it) => CartItem(id: it.id, product: it.product, qty: it.qty)).toList(), total: total, status: OrderStatus.placed, createdAt: DateTime.now());
    state = [o, ...state];
  }

  void advanceStatus(String orderId) {
    state = state.map((o) {
      if (o.id != orderId) return o;
      final next = _nextStatus(o.status);
      return Order(id: o.id, items: o.items, total: o.total, status: next, createdAt: o.createdAt);
    }).toList();
  }

  void setStatus(String id, OrderStatus s) {
    state = state.map((o) => o.id == id ? Order(id: o.id, items: o.items, total: o.total, status: s, createdAt: o.createdAt) : o).toList();
  }

  OrderStatus _nextStatus(OrderStatus s) {
    switch (s) {
      case OrderStatus.placed:
        return OrderStatus.processing;
      case OrderStatus.processing:
        return OrderStatus.shipped;
      case OrderStatus.shipped:
        return OrderStatus.outForDelivery;
      case OrderStatus.outForDelivery:
        return OrderStatus.delivered;
      case OrderStatus.delivered:
        return OrderStatus.delivered;
    }
  }
}

/// ----------------- THEME -----------------
final ThemeData appTheme = ThemeData(
  brightness: Brightness.dark,
  scaffoldBackgroundColor: Colors.black,
  colorScheme: ColorScheme.dark(
    background: Colors.black,
    surface: Colors.grey[900]!,
    primary: Colors.white,
    onPrimary: Colors.black,
    onSurface: Colors.white70,
  ),
  appBarTheme: const AppBarTheme(backgroundColor: Colors.transparent, elevation: 0, centerTitle: true),
  textTheme: const TextTheme(
    titleLarge: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700),
    bodyMedium: TextStyle(color: Colors.white70),
  ),
  cardTheme: CardTheme(color: Colors.grey[900], shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
  useMaterial3: true,
);

/// ----------------- APP -----------------
class MonoShopApp extends StatelessWidget {
  const MonoShopApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(title: 'MonoShop', theme: appTheme, debugShowCheckedModeBanner: false, home: const MainShell());
  }
}

/// ----------------- MAIN SHELL (Bottom Navigation) -----------------
class MainShell extends ConsumerStatefulWidget {
  const MainShell({super.key});
  @override
  ConsumerState<MainShell> createState() => _MainShellState();
}

class _MainShellState extends ConsumerState<MainShell> {
  int idx = 0;
  final pages = const [
    HomeSection(),
    WishlistSection(),
    OrdersSection(),
    CartSection(),
    ProfileSection(),
  ];
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: idx, children: pages),
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Colors.grey[900],
        currentIndex: idx,
        onTap: (i) => setState(() => idx = i),
        unselectedItemColor: Colors.white60,
        selectedItemColor: Colors.white,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_outlined), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.favorite_border), label: 'Wishlist'),
          BottomNavigationBarItem(icon: Icon(Icons.local_shipping_outlined), label: 'Orders'),
          BottomNavigationBarItem(icon: Icon(Icons.shopping_cart_outlined), label: 'Cart'),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: 'Profile'),
        ],
      ),
    );
  }
}

/// ----------------- HOME (responsive 2-columns minimum) -----------------
class HomeSection extends ConsumerWidget {
  const HomeSection({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final products = ref.watch(productsProvider);
    final favorites = ref.watch(favoritesProvider);

    return SafeArea(
      child: Column(children: [
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Row(children: [
            Expanded(
              child: TextField(
                onChanged: (v) {},
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Colors.grey[850],
                  hintText: 'Search products',
                  hintStyle: const TextStyle(color: Colors.white54),
                  prefixIcon: const Icon(Icons.search, color: Colors.white70),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                ),
              ),
            ),
            const SizedBox(width: 12),
            InkWell(
              onTap: () {},
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)),
                child: const Icon(Icons.filter_list, color: Colors.black),
              ),
            )
          ]),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 44,
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            scrollDirection: Axis.horizontal,
            children: const [
              SizedBox(width: 6),
              CategoryChip(label: 'All', active: true),
              CategoryChip(label: 'Tech'),
              CategoryChip(label: 'Clothing'),
              CategoryChip(label: 'Home'),
              CategoryChip(label: 'Accessories'),
              SizedBox(width: 6),
            ],
          ),
        ),
        const SizedBox(height: 12),
        // Grid
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final size = MediaQuery.of(context).size;
              final cols = _calcColumns(constraints.maxWidth, size.height);
              final aspect = _calcAspectRatio(constraints.maxWidth, size.height, cols);
              return AnimatedSwitcher(
                duration: const Duration(milliseconds: 350),
                child: GridView.builder(
                  key: ValueKey('$cols-$aspect'),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: cols,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: aspect,
                  ),
                  itemCount: products.length,
                  itemBuilder: (context, i) {
                    final p = products[i];
                    final isFav = favorites.contains(p.id);
                    return ProductCard(product: p, isFav: isFav);
                  },
                ),
              );
            },
          ),
        ),
      ]),
    );
  }

  /// Decide columns based on both width and height.
  static int _calcColumns(double width, double height) {
    // base on width
    int c = (width / 320).floor(); // ~320 per column baseline
    if (c < 1) c = 1;
    // if landscape (width > height), allow more columns
    if (width > height) {
      c += 1;
    }
    // clamp and ensure minimum 2 for typical phones (your earlier request)
    c = max(2, min(6, c));
    return c;
  }

  static double _calcAspectRatio(double width, double height, int cols) {
    // Make taller cards for narrow widths/large heights, squarer for wide screens.
    final base = (width / cols) / (height * 0.6);
    final aspect = base.clamp(0.7, 1.4);
    return aspect;
  }
}

class CategoryChip extends StatelessWidget {
  final String label;
  final bool active;
  const CategoryChip({required this.label, this.active = false, super.key});
  @override
  Widget build(BuildContext context) {
    final bool act = active;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: act ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white12),
        ),
        child: Text(label, style: TextStyle(color: act ? Colors.black : Colors.white70, fontWeight: FontWeight.w600)),
      ),
    );
  }
}

/// ----------------- WISHLIST -----------------
class WishlistSection extends ConsumerWidget {
  const WishlistSection({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favs = ref.watch(favoritesProvider);
    final prods = ref.watch(productsProvider).where((p) => favs.contains(p.id)).toList();
    return SafeArea(
      child: Column(children: [
        const SizedBox(height: 12),
        Center(child: Text('Wishlist', style: Theme.of(context).textTheme.titleLarge)),
        const SizedBox(height: 12),
        Expanded(
          child: prods.isEmpty
              ? const Center(child: Text('No favorites yet', style: TextStyle(color: Colors.white54)))
              : ListView.separated(
            padding: const EdgeInsets.all(12),
            itemCount: prods.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, i) {
              final p = prods[i];
              return Card(
                child: ListTile(
                  leading: CircleAvatar(backgroundColor: Colors.white, child: const Icon(Icons.device_unknown, color: Colors.black)),
                  title: Text(p.title),
                  subtitle: Text('\$${p.price.toStringAsFixed(2)}'),
                  trailing: IconButton(
                    icon: const Icon(Icons.add_shopping_cart_outlined),
                    onPressed: () {
                      ref.read(cartProvider.notifier).add(p);
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Added to cart'), backgroundColor: Colors.white24));
                    },
                  ),
                ),
              );
            },
          ),
        )
      ]),
    );
  }
}

/// ----------------- ORDERS & TRACKING -----------------
class OrdersSection extends ConsumerWidget {
  const OrdersSection({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orders = ref.watch(ordersProvider);
    return SafeArea(
      child: Column(children: [
        const SizedBox(height: 12),
        Center(child: Text('Orders', style: Theme.of(context).textTheme.titleLarge)),
        const SizedBox(height: 8),
        Expanded(
          child: orders.isEmpty
              ? const Center(child: Text('No orders yet. Place one from Cart!', style: TextStyle(color: Colors.white54)))
              : ListView.separated(
            padding: const EdgeInsets.all(12),
            itemCount: orders.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, i) {
              final o = orders[i];
              return Card(
                child: ListTile(
                  leading: CircleAvatar(backgroundColor: Colors.white, child: const Icon(Icons.local_shipping, color: Colors.black)),
                  title: Text('Order ${o.id.substring(o.id.length - 6)}'),
                  subtitle: Text('${o.items.length} items • \$${o.total.toStringAsFixed(2)}'),
                  trailing: Text(_statusLabel(o.status)),
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => OrderDetailScreen(orderId: o.id))),
                ),
              );
            },
          ),
        )
      ]),
    );
  }

  String _statusLabel(OrderStatus s) {
    switch (s) {
      case OrderStatus.placed:
        return 'Placed';
      case OrderStatus.processing:
        return 'Processing';
      case OrderStatus.shipped:
        return 'Shipped';
      case OrderStatus.outForDelivery:
        return 'Out for delivery';
      case OrderStatus.delivered:
        return 'Delivered';
    }
  }
}

class OrderDetailScreen extends ConsumerWidget {
  final String orderId;
  const OrderDetailScreen({required this.orderId, super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orders = ref.watch(ordersProvider);
    final order = orders.firstWhere((o) => o.id == orderId);
    final steps = [
      OrderStatus.placed,
      OrderStatus.processing,
      OrderStatus.shipped,
      OrderStatus.outForDelivery,
      OrderStatus.delivered
    ];
    final currentIndex = steps.indexOf(order.status);

    return Scaffold(
      appBar: AppBar(title: Text('Order ${order.id.substring(order.id.length - 6)}'), backgroundColor: Colors.transparent, elevation: 0),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          Text('Placed: ${order.createdAt}', style: const TextStyle(color: Colors.white60)),
          const SizedBox(height: 16),
          // Animated progress bar for order
          SizedBox(
            height: 14,
            child: LayoutBuilder(builder: (context, constraints) {
              final frac = (currentIndex + 1) / steps.length;
              return Stack(children: [
                Container(height: 14, width: double.infinity, decoration: BoxDecoration(color: Colors.grey[800], borderRadius: BorderRadius.circular(8))),
                AnimatedContainer(duration: const Duration(milliseconds: 600), height: 14, width: constraints.maxWidth * frac, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8))),
              ]);
            }),
          ),
          const SizedBox(height: 18),
          Expanded(
            child: ListView.builder(
              itemCount: steps.length,
              itemBuilder: (context, i) {
                final s = steps[i];
                final done = i <= currentIndex;
                return ListTile(
                  leading: CircleAvatar(backgroundColor: done ? Colors.white : Colors.transparent, child: Icon(_statusIcon(s), color: done ? Colors.black : Colors.white70)),
                  title: Text(_statusLabel(s)),
                  subtitle: Text(done ? 'Completed' : (i == currentIndex ? 'In progress' : 'Pending'), style: const TextStyle(color: Colors.white54)),
                );
              },
            ),
          ),
          Row(children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () {
                  ref.read(ordersProvider.notifier).setStatus(order.id, OrderStatus.placed);
                },
                child: const Text('Reset to Placed'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: Colors.black),
                onPressed: () {
                  ref.read(ordersProvider.notifier).advanceStatus(order.id);
                },
                child: const Text('Advance Status'),
              ),
            ),
          ])
        ]),
      ),
    );
  }

  IconData _statusIcon(OrderStatus s) {
    switch (s) {
      case OrderStatus.placed:
        return Icons.check_circle_outline;
      case OrderStatus.processing:
        return Icons.settings;
      case OrderStatus.shipped:
        return Icons.local_shipping;
      case OrderStatus.outForDelivery:
        return Icons.delivery_dining;
      case OrderStatus.delivered:
        return Icons.home;
    }
  }

  String _statusLabel(OrderStatus s) {
    switch (s) {
      case OrderStatus.placed:
        return 'Placed';
      case OrderStatus.processing:
        return 'Processing';
      case OrderStatus.shipped:
        return 'Shipped';
      case OrderStatus.outForDelivery:
        return 'Out for delivery';
      case OrderStatus.delivered:
        return 'Delivered';
    }
  }
}

/// ----------------- CART -----------------
class CartSection extends ConsumerWidget {
  const CartSection({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cart = ref.watch(cartProvider);
    final items = cart.values.toList();
    final total = ref.watch(cartTotalProvider);
    return SafeArea(
      child: Column(children: [
        const SizedBox(height: 12),
        Center(child: Text('Cart', style: Theme.of(context).textTheme.titleLarge)),
        const SizedBox(height: 12),
        Expanded(
          child: items.isEmpty
              ? const Center(child: Text('Your cart is empty', style: TextStyle(color: Colors.white54)))
              : ListView.separated(
            padding: const EdgeInsets.all(12),
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, i) {
              final it = items[i];
              return Card(
                child: ListTile(
                  leading: Hero(
                    tag: 'cart-${it.product.id}',
                    child: CircleAvatar(backgroundColor: Colors.white, child: CachedNetworkImage(imageUrl: it.product.imageUrl, width: 36, height: 36, fit: BoxFit.cover)),
                  ),
                  title: Text(it.product.title),
                  subtitle: Text('Qty ${it.qty} • \$${it.product.price.toStringAsFixed(2)}'),
                  trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                    IconButton(icon: const Icon(Icons.remove), onPressed: () => ref.read(cartProvider.notifier).remove(it.product.id)),
                    Text('${it.qty}'),
                    IconButton(icon: const Icon(Icons.add), onPressed: () => ref.read(cartProvider.notifier).add(it.product)),
                  ]),
                ),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Column(children: [
            Row(children: [
              const Text('Total', style: TextStyle(fontWeight: FontWeight.w700)),
              const Spacer(),
              Text('\$${total.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.w800)),
            ]),
            const SizedBox(height: 10),
            Row(children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => ref.read(cartProvider.notifier).clear(),
                  child: const Text('Clear Cart'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: Colors.black),
                  onPressed: items.isEmpty
                      ? null
                      : () {
                    final toOrder = items.map((it) => CartItem(id: it.id, product: it.product, qty: it.qty)).toList();
                    ref.read(ordersProvider.notifier).placeOrder(toOrder);
                    ref.read(cartProvider.notifier).clear();
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Order placed'), backgroundColor: Colors.white24));
                  },
                  child: const Text('Place Order'),
                ),
              ),
            ]),
          ]),
        )
      ]),
    );
  }
}

/// ----------------- PROFILE -----------------
class ProfileSection extends ConsumerWidget {
  const ProfileSection({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);
    final nameCtrl = TextEditingController(text: profile.name);
    final emailCtrl = TextEditingController(text: profile.email);
    final addrCtrl = TextEditingController(text: profile.address);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          const SizedBox(height: 8),
          CircleAvatar(radius: 44, backgroundColor: Colors.white, child: const Icon(Icons.person, color: Colors.black, size: 48)),
          const SizedBox(height: 12),
          Text(profile.name, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 4),
          Text(profile.email, style: const TextStyle(color: Colors.white54)),
          const SizedBox(height: 20),
          Expanded(
            child: ListView(children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Text('Edit Profile', style: TextStyle(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 8),
                    TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Name')),
                    const SizedBox(height: 8),
                    TextField(controller: emailCtrl, decoration: const InputDecoration(labelText: 'Email')),
                    const SizedBox(height: 8),
                    TextField(controller: addrCtrl, decoration: const InputDecoration(labelText: 'Address')),
                    const SizedBox(height: 12),
                    Row(children: [
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: Colors.black),
                        onPressed: () {
                          final updated = Profile(name: nameCtrl.text, email: emailCtrl.text, address: addrCtrl.text);
                          ref.read(profileProvider.notifier).update(updated);
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profile updated'), backgroundColor: Colors.white24));
                        },
                        child: const Text('Save'),
                      ),
                      const SizedBox(width: 12),
                      OutlinedButton(
                          onPressed: () {
                            nameCtrl.text = 'John Doe';
                            emailCtrl.text = 'john@example.com';
                            addrCtrl.text = '221B Mono St';
                          },
                          child: const Text('Reset')),
                    ])
                  ]),
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.help_outline),
                  title: const Text('Help & Support'),
                  subtitle: const Text('Contact / FAQs'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {},
                ),
              ),
            ]),
          )
        ]),
      ),
    );
  }
}

/// ----------------- PRODUCT CARD WIDGET (with hero & cached image) -----------------
class ProductCard extends ConsumerWidget {
  final Product product;
  final bool isFav;
  const ProductCard({required this.product, required this.isFav, super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      clipBehavior: Clip.hardEdge,
      child: InkWell(
        onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => ProductDetailScreen(product: product))),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          // image area with hero
          Container(
            height: 140,
            decoration: BoxDecoration(gradient: LinearGradient(colors: [Colors.grey[850]!, Colors.grey[800]!], begin: Alignment.topLeft, end: Alignment.bottomRight)),
            child: Center(
              child: Hero(
                tag: 'img-${product.id}',
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: CachedNetworkImage(
                    imageUrl: product.imageUrl,
                    width: 92,
                    height: 92,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => Container(width: 92, height: 92, color: Colors.white, child: Center(child: Icon(Icons.image, color: Colors.grey[800]))),
                    errorWidget: (context, url, err) => Container(width: 92, height: 92, color: Colors.white, child: const Icon(Icons.broken_image, color: Colors.black)),
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(child: Text(product.title, style: const TextStyle(fontWeight: FontWeight.w700))),
                IconButton(
                  icon: Icon(isFav ? Icons.favorite : Icons.favorite_border, color: isFav ? Colors.redAccent : Colors.white70),
                  onPressed: () => ref.read(favoritesProvider.notifier).toggle(product.id),
                )
              ]),
              const SizedBox(height: 6),
              Text('\$${product.price.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.w800)),
              const SizedBox(height: 6),
              Row(children: List.generate(5, (i) => Icon(i < product.rating ? Icons.star : Icons.star_border, size: 14, color: Colors.white70))),
            ]),
          )
        ]),
      ),
    );
  }
}

/// ----------------- PRODUCT DETAIL (hero + animations) -----------------
class ProductDetailScreen extends ConsumerWidget {
  final Product product;
  const ProductDetailScreen({required this.product, super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final inCartQty = ref.watch(cartProvider)[product.id]?.qty ?? 0;
    final isFav = ref.watch(favoritesProvider).contains(product.id);
    return Scaffold(
      appBar: AppBar(title: Text(product.title), backgroundColor: Colors.transparent, elevation: 0, actions: [
        IconButton(icon: const Icon(Icons.shopping_cart_outlined), onPressed: () {}),
      ]),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        // hero image larger
        Hero(
          tag: 'img-${product.id}',
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: CachedNetworkImage(
              imageUrl: product.imageUrl,
              height: 280,
              width: double.infinity,
              fit: BoxFit.cover,
              placeholder: (context, url) => Container(height: 280, color: Colors.white, child: Center(child: Icon(Icons.image, color: Colors.grey[800]))),
              errorWidget: (context, url, err) => Container(height: 280, color: Colors.white, child: const Icon(Icons.broken_image, color: Colors.black)),
            ),
          ),
        ),
        const SizedBox(height: 16),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 400),
          child: Text(product.title, key: ValueKey(product.id), style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
        ),
        const SizedBox(height: 8),
        Text(product.description, style: const TextStyle(color: Colors.white70)),
        const SizedBox(height: 12),
        Row(children: [
          Text('\$${product.price.toStringAsFixed(2)}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
          const Spacer(),
          IconButton(icon: Icon(isFav ? Icons.favorite : Icons.favorite_border), onPressed: () => ref.read(favoritesProvider.notifier).toggle(product.id))
        ]),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: Colors.black),
              onPressed: () {
                ref.read(cartProvider.notifier).add(product);
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Added ${product.title} • Qty ${inCartQty + 1}'), backgroundColor: Colors.white24, duration: const Duration(milliseconds: 900)));
              },
              icon: const Icon(Icons.add_shopping_cart_outlined),
              label: const Text('Add to cart'),
            ),
          ),
          const SizedBox(width: 12),
          OutlinedButton(
            onPressed: () {
              // quick buy (place single-item order)
              final item = CartItem(id: 'c_quick_${product.id}', product: product, qty: 1);
              ref.read(ordersProvider.notifier).placeOrder([item]);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Order placed (quick buy)'), backgroundColor: Colors.white24));
            },
            child: const Text('Buy Now'),
          )
        ])
      ]),
    );
  }
}
