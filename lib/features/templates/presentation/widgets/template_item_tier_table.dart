import 'package:flutter/material.dart';

import '../../../../core/core.dart';

class TemplateItemTierTable extends StatelessWidget {
  const TemplateItemTierTable({
    super.key,
    required this.items,
    required this.onItemChanged,
  });

  final List<TemplateItem> items;
  final Function(TemplateItem) onItemChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: colorScheme.surface,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(12),
              ),
            ),
            child: Row(
              children: [
                const Expanded(
                  flex: 3,
                  child: Text(
                    'Service Item',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: _buildTierHeader('Tier 1\nBasic', colorScheme.tier1Color),
                ),
                Expanded(
                  flex: 2,
                  child: _buildTierHeader('Tier 2\nStandard', colorScheme.tier2Color),
                ),
                Expanded(
                  flex: 2,
                  child: _buildTierHeader('Tier 3\nPremium', colorScheme.tier3Color),
                ),
                Expanded(
                  flex: 2,
                  child: _buildTierHeader('Tier 4\nEnterprise', colorScheme.tier4Color),
                ),
              ],
            ),
          ),
          
          // Items
          ...items.map((item) => _buildItemRow(context, item)),
          
          // Bulk Actions
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: colorScheme.surface.withOpacity(0.5),
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(12),
              ),
            ),
            child: Row(
              children: [
                const Text('Bulk Actions: '),
                TextButton.icon(
                  onPressed: () => _setBulkTier(PricingTier.tier1),
                  icon: const Icon(Icons.check_box, size: 16),
                  label: const Text('Set Tier 1 Default'),
                ),
                TextButton.icon(
                  onPressed: () => _setBulkTier(PricingTier.tier2),
                  icon: const Icon(Icons.check_box, size: 16),
                  label: const Text('Set Tier 2 Default'),
                ),
                TextButton.icon(
                  onPressed: () => _setBulkTier(PricingTier.tier3),
                  icon: const Icon(Icons.check_box, size: 16),
                  label: const Text('Set Tier 3 Default'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTierHeader(String title, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        title,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontWeight: FontWeight.bold,
          color: color,
          fontSize: 12,
        ),
      ),
    );
  }

  Widget _buildItemRow(BuildContext context, TemplateItem item) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: colorScheme.outline.withOpacity(0.2)),
        ),
      ),
      child: Row(
        children: [
          // Item Details
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (item.description.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    item.description,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurface.withOpacity(0.7),
                    ),
                  ),
                ],
                if (item.unit != null) ...[
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: colorScheme.secondary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      item.unit!,
                      style: theme.textTheme.labelSmall,
                    ),
                  ),
                ],
              ],
            ),
          ),
          
          // Tier Columns
          Expanded(
            flex: 2,
            child: _buildTierColumn(context, item, PricingTier.tier1),
          ),
          Expanded(
            flex: 2,
            child: _buildTierColumn(context, item, PricingTier.tier2),
          ),
          Expanded(
            flex: 2,
            child: _buildTierColumn(context, item, PricingTier.tier3),
          ),
          Expanded(
            flex: 2,
            child: _buildTierColumn(context, item, PricingTier.tier4),
          ),
        ],
      ),
    );
  }

  Widget _buildTierColumn(BuildContext context, TemplateItem item, PricingTier tier) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    
    final isIncluded = item.isIncludedInTier(tier);
    final price = item.getPriceForTier(tier);
    
    Color tierColor;
    switch (tier) {
      case PricingTier.tier1:
        tierColor = colorScheme.tier1Color;
        break;
      case PricingTier.tier2:
        tierColor = colorScheme.tier2Color;
        break;
      case PricingTier.tier3:
        tierColor = colorScheme.tier3Color;
        break;
      case PricingTier.tier4:
        tierColor = colorScheme.tier4Color;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Column(
        children: [
          // Checkbox
          Checkbox(
            value: isIncluded,
            onChanged: (bool? value) {
              // TODO: Implement tier inclusion toggle
              print('Toggled ${item.name} ${tier.name}: $value');
            },
            activeColor: tierColor,
          ),
          
          // Price
          if (price > 0) ...[
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: isIncluded ? tierColor.withOpacity(0.1) : Colors.grey.withOpacity(0.1),
                borderRadius: BorderRadius.circular(4),
                border: Border.all(
                  color: isIncluded ? tierColor.withOpacity(0.3) : Colors.grey.withOpacity(0.3),
                ),
              ),
              child: Text(
                '\$${price.toStringAsFixed(0)}',
                style: theme.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w500,
                  color: isIncluded ? tierColor : Colors.grey,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ] else if (isIncluded) ...[
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: tierColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: tierColor.withOpacity(0.3)),
              ),
              child: Text(
                'Included',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: tierColor,
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _setBulkTier(PricingTier tier) {
    // TODO: Implement bulk tier setting
    print('Setting bulk default to ${tier.name}');
  }
}
