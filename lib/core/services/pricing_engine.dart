import '../models/template_model.dart';
import '../models/quote_model.dart';

/// Pure Dart pricing engine for quote calculations
class PricingEngine {
  /// Calculate quote totals based on selected tier and overrides
  static QuoteCalculation calculateQuote({
    required List<TemplateItem> items,
    required PricingTier selectedTier,
    required List<ItemOverride> itemOverrides,
    double discountAmount = 0.0,
    double discountPercent = 0.0,
    double taxPercent = 0.0,
  }) {
    // Validate inputs
    if (discountPercent < 0 || discountPercent > 100) {
      throw ArgumentError('Discount percentage must be between 0 and 100');
    }
    if (taxPercent < 0) {
      throw ArgumentError('Tax percentage cannot be negative');
    }

    double subtotal = 0.0;
    final List<LineItem> lineItems = [];

    // Create a map of overrides for quick lookup
    final overrideMap = <String, ItemOverride>{
      for (final override in itemOverrides) override.itemId: override
    };

    for (final item in items) {
      final override = overrideMap[item.id];
      
      // Determine if item is included
      bool isIncluded;
      double price;

      if (override != null) {
        // Use override settings
        isIncluded = override.isIncluded;
        price = override.customPrice ?? item.getPriceForTier(selectedTier);
      } else {
        // Use default tier settings
        isIncluded = item.isIncludedInTier(selectedTier);
        price = item.getPriceForTier(selectedTier);
      }

      if (isIncluded && price > 0) {
        subtotal += price;
        lineItems.add(LineItem(
          itemId: item.id,
          name: item.name,
          description: item.description,
          unit: item.unit,
          price: price,
          isOverride: override != null,
        ));
      }
    }

    // Calculate discount
    final percentageDiscount = subtotal * (discountPercent / 100);
    final totalDiscount = discountAmount + percentageDiscount;
    
    // Calculate tax on subtotal minus discount
    final taxableAmount = subtotal - totalDiscount;
    final taxAmount = taxableAmount * (taxPercent / 100);
    
    // Calculate final total
    final total = taxableAmount + taxAmount;

    return QuoteCalculation(
      subtotal: subtotal,
      discountAmount: totalDiscount,
      taxAmount: taxAmount,
      total: total,
      lineItems: lineItems,
    );
  }

  /// Calculate bulk pricing for multiple tiers
  static Map<PricingTier, double> calculateTierPricing({
    required List<TemplateItem> items,
    List<ItemOverride> itemOverrides = const [],
  }) {
    final result = <PricingTier, double>{};
    
    for (final tier in PricingTier.values) {
      final calculation = calculateQuote(
        items: items,
        selectedTier: tier,
        itemOverrides: itemOverrides,
      );
      result[tier] = calculation.subtotal;
    }
    
    return result;
  }

  /// Validate pricing configuration
  static List<PricingValidationError> validatePricing({
    required List<TemplateItem> items,
  }) {
    final errors = <PricingValidationError>[];

    for (final item in items) {
      // Check for negative prices
      if (item.tier1Price < 0 || item.tier2Price < 0 || 
          item.tier3Price < 0 || item.tier4Price < 0) {
        errors.add(PricingValidationError(
          itemId: item.id,
          error: 'Item "${item.name}" has negative pricing',
        ));
      }

      // Check tier progression (higher tiers should generally cost more)
      if (item.tier1Price > item.tier2Price ||
          item.tier2Price > item.tier3Price ||
          item.tier3Price > item.tier4Price) {
        errors.add(PricingValidationError(
          itemId: item.id,
          error: 'Item "${item.name}" has decreasing tier prices',
          severity: ValidationSeverity.warning,
        ));
      }

      // Check inclusion logic
      if (item.tier1Included && !item.tier2Included) {
        errors.add(PricingValidationError(
          itemId: item.id,
          error: 'Item "${item.name}" included in tier 1 but not tier 2',
          severity: ValidationSeverity.warning,
        ));
      }
    }

    return errors;
  }
}

class QuoteCalculation {
  const QuoteCalculation({
    required this.subtotal,
    required this.discountAmount,
    required this.taxAmount,
    required this.total,
    required this.lineItems,
  });

  final double subtotal;
  final double discountAmount;
  final double taxAmount;
  final double total;
  final List<LineItem> lineItems;

  @override
  String toString() {
    return 'QuoteCalculation(subtotal: \$${subtotal.toStringAsFixed(2)}, '
           'discount: \$${discountAmount.toStringAsFixed(2)}, '
           'tax: \$${taxAmount.toStringAsFixed(2)}, '
           'total: \$${total.toStringAsFixed(2)})';
  }
}

class LineItem {
  const LineItem({
    required this.itemId,
    required this.name,
    required this.description,
    required this.price,
    this.unit,
    this.isOverride = false,
  });

  final String itemId;
  final String name;
  final String description;
  final String? unit;
  final double price;
  final bool isOverride;
}

class PricingValidationError {
  const PricingValidationError({
    required this.itemId,
    required this.error,
    this.severity = ValidationSeverity.error,
  });

  final String itemId;
  final String error;
  final ValidationSeverity severity;
}

enum ValidationSeverity { error, warning, info }
