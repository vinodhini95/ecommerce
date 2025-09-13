import 'package:ecommerce/models/user.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/product_provider.dart';
import '../providers/favourite_provider.dart';
import '../widgets/product_card.dart';
import '../screens/favourites_screen.dart';

class ProductListScreen extends StatefulWidget {
  const ProductListScreen({Key? key}) : super(key: key);

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProductProvider>().initializeData();
      context.read<FavouriteProvider>().loadFavourites();
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      context.read<ProductProvider>().loadMoreProducts();
    }
  }

  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Consumer<ProductProvider>(
          builder: (context, provider, child) {
            return AlertDialog(
              title: const Text('Filter & Sort'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Sort Options
                    const Text(
                      'Sort By:',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    ...SortOption.values.map((option) {
                      return RadioListTile<SortOption>(
                        title: Text(_getSortOptionName(option)),
                        value: option,
                        groupValue: provider.sortOption,
                        onChanged: (value) {
                          if (value != null) {
                            provider.sortProducts(value, provider.sortAscending);
                          }
                        },
                      );
                    }).toList(),
                    
                    const SizedBox(height: 16),
                    
                    // Sort Direction
                    const Text(
                      'Sort Direction:',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    RadioListTile<bool>(
                      title: const Text('Ascending'),
                      value: true,
                      groupValue: provider.sortAscending,
                      onChanged: (value) {
                        if (value != null) {
                          provider.sortProducts(provider.sortOption, value);
                        }
                      },
                    ),
                    RadioListTile<bool>(
                      title: const Text('Descending'),
                      value: false,
                      groupValue: provider.sortAscending,
                      onChanged: (value) {
                        if (value != null) {
                          provider.sortProducts(provider.sortOption, value);
                        }
                      },
                    ),
                    
                    const SizedBox(height: 16),
                    
                    // Filter by Seller
                    const Text(
                      'Filter by Seller:',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<int?>(
                      value: provider.selectedSellerId,
                      decoration: const InputDecoration(
                        hintText: 'Select a seller',
                        border: OutlineInputBorder(),
                      ),
                      items: [
                        const DropdownMenuItem<int?>(
                          value: null,
                          child: Text('All Sellers'),
                        ),
                        ...provider.users.map((User user) {
                          return DropdownMenuItem<int?>(
                            value: user.id,
                            child: Text(user.name),
                          );
                        }).toList(),
                      ],
                      onChanged: (value) {
                        provider.filterBySeller(value);
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    provider.clearFilters();
                    Navigator.of(context).pop();
                  },
                  child: const Text('Clear All'),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  child: const Text('Close'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  String _getSortOptionName(SortOption option) {
    switch (option) {
      case SortOption.title:
        return 'Product Name';
      case SortOption.seller:
        return 'Seller Name';
      case SortOption.date:
        return 'Date Added';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Products'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          Consumer<FavouriteProvider>(
            builder: (context, favouriteProvider, child) {
              return Stack(
                children: [
                  IconButton(
                    icon: const Icon(Icons.favorite),
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => const FavouritesScreen(),
                        ),
                      );
                    },
                    tooltip: 'Favourites',
                  ),
                  if (favouriteProvider.favouriteCount > 0)
                    Positioned(
                      right: 8,
                      top: 8,
                      child: Container(
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        constraints: const BoxConstraints(
                          minWidth: 16,
                          minHeight: 16,
                        ),
                        child: Text(
                          '${favouriteProvider.favouriteCount}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: _showFilterDialog,
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              context.read<ProductProvider>().refreshFromAPI();
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search products...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          context.read<ProductProvider>().searchProducts('');
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onChanged: (value) {
                // Debounce search to avoid too many API calls
                Future.delayed(const Duration(milliseconds: 500), () {
                  if (_searchController.text == value) {
                    context.read<ProductProvider>().searchProducts(value);
                  }
                });
              },
            ),
          ),
          
          // Active Filters Display
          Consumer<ProductProvider>(
            builder: (context, provider, child) {
              final hasFilters = provider.searchQuery.isNotEmpty ||
                  provider.selectedSellerId != null ||
                  provider.sortOption != SortOption.title ||
                  !provider.sortAscending;
              
              if (!hasFilters) return const SizedBox.shrink();
              
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Wrap(
                  spacing: 8,
                  children: [
                    if (provider.searchQuery.isNotEmpty)
                      Chip(
                        label: Text('Search: ${provider.searchQuery}'),
                        onDeleted: () {
                          _searchController.clear();
                          provider.searchProducts('');
                        },
                      ),
                    if (provider.selectedSellerId != null)
                      Chip(
                        label: Text('Seller: ${provider.getSellerName(provider.selectedSellerId!)}'),
                        onDeleted: () => provider.filterBySeller(null),
                      ),
                    if (provider.sortOption != SortOption.title || !provider.sortAscending)
                      Chip(
                        label: Text(
                          'Sort: ${_getSortOptionName(provider.sortOption)} ${provider.sortAscending ? '↑' : '↓'}',
                        ),
                        onDeleted: () => provider.sortProducts(SortOption.title, true),
                      ),
                  ],
                ),
              );
            },
          ),
          
          // Product List
          Expanded(
            child: Consumer<ProductProvider>(
              builder: (context, provider, child) {
                if (provider.loadingState == LoadingState.loading) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }
                
                if (provider.loadingState == LoadingState.error) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.error_outline,
                          size: 64,
                          color: Colors.red[300],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Error: ${provider.errorMessage}',
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 16),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () {
                            provider.refreshFromAPI();
                          },
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  );
                }
                
                if (provider.products.isEmpty) {
                  return const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.shopping_bag_outlined,
                          size: 64,
                          color: Colors.grey,
                        ),
                        SizedBox(height: 16),
                        Text(
                          'No products found',
                          style: TextStyle(fontSize: 18, color: Colors.grey),
                        ),
                      ],
                    ),
                  );
                }
                
                return ListView.builder(
                  controller: _scrollController,
                  itemCount: provider.products.length + 
                      (provider.hasMoreData ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (index == provider.products.length) {
                      // Loading indicator for pagination
                      return Container(
                        padding: const EdgeInsets.all(16),
                        alignment: Alignment.center,
                        child: provider.loadingState == LoadingState.loadingMore
                            ? const CircularProgressIndicator()
                            : const SizedBox.shrink(),
                      );
                    }
                    
                    final product = provider.products[index];
                    return ProductCard(
                      product: product,
                      onTap: () {
                        // TODO: Navigate to product detail screen
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Tapped on: ${product.title}'),
                          ),
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
