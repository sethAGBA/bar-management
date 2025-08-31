import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  runApp(BarManagementApp());
}

class BarManagementApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Bar Management',
      theme: ThemeData(
        primarySwatch: Colors.amber,
        visualDensity: VisualDensity.adaptivePlatformDensity,
        fontFamily: 'Roboto',
      ),
      home: MainScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class MainScreen extends StatefulWidget {
  @override
  _MainScreenState createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;
  bool isOnline = true;
  int notificationCount = 3;
  List<CartItem> cart = [];

  final List<Product> products = [
    Product(
      id: 1,
      name: 'Heineken',
      price: 1500,
      stock: 12,
      category: 'Bières',
      emoji: '🍺',
      status: ProductStatus.available,
    ),
    Product(
      id: 2,
      name: 'Cocktail Mojito',
      price: 3500,
      stock: 0,
      category: 'Cocktails',
      emoji: '🍸',
      status: ProductStatus.outOfStock,
    ),
    Product(
      id: 3,
      name: 'Coca Cola',
      price: 800,
      stock: 25,
      category: 'Soft',
      emoji: '🥤',
      status: ProductStatus.available,
    ),
    Product(
      id: 4,
      name: 'Whisky Jack',
      price: 8500,
      stock: 3,
      category: 'Spiritueux',
      emoji: '🥃',
      status: ProductStatus.lowStock,
    ),
    Product(
      id: 5,
      name: 'Pizza Margherita',
      price: 4500,
      stock: 8,
      category: 'Plats',
      emoji: '🍕',
      status: ProductStatus.available,
    ),
    Product(
      id: 6,
      name: 'Café Espresso',
      price: 1200,
      stock: 15,
      category: 'Café',
      emoji: '☕',
      status: ProductStatus.available,
    ),
  ];

  final List<Order> orders = [
    Order(
      id: 1,
      table: 'Table 5',
      items: 3,
      total: 8500,
      status: OrderStatus.pending,
      time: '14:30',
    ),
    Order(
      id: 2,
      table: 'Comptoir',
      items: 2,
      total: 3200,
      status: OrderStatus.completed,
      time: '14:25',
    ),
    Order(
      id: 3,
      table: 'Table 2',
      items: 5,
      total: 12800,
      status: OrderStatus.preparing,
      time: '14:35',
    ),
  ];

  void addToCart(Product product) {
    setState(() {
      final existingIndex = cart.indexWhere((item) => item.product.id == product.id);
      if (existingIndex >= 0) {
        cart[existingIndex].quantity++;
      } else {
        cart.add(CartItem(product: product, quantity: 1));
      }
    });
    
    HapticFeedback.lightImpact();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${product.name} ajouté au panier'),
        duration: Duration(milliseconds: 1500),
        backgroundColor: Colors.green,
      ),
    );
  }

  int getCartTotal() {
    return cart.fold(0, (total, item) => total + (item.product.price * item.quantity));
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> screens = [
      DashboardScreen(
        isOnline: isOnline,
        orders: orders,
        onNewOrder: () => setState(() => _currentIndex = 1),
        onManageProducts: () => setState(() => _currentIndex = 2),
      ),
      OrdersScreen(
        products: products,
        cart: cart,
        onAddToCart: addToCart,
        getCartTotal: getCartTotal,
      ),
      ProductsScreen(
        products: products,
        onAddToCart: addToCart,
      ),
      AnalyticsScreen(),
      SettingsScreen(),
    ];

    return Scaffold(
      appBar: CustomAppBar(
        title: _getScreenTitle(),
        isOnline: isOnline,
        notificationCount: notificationCount,
      ),
      body: IndexedStack(
        index: _currentIndex,
        children: screens,
      ),
      bottomNavigationBar: CustomBottomNavBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        cartCount: cart.length,
      ),
      floatingActionButton: _shouldShowFAB() 
        ? FloatingActionButton(
            onPressed: () => setState(() => _currentIndex = 1),
            backgroundColor: Colors.amber[600],
            child: Icon(Icons.add),
          )
        : null,
    );
  }

  String _getScreenTitle() {
    switch (_currentIndex) {
      case 0: return 'Tableau de Bord';
      case 1: return 'Commandes';
      case 2: return 'Produits';
      case 3: return 'Analytics';
      case 4: return 'Paramètres';
      default: return 'Bar Management';
    }
  }

  bool _shouldShowFAB() {
    return _currentIndex == 0 || _currentIndex == 1;
  }
}

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final bool isOnline;
  final int notificationCount;

  const CustomAppBar({
    Key? key,
    required this.title,
    required this.isOnline,
    required this.notificationCount,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.amber[600]!, Colors.orange[600]!],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
      ),
      child: AppBar(
        title: Text(
          title,
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: Icon(Icons.menu),
        actions: [
          Container(
            margin: EdgeInsets.only(right: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isOnline ? Icons.wifi : Icons.wifi_off,
                  size: 16,
                ),
                SizedBox(width: 4),
                Text(
                  isOnline ? 'En ligne' : 'Offline',
                  style: TextStyle(fontSize: 12),
                ),
              ],
            ),
          ),
          Stack(
            children: [
              IconButton(
                icon: Icon(Icons.notifications),
                onPressed: () {},
              ),
              if (notificationCount > 0)
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    padding: EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: Colors.red,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    constraints: BoxConstraints(
                      minWidth: 16,
                      minHeight: 16,
                    ),
                    child: Text(
                      '$notificationCount',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Size get preferredSize => Size.fromHeight(kToolbarHeight);
}

class CustomBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;
  final int cartCount;

  const CustomBottomNavBar({
    Key? key,
    required this.currentIndex,
    required this.onTap,
    required this.cartCount,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      type: BottomNavigationBarType.fixed,
      currentIndex: currentIndex,
      onTap: onTap,
      selectedItemColor: Colors.amber[600],
      unselectedItemColor: Colors.grey[600],
      items: [
        BottomNavigationBarItem(
          icon: Icon(Icons.dashboard),
          label: 'Dashboard',
        ),
        BottomNavigationBarItem(
          icon: Stack(
            children: [
              Icon(Icons.shopping_cart),
              if (cartCount > 0)
                Positioned(
                  right: 0,
                  top: 0,
                  child: Container(
                    padding: EdgeInsets.all(1),
                    decoration: BoxDecoration(
                      color: Colors.red,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    constraints: BoxConstraints(minWidth: 12, minHeight: 12),
                    child: Text(
                      '$cartCount',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 8,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
            ],
          ),
          label: 'Commandes',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.inventory),
          label: 'Produits',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.analytics),
          label: 'Analytics',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.settings),
          label: 'Paramètres',
        ),
      ],
    );
  }
}

class DashboardScreen extends StatelessWidget {
  final bool isOnline;
  final List<Order> orders;
  final VoidCallback onNewOrder;
  final VoidCallback onManageProducts;

  const DashboardScreen({
    Key? key,
    required this.isOnline,
    required this.orders,
    required this.onNewOrder,
    required this.onManageProducts,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Status Bar
          Container(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Bar Le Soleil - Service: 14:30',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          
          SizedBox(height: 16),
          
          // Métriques principales
          GridView.count(
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 1.4,
            children: [
              MetricCard(
                title: 'CA Aujourd\'hui',
                value: '45,230 FCFA',
                icon: Icons.trending_up,
                colors: [Colors.amber[600]!, Colors.orange[600]!],
              ),
              MetricCard(
                title: 'Commandes',
                value: '28',
                icon: Icons.shopping_cart,
                colors: [Colors.blue[600]!, Colors.indigo[600]!],
              ),
              MetricCard(
                title: 'Panier Moyen',
                value: '1,615 FCFA',
                icon: Icons.credit_card,
                colors: [Colors.green[600]!, Colors.lightGreen[600]!],
              ),
              MetricCard(
                title: 'Alertes Stock',
                value: '5',
                icon: Icons.warning,
                colors: [Colors.red[600]!, Colors.pink[600]!],
              ),
            ],
          ),
          
          SizedBox(height: 24),
          
          // Commandes récentes
          Card(
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.access_time, color: Colors.grey[600]),
                      SizedBox(width: 8),
                      Text(
                        'Commandes Récentes',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 16),
                  ...orders.map((order) => OrderListItem(order: order)).toList(),
                ],
              ),
            ),
          ),
          
          SizedBox(height: 24),
          
          // Actions rapides
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: onNewOrder,
                  icon: Icon(Icons.add),
                  label: Text('Nouvelle Commande'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.amber[600],
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              SizedBox(width: 16),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: onManageProducts,
                  icon: Icon(Icons.inventory),
                  label: Text('Gérer Stock'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue[600],
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class MetricCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final List<Color> colors;

  const MetricCard({
    Key? key,
    required this.title,
    required this.value,
    required this.icon,
    required this.colors,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: colors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      value,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                icon,
                color: Colors.white70,
                size: 28,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class OrderListItem extends StatelessWidget {
  final Order order;

  const OrderListItem({Key? key, required this.order}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    Color statusColor;
    switch (order.status) {
      case OrderStatus.completed:
        statusColor = Colors.green;
        break;
      case OrderStatus.preparing:
        statusColor = Colors.orange;
        break;
      default:
        statusColor = Colors.blue;
    }

    return Container(
      margin: EdgeInsets.only(bottom: 8),
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: statusColor,
              shape: BoxShape.circle,
            ),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  order.table,
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                Text(
                  '${order.items} articles - ${order.time}',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          Text(
            '${order.total.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},')} FCFA',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }
}

class ProductsScreen extends StatefulWidget {
  final List<Product> products;
  final Function(Product) onAddToCart;

  const ProductsScreen({
    Key? key,
    required this.products,
    required this.onAddToCart,
  }) : super(key: key);

  @override
  _ProductsScreenState createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  String selectedCategory = 'Tous';
  TextEditingController searchController = TextEditingController();

  List<String> get categories {
    final cats = widget.products.map((p) => p.category).toSet().toList();
    return ['Tous', ...cats];
  }

  List<Product> get filteredProducts {
    var filtered = widget.products;
    
    if (selectedCategory != 'Tous') {
      filtered = filtered.where((p) => p.category == selectedCategory).toList();
    }
    
    if (searchController.text.isNotEmpty) {
      filtered = filtered.where((p) => 
        p.name.toLowerCase().contains(searchController.text.toLowerCase())
      ).toList();
    }
    
    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.all(16),
          child: Column(
            children: [
              // Barre de recherche
              TextField(
                controller: searchController,
                decoration: InputDecoration(
                  hintText: 'Rechercher un produit...',
                  prefixIcon: Icon(Icons.search),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  filled: true,
                  fillColor: Colors.grey[100],
                ),
                onChanged: (value) => setState(() {}),
              ),
              
              SizedBox(height: 16),
              
              // Filtres catégories
              Container(
                height: 40,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: categories.length,
                  itemBuilder: (context, index) {
                    final category = categories[index];
                    final isSelected = category == selectedCategory;
                    
                    return Container(
                      margin: EdgeInsets.only(right: 8),
                      child: FilterChip(
                        label: Text(category),
                        selected: isSelected,
                        onSelected: (selected) {
                          setState(() {
                            selectedCategory = category;
                          });
                        },
                        backgroundColor: Colors.grey[100],
                        selectedColor: Colors.amber[600],
                        labelStyle: TextStyle(
                          color: isSelected ? Colors.white : Colors.black87,
                          fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        
        Expanded(
          child: GridView.builder(
            padding: EdgeInsets.symmetric(horizontal: 16),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 0.75,
            ),
            itemCount: filteredProducts.length,
            itemBuilder: (context, index) {
              return ProductCard(
                product: filteredProducts[index],
                onAddToCart: widget.onAddToCart,
              );
            },
          ),
        ),
      ],
    );
  }
}

class ProductCard extends StatelessWidget {
  final Product product;
  final Function(Product) onAddToCart;

  const ProductCard({
    Key? key,
    required this.product,
    required this.onAddToCart,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              product.emoji,
              style: TextStyle(fontSize: 40),
            ),
            SizedBox(height: 8),
            Text(
              product.name,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 4),
            Text(
              product.category,
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 12,
              ),
            ),
            SizedBox(height: 8),
            Text(
              '${product.price.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},')} FCFA',
              style: TextStyle(
                color: Colors.amber[600],
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            SizedBox(height: 8),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: _getStatusColor(product.status).withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'Stock: ${product.stock}',
                style: TextStyle(
                  color: _getStatusColor(product.status),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: product.status != ProductStatus.outOfStock 
                        ? () => onAddToCart(product)
                        : null,
                    icon: Icon(Icons.add, size: 16),
                    label: Text(
                      'Ajouter',
                      style: TextStyle(fontSize: 12),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: product.status != ProductStatus.outOfStock 
                          ? Colors.amber[600] 
                          : Colors.grey,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(vertical: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 8),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: IconButton(
                    onPressed: () {},
                    icon: Icon(Icons.edit, size: 16),
                    padding: EdgeInsets.all(8),
                    constraints: BoxConstraints(),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(ProductStatus status) {
    switch (status) {
      case ProductStatus.outOfStock:
        return Colors.red;
      case ProductStatus.lowStock:
        return Colors.orange;
      default:
        return Colors.green;
    }
  }
}

class OrdersScreen extends StatelessWidget {
  final List<Product> products;
  final List<CartItem> cart;
  final Function(Product) onAddToCart;
  final int Function() getCartTotal;

  const OrdersScreen({
    Key? key,
    required this.products,
    required this.cart,
    required this.onAddToCart,
    required this.getCartTotal,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Panier si non vide
        if (cart.isNotEmpty)
          Container(
            margin: EdgeInsets.all(16),
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.amber[50],
              border: Border.all(color: Colors.amber[200]!),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Panier (${cart.length} articles)',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Text(
                      '${getCartTotal().toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},')} FCFA',
                      style: TextStyle(
                        color: Colors.amber[600],
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 8),
                Container(
                  constraints: BoxConstraints(maxHeight: 100),
                  child: ListView.builder(
                    itemCount: cart.length,
                    itemBuilder: (context, index) {
                      final item = cart[index];
                      return Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${item.product.name} x${item.quantity}',
                            style: TextStyle(fontSize: 12),
                          ),
                          Text(
                            '${(item.product.price * item.quantity).toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},')} FCFA',
                            style: TextStyle(fontSize: 12),
                          ),
                        ],
                      );
                    },
                  ),
                ),
                SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      // Logique de validation de commande
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Commande validée !'),
                          backgroundColor: Colors.green,
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.amber[600],
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text('Valider la commande'),
                  ),
                ),
              ],
            ),
          ),
        
        // Modes de service
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {},
                  icon: Icon(Icons.qr_code_scanner),
                  label: Text('Scanner Table'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue[600],
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              SizedBox(width: 16),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {},
                  child: Text('Vente Comptoir'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green[600],
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        
        Expanded(
          child: ProductsScreen(
            products: products,
            onAddToCart: onAddToCart,
          ),
        ),
      ],
    );
  }
}

class AnalyticsScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Période sélectionnée
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.amber[50],
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.amber[200]!),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Période analysée',
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 12,
                      ),
                    ),
                    Text(
                      'Aujourd\'hui - 31 Août 2025',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
                Icon(
                  Icons.calendar_today,
                  color: Colors.amber[600],
                ),
              ],
            ),
          ),
          
          SizedBox(height: 24),
          
          // Métriques principales
          Text(
            'Performances du jour',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          
          SizedBox(height: 16),
          
          GridView.count(
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 1.2,
            children: [
              AnalyticsCard(
                title: 'Chiffre d\'affaires',
                value: '45,230 FCFA',
                variation: '+12.5%',
                isPositive: true,
                icon: Icons.trending_up,
                color: Colors.green,
              ),
              AnalyticsCard(
                title: 'Commandes',
                value: '28',
                variation: '+4',
                isPositive: true,
                icon: Icons.shopping_cart,
                color: Colors.blue,
              ),
              AnalyticsCard(
                title: 'Panier moyen',
                value: '1,615 FCFA',
                variation: '-3.2%',
                isPositive: false,
                icon: Icons.credit_card,
                color: Colors.orange,
              ),
              AnalyticsCard(
                title: 'Taux de fidélité',
                value: '67%',
                variation: '+2.1%',
                isPositive: true,
                icon: Icons.favorite,
                color: Colors.purple,
              ),
            ],
          ),
          
          SizedBox(height: 24),
          
          // Top produits
          Card(
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.star, color: Colors.amber[600]),
                      SizedBox(width: 8),
                      Text(
                        'Top 5 des ventes',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 16),
                  TopProductItem(
                    rank: 1,
                    name: 'Heineken',
                    emoji: '🍺',
                    quantity: 15,
                    revenue: 22500,
                  ),
                  TopProductItem(
                    rank: 2,
                    name: 'Pizza Margherita',
                    emoji: '🍕',
                    quantity: 8,
                    revenue: 36000,
                  ),
                  TopProductItem(
                    rank: 3,
                    name: 'Coca Cola',
                    emoji: '🥤',
                    quantity: 12,
                    revenue: 9600,
                  ),
                  TopProductItem(
                    rank: 4,
                    name: 'Café Espresso',
                    emoji: '☕',
                    quantity: 10,
                    revenue: 12000,
                  ),
                  TopProductItem(
                    rank: 5,
                    name: 'Whisky Jack',
                    emoji: '🥃',
                    quantity: 2,
                    revenue: 17000,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class AnalyticsCard extends StatelessWidget {
  final String title;
  final String value;
  final String variation;
  final bool isPositive;
  final IconData icon;
  final Color color;

  const AnalyticsCard({
    Key? key,
    required this.title,
    required this.value,
    required this.variation,
    required this.isPositive,
    required this.icon,
    required this.color,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(
                  icon,
                  color: color,
                  size: 24,
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: isPositive ? Colors.green[100] : Colors.red[100],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    variation,
                    style: TextStyle(
                      color: isPositive ? Colors.green[700] : Colors.red[700],
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  title,
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class TopProductItem extends StatelessWidget {
  final int rank;
  final String name;
  final String emoji;
  final int quantity;
  final int revenue;

  const TopProductItem({
    Key? key,
    required this.rank,
    required this.name,
    required this.emoji,
    required this.quantity,
    required this.revenue,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: rank <= 3 ? Colors.amber[600] : Colors.grey[400],
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                '$rank',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
          ),
          SizedBox(width: 12),
          Text(
            emoji,
            style: TextStyle(fontSize: 24),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                Text(
                  '$quantity vendus',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          Text(
            '${revenue.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},')} FCFA',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.green[600],
            ),
          ),
        ],
      ),
    );
  }
}

class SettingsScreen extends StatefulWidget {
  @override
  _SettingsScreenState createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool notificationsEnabled = true;
  bool darkModeEnabled = false;
  bool soundEnabled = true;
  String selectedLanguage = 'Français';

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Profil utilisateur
          Card(
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: Colors.amber[600],
                    child: Text(
                      'JD',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'John Doe',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'Manager - Bar Le Soleil',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 14,
                          ),
                        ),
                        Text(
                          'john.doe@example.com',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () {},
                    icon: Icon(Icons.edit),
                    color: Colors.amber[600],
                  ),
                ],
              ),
            ),
          ),
          
          SizedBox(height: 24),
          
          // Paramètres de l'application
          Text(
            'Paramètres de l\'application',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          
          SizedBox(height: 16),
          
          Card(
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                SettingsItem(
                  icon: Icons.notifications,
                  title: 'Notifications',
                  subtitle: 'Recevoir les alertes et notifications',
                  trailing: Switch(
                    value: notificationsEnabled,
                    onChanged: (value) {
                      setState(() {
                        notificationsEnabled = value;
                      });
                    },
                    activeColor: Colors.amber[600],
                  ),
                ),
                Divider(height: 1),
                SettingsItem(
                  icon: Icons.volume_up,
                  title: 'Sons',
                  subtitle: 'Sons des notifications et interactions',
                  trailing: Switch(
                    value: soundEnabled,
                    onChanged: (value) {
                      setState(() {
                        soundEnabled = value;
                      });
                    },
                    activeColor: Colors.amber[600],
                  ),
                ),
                Divider(height: 1),
                SettingsItem(
                  icon: Icons.language,
                  title: 'Langue',
                  subtitle: selectedLanguage,
                  trailing: Icon(Icons.chevron_right),
                  onTap: () {},
                ),
                Divider(height: 1),
                SettingsItem(
                  icon: Icons.print,
                  title: 'Imprimante',
                  subtitle: 'Configuration imprimante tickets',
                  trailing: Icon(Icons.chevron_right),
                  onTap: () {},
                ),
              ],
            ),
          ),
          
          SizedBox(height: 24),
          
          // Gestion des données
          Text(
            'Gestion des données',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          
          SizedBox(height: 16),
          
          Card(
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                SettingsItem(
                  icon: Icons.backup,
                  title: 'Sauvegarde',
                  subtitle: 'Dernière sauvegarde: Aujourd\'hui 12:30',
                  trailing: Icon(Icons.chevron_right),
                  onTap: () {},
                ),
                Divider(height: 1),
                SettingsItem(
                  icon: Icons.sync,
                  title: 'Synchronisation',
                  subtitle: 'Synchroniser avec le cloud',
                  trailing: Icon(Icons.chevron_right),
                  onTap: () {},
                ),
                Divider(height: 1),
                SettingsItem(
                  icon: Icons.download,
                  title: 'Exporter données',
                  subtitle: 'Télécharger rapports et données',
                  trailing: Icon(Icons.chevron_right),
                  onTap: () {},
                ),
              ],
            ),
          ),
          
          SizedBox(height: 24),
          
          // Support et aide
          Text(
            'Support et aide',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          
          SizedBox(height: 16),
          
          Card(
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                SettingsItem(
                  icon: Icons.help,
                  title: 'Centre d\'aide',
                  subtitle: 'FAQ et documentation',
                  trailing: Icon(Icons.chevron_right),
                  onTap: () {},
                ),
                Divider(height: 1),
                SettingsItem(
                  icon: Icons.contact_support,
                  title: 'Contacter le support',
                  subtitle: 'Aide technique et assistance',
                  trailing: Icon(Icons.chevron_right),
                  onTap: () {},
                ),
                Divider(height: 1),
                SettingsItem(
                  icon: Icons.info,
                  title: 'À propos',
                  subtitle: 'Version 1.0.0 - Build 100',
                  trailing: Icon(Icons.chevron_right),
                  onTap: () {},
                ),
              ],
            ),
          ),
          
          SizedBox(height: 32),
          
          // Bouton de déconnexion
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                _showLogoutDialog(context);
              },
              icon: Icon(Icons.logout),
              label: Text('Se déconnecter'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red[600],
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Déconnexion'),
          content: Text('Êtes-vous sûr de vouloir vous déconnecter ?'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text('Annuler'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                // Logique de déconnexion ici
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Déconnecté avec succès'),
                    backgroundColor: Colors.green,
                  ),
                );
              },
              child: Text(
                'Déconnecter',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );
  }
}

class SettingsItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Widget trailing;
  final VoidCallback? onTap;

  const SettingsItem({
    Key? key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.trailing,
    this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(
        padding: EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.amber[100],
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          icon,
          color: Colors.amber[600],
          size: 20,
        ),
      ),
      title: Text(
        title,
        style: TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(fontSize: 12),
      ),
      trailing: trailing,
      onTap: onTap,
    );
  }
}

// Classes de modèles de données
enum ProductStatus { available, lowStock, outOfStock }

enum OrderStatus { pending, preparing, completed, cancelled }

class Product {
  final int id;
  final String name;
  final int price;
  final int stock;
  final String category;
  final String emoji;
  final ProductStatus status;

  Product({
    required this.id,
    required this.name,
    required this.price,
    required this.stock,
    required this.category,
    required this.emoji,
    required this.status,
  });
}

class Order {
  final int id;
  final String table;
  final int items;
  final int total;
  final OrderStatus status;
  final String time;

  Order({
    required this.id,
    required this.table,
    required this.items,
    required this.total,
    required this.status,
    required this.time,
  });
}

class CartItem {
  final Product product;
  int quantity;

  CartItem({
    required this.product,
    required this.quantity,
  });
}