import 'package:flutter/material.dart';

import '../../../../../common/Color.dart';
import '../../model/product.dart';
import 'product_parts.dart';

/// Product cards, two or more in a row.
class ProductGrid extends StatelessWidget {
  const ProductGrid(this.products, {super.key, required this.onOpen});

  final List<Product> products;
  final void Function(Product) onOpen;

  @override
  Widget build(BuildContext context) {
    final text = MediaQuery.textScalerOf(context);
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      sliver: SliverLayoutBuilder(
        builder: (context, constraints) {
          final columns = (constraints.crossAxisExtent / 210).ceil().clamp(
            2,
            6,
          );
          final width =
              (constraints.crossAxisExtent - 10 * (columns - 1)) / columns;
          return SliverGrid.builder(
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: columns,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              // A square photo and the text below it.
              mainAxisExtent: width + 24 + text.scale(88),
            ),
            itemCount: products.length,
            itemBuilder: (_, index) => _ProductCard(
              products[index],
              photoWidth: width,
              onTap: () => onOpen(products[index]),
            ),
          );
        },
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  const _ProductCard(
    this.product, {
    required this.photoWidth,
    required this.onTap,
  });

  final Product product;
  final double photoWidth;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final sale = product.salePrice;
    final off = product.discountLabel;
    final (stock, stockColor) = !product.orderable
        ? ('Not available', const Color(0xFF475569))
        : product.outOfStock
        ? ('Out of stock', const Color(0xFF475569))
        : ('In stock', const Color(0xFF15803D));
    return Material(
      color: const Color(0xFF101725),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFF1E293B)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 1,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ProductPhoto(product.image, width: photoWidth),
                  Positioned(
                    left: 8,
                    top: 8,
                    child: ProductBadge(stock, background: stockColor),
                  ),
                  Positioned(
                    right: 8,
                    top: 8,
                    child: ProductStarBadge(product.star),
                  ),
                  if (off != null)
                    Positioned(
                      left: 8,
                      bottom: 8,
                      child: ProductBadge(
                        off,
                        background: const Color(0xFFBE123C),
                      ),
                    ),
                  Positioned(
                    right: 2,
                    bottom: 2,
                    child: FavouriteButton(product),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      [
                        if (product.category.isNotEmpty) product.category,
                        if (product.district.isNotEmpty) product.district,
                      ].join(' · '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppColors.homeTextColor3,
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      product.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppColors.homeTextColor1,
                        fontSize: 13,
                        height: 1.3,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Spacer(),
                    Row(
                      children: [
                        Text(
                          taka(sale ?? product.price),
                          style: TextStyle(
                            color: AppColors.primaryColor,
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        if (sale != null) ...[
                          const SizedBox(width: 5),
                          Text(
                            taka(product.price),
                            style: TextStyle(
                              color: AppColors.homeTextColor3,
                              fontSize: 11,
                              decoration: TextDecoration.lineThrough,
                            ),
                          ),
                        ],
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            product.sku,
                            maxLines: 1,
                            textAlign: TextAlign.end,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: AppColors.homeTextColor3,
                              fontSize: 10.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
