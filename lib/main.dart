import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  import 'package:flutter/material.dart';

  void main() {
    runApp(const MyApp());
  }

  class MyApp extends StatelessWidget {
    const MyApp({super.key});

    @override
    Widget build(BuildContext context) {
      return MaterialApp(
        title: 'Catalogue de produits',
        theme: ThemeData(
          primarySwatch: Colors.blue,
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        ),
        home: const HomePage(),
      );
    }
  }

  // ----- Model -----
  class Product {
    final String name;
    final double price;
    final String description;
    bool isFavorite;

    Product({required this.name, required this.price, required this.description, this.isFavorite = false});
  }

  enum PriceSort { none, lowToHigh, highToLow }

  // ----- Home Page -----
  class HomePage extends StatefulWidget {
    const HomePage({super.key});

    @override
    State<HomePage> createState() => _HomePageState();
  }

  class _HomePageState extends State<HomePage> {
    List<Product> _products = [
      Product(name: 'Cahier', price: 12.5, description: 'Cahier A5, 100 pages'),
      Product(name: 'Stylo', price: 3.0, description: 'Stylo bille noir'),
      Product(name: 'Sac', price: 150.0, description: 'Sac à dos en tissu résistant'),
    ];

    List<Product> _cart = [];
    List<Product> _favorites = [];
    PriceSort _sort = PriceSort.none;

    void _addToCart(Product p) {
      setState(() {
        _cart.add(p);
      });
    }

    void _toggleFavorite(Product product) {
      setState(() {
        product.isFavorite = !product.isFavorite;
        if (product.isFavorite) {
          if (!_favorites.contains(product)) _favorites.add(product);
        } else {
          _favorites.remove(product);
        }
      });
    }

    void _addProduct(Product p) {
      setState(() {
        _products.add(p);
        _applySort();
      });
    }

    void _applySort() {
      setState(() {
        if (_sort == PriceSort.lowToHigh) {
          _products.sort((a, b) => a.price.compareTo(b.price));
        } else if (_sort == PriceSort.highToLow) {
          _products.sort((a, b) => b.price.compareTo(a.price));
        }
        // if none, keep insertion order (we won't reorder)
      });
    }

    void _setSort(PriceSort s) {
      setState(() {
        _sort = s;
        _applySort();
      });
    }

    void _removeFromCart(Product p) {
      setState(() {
        _cart.remove(p);
      });
    }

    @override
    Widget build(BuildContext context) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Catalogue de produits'),
          actions: [
            // Sorting menu
            PopupMenuButton<PriceSort>(
              onSelected: (s) => _setSort(s),
              itemBuilder: (context) => [
                const PopupMenuItem(value: PriceSort.none, child: Text('Aucun tri')),
                const PopupMenuItem(value: PriceSort.lowToHigh, child: Text('Prix: bas → haut')),
                const PopupMenuItem(value: PriceSort.highToLow, child: Text('Prix: haut → bas')),
              ],
              icon: const Icon(Icons.sort),
            ),

            // Cart icon with badge
            Stack(
              children: [
                IconButton(
                  icon: const Icon(Icons.shopping_cart),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => CartPage(cart: _cart, onRemove: (p) => _removeFromCart(p)),
                      ),
                    );
                  },
                ),
                if (_cart.isNotEmpty)
                  Positioned(
                    right: 6,
                    top: 6,
                    child: CircleAvatar(
                      radius: 10,
                      backgroundColor: Colors.redAccent,
                      child: Text(
                        _cart.length.toString(),
                        style: const TextStyle(color: Colors.white, fontSize: 12),
                      ),
                    ),
                  ),
              ],
            ),

            IconButton(
              icon: const Icon(Icons.favorite),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => FavoritesPage(favorites: _favorites, onToggle: (p) => _toggleFavorite(p))),
                );
              },
            ),
          ],
        ),

        floatingActionButton: FloatingActionButton(
          child: const Icon(Icons.add),
          onPressed: () async {
            final newProduct = await Navigator.push<Product?>(
              context,
              MaterialPageRoute(builder: (_) => const AddProductPage()),
            );
            if (newProduct != null) {
              _addProduct(newProduct);
            }
          },
        ),

        body: ListView.builder(
          itemCount: _products.length,
          itemBuilder: (context, index) {
            final product = _products[index];
            return Card(
              margin: const EdgeInsets.all(8),
              child: ListTile(
                leading: CircleAvatar(child: Text(product.name[0])),
                title: Text(product.name),
                subtitle: Text('${product.price.toStringAsFixed(2)} MAD'),
                trailing: IconButton(
                  icon: Icon(product.isFavorite ? Icons.favorite : Icons.favorite_border, color: Colors.pink),
                  onPressed: () => _toggleFavorite(product),
                ),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => DetailsPage(product: product, onAdd: (p) => _addToCart(p), onToggleFavorite: (p) => _toggleFavorite(p)),
                    ),
                  );
                },
              ),
            );
          },
        ),
      );
    }
  }

  // ----- Details Page -----
  class DetailsPage extends StatelessWidget {
    final Product product;
    final void Function(Product) onAdd;
    final void Function(Product) onToggleFavorite;

    const DetailsPage({super.key, required this.product, required this.onAdd, required this.onToggleFavorite});

    @override
    Widget build(BuildContext context) {
      return Scaffold(
        appBar: AppBar(title: Text(product.name)),
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(product.name, style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 8),
              Text('${product.price.toStringAsFixed(2)} MAD', style: const TextStyle(fontSize: 18, color: Colors.black87)),
              const SizedBox(height: 12),
              Text(product.description),
              const Spacer(),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.add_shopping_cart),
                      label: const Text('Ajouter au panier'),
                      onPressed: () {
                        onAdd(product);
                        Navigator.pop(context);
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: Icon(product.isFavorite ? Icons.favorite : Icons.favorite_border, color: Colors.pink),
                    onPressed: () {
                      onToggleFavorite(product);
                    },
                  ),
                ],
              )
            ],
          ),
        ),
      );
    }
  }

  // ----- Cart Page -----
  class CartPage extends StatelessWidget {
    final List<Product> cart;
    final void Function(Product) onRemove;

    const CartPage({super.key, required this.cart, required this.onRemove});

    @override
    Widget build(BuildContext context) {
      return Scaffold(
        appBar: AppBar(title: const Text('Panier')),
        body: cart.isEmpty
            ? const Center(child: Text('Le panier est vide'))
            : ListView.builder(
                itemCount: cart.length,
                itemBuilder: (context, index) {
                  final p = cart[index];
                  return Dismissible(
                    key: ValueKey(p.hashCode.toString() + index.toString()),
                    background: Container(color: Colors.redAccent, alignment: Alignment.centerLeft, padding: const EdgeInsets.only(left: 16), child: const Icon(Icons.delete, color: Colors.white)),
                    direction: DismissDirection.startToEnd,
                    onDismissed: (_) => onRemove(p),
                    child: ListTile(
                      title: Text(p.name),
                      subtitle: Text('${p.price.toStringAsFixed(2)} MAD'),
                      trailing: IconButton(icon: const Icon(Icons.delete), onPressed: () => onRemove(p)),
                    ),
                  );
                },
              ),
      );
    }
  }

  // ----- Favorites Page -----
  class FavoritesPage extends StatelessWidget {
    final List<Product> favorites;
    final void Function(Product) onToggle;

    const FavoritesPage({super.key, required this.favorites, required this.onToggle});

    @override
    Widget build(BuildContext context) {
      return Scaffold(
        appBar: AppBar(title: const Text('Favoris')),
        body: favorites.isEmpty
            ? const Center(child: Text('Aucun favori'))
            : ListView.builder(
                itemCount: favorites.length,
                itemBuilder: (context, index) {
                  final p = favorites[index];
                  return Card(
                    margin: const EdgeInsets.all(8),
                    child: ListTile(
                      leading: CircleAvatar(child: Text(p.name[0])),
                      title: Text(p.name),
                      subtitle: Text('${p.price.toStringAsFixed(2)} MAD'),
                      trailing: IconButton(
                        icon: const Icon(Icons.remove_circle_outline),
                        onPressed: () => onToggle(p),
                      ),
                    ),
                  );
                },
              ),
      );
    }
  }

  // ----- Add Product Page -----
  class AddProductPage extends StatefulWidget {
    const AddProductPage({super.key});

    @override
    State<AddProductPage> createState() => _AddProductPageState();
  }

  class _AddProductPageState extends State<AddProductPage> {
    final _formKey = GlobalKey<FormState>();
    final _nameCtrl = TextEditingController();
    final _priceCtrl = TextEditingController();
    final _descCtrl = TextEditingController();

    @override
    void dispose() {
      _nameCtrl.dispose();
      _priceCtrl.dispose();
      _descCtrl.dispose();
      super.dispose();
    }

    void _submit() {
      if (_formKey.currentState?.validate() ?? false) {
        final name = _nameCtrl.text.trim();
        final price = double.tryParse(_priceCtrl.text.replaceAll(',', '.')) ?? 0.0;
        final desc = _descCtrl.text.trim();
        final product = Product(name: name, price: price, description: desc);
        Navigator.pop(context, product);
      }
    }

    @override
    Widget build(BuildContext context) {
      return Scaffold(
        appBar: AppBar(title: const Text('Ajouter un produit')),
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                TextFormField(
                  controller: _nameCtrl,
                  decoration: const InputDecoration(labelText: 'Nom'),
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Nom requis' : null,
                ),
                TextFormField(
                  controller: _priceCtrl,
                  decoration: const InputDecoration(labelText: 'Prix'),
                  keyboardType: TextInputType.numberWithOptions(decimal: true),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return 'Prix requis';
                    final val = double.tryParse(v.replaceAll(',', '.'));
                    if (val == null) return 'Prix invalide';
                    if (val < 0) return 'Prix doit être positif';
                    return null;
                  },
                ),
                TextFormField(
                  controller: _descCtrl,
                  decoration: const InputDecoration(labelText: 'Description'),
                  maxLines: 3,
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Description requise' : null,
                ),
                const SizedBox(height: 16),
                ElevatedButton(onPressed: _submit, child: const Text('Ajouter'))
              ],
            ),
          ),
        ),
      );
    }
  }
