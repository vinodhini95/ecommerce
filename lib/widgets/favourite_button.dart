import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/product.dart';
import '../providers/favourite_provider.dart';

class FavouriteButton extends StatelessWidget {
  final Product product;
  final double size;
  final Color? activeColor;
  final Color? inactiveColor;

  const FavouriteButton({
    super.key,
    required this.product,
    this.size = 24.0,
    this.activeColor,
    this.inactiveColor,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<FavouriteProvider>(
      builder: (context, favouriteProvider, child) {
        final isFavourite = favouriteProvider.isFavourite(product.apiId);
        
        return IconButton(
          onPressed: () async {
            await favouriteProvider.toggleFavourite(product);
            
            // Show feedback
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    isFavourite 
                      ? 'Removed from favourites' 
                      : 'Added to favourites',
                  ),
                  duration: const Duration(seconds: 1),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            }
          },
          icon: AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: Icon(
              isFavourite ? Icons.favorite : Icons.favorite_border,
              key: ValueKey(isFavourite),
              size: size,
              color: isFavourite 
                ? (activeColor ?? Colors.red)
                : (inactiveColor ?? Colors.grey[600]),
            ),
          ),
          tooltip: isFavourite ? 'Remove from favourites' : 'Add to favourites',
        );
      },
    );
  }
}

class FavouriteIconButton extends StatelessWidget {
  final Product product;
  final double size;
  final Color? activeColor;
  final Color? inactiveColor;

  const FavouriteIconButton({
    super.key,
    required this.product,
    this.size = 20.0,
    this.activeColor,
    this.inactiveColor,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<FavouriteProvider>(
      builder: (context, favouriteProvider, child) {
        final isFavourite = favouriteProvider.isFavourite(product.apiId);
        
        return GestureDetector(
          onTap: () async {
            await favouriteProvider.toggleFavourite(product);
            
            // Show feedback
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    isFavourite 
                      ? 'Removed from favourites' 
                      : 'Added to favourites',
                  ),
                  duration: const Duration(seconds: 1),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            }
          },
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.9),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: Icon(
                isFavourite ? Icons.favorite : Icons.favorite_border,
                key: ValueKey(isFavourite),
                size: size,
                color: isFavourite 
                  ? (activeColor ?? Colors.red)
                  : (inactiveColor ?? Colors.grey[600]),
              ),
            ),
          ),
        );
      },
    );
  }
}
