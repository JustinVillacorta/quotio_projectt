import 'package:flutter_test/flutter_test.dart';
import 'package:quotio_projectt/core/services/pricing_engine.dart';
import 'package:quotio_projectt/core/models/template_model.dart';
import 'package:quotio_projectt/core/models/quote_model.dart';

void main() {
  group('PricingEngine', () {
    late List<TemplateItem> sampleItems;

    setUp(() {
      sampleItems = [
        TemplateItem(
          id: 'item-1',
          name: 'Basic Service',
          description: 'Basic bookkeeping service',
          tier1Price: 100.0,
          tier2Price: 150.0,
          tier3Price: 200.0,
          tier4Price: 250.0,
          tier1Included: true,
          tier2Included: true,
          tier3Included: true,
          tier4Included: true,
          sortOrder: 1,
        ),
        TemplateItem(
          id: 'item-2',
          name: 'Premium Service',
          description: 'Premium bookkeeping service',
          tier1Price: 0.0,
          tier2Price: 100.0,
          tier3Price: 150.0,
          tier4Price: 200.0,
          tier1Included: false,
          tier2Included: true,
          tier3Included: true,
          tier4Included: true,
          sortOrder: 2,
        ),
        TemplateItem(
          id: 'item-3',
          name: 'Enterprise Service',
          description: 'Enterprise-level service',
          tier1Price: 0.0,
          tier2Price: 0.0,
          tier3Price: 0.0,
          tier4Price: 500.0,
          tier1Included: false,
          tier2Included: false,
          tier3Included: false,
          tier4Included: true,
          sortOrder: 3,
        ),
      ];
    });

    test('calculates correct subtotal for tier 1', () {
      final calculation = PricingEngine.calculateQuote(
        items: sampleItems,
        selectedTier: PricingTier.tier1,
        itemOverrides: [],
      );

      expect(calculation.subtotal, equals(100.0));
      expect(calculation.lineItems.length, equals(1));
      expect(calculation.lineItems.first.name, equals('Basic Service'));
    });

    test('calculates correct subtotal for tier 2', () {
      final calculation = PricingEngine.calculateQuote(
        items: sampleItems,
        selectedTier: PricingTier.tier2,
        itemOverrides: [],
      );

      expect(calculation.subtotal, equals(250.0)); // 150 + 100
      expect(calculation.lineItems.length, equals(2));
    });

    test('calculates correct subtotal for tier 4', () {
      final calculation = PricingEngine.calculateQuote(
        items: sampleItems,
        selectedTier: PricingTier.tier4,
        itemOverrides: [],
      );

      expect(calculation.subtotal, equals(950.0)); // 250 + 200 + 500
      expect(calculation.lineItems.length, equals(3));
    });

    test('applies discount correctly', () {
      final calculation = PricingEngine.calculateQuote(
        items: sampleItems,
        selectedTier: PricingTier.tier2,
        itemOverrides: [],
        discountPercent: 10.0,
      );

      expect(calculation.subtotal, equals(250.0));
      expect(calculation.discountAmount, equals(25.0));
      expect(calculation.total, equals(225.0));
    });

    test('applies tax correctly', () {
      final calculation = PricingEngine.calculateQuote(
        items: sampleItems,
        selectedTier: PricingTier.tier2,
        itemOverrides: [],
        taxPercent: 8.5,
      );

      expect(calculation.subtotal, equals(250.0));
      expect(calculation.taxAmount, equals(21.25)); // 250 * 0.085
      expect(calculation.total, equals(271.25));
    });

    test('applies discount and tax correctly', () {
      final calculation = PricingEngine.calculateQuote(
        items: sampleItems,
        selectedTier: PricingTier.tier2,
        itemOverrides: [],
        discountPercent: 10.0,
        taxPercent: 8.5,
      );

      expect(calculation.subtotal, equals(250.0));
      expect(calculation.discountAmount, equals(25.0));
      expect(calculation.taxAmount, equals(19.125)); // (250 - 25) * 0.085
      expect(calculation.total, equals(244.125));
    });

    test('handles item overrides correctly', () {
      final overrides = [
        ItemOverride(
          itemId: 'item-1',
          isIncluded: false, // Exclude basic service
        ),
        ItemOverride(
          itemId: 'item-3',
          isIncluded: true, // Include enterprise service in tier 2
          customPrice: 300.0, // Custom price
        ),
      ];

      final calculation = PricingEngine.calculateQuote(
        items: sampleItems,
        selectedTier: PricingTier.tier2,
        itemOverrides: overrides,
      );

      expect(calculation.subtotal, equals(400.0)); // 100 (premium) + 300 (custom enterprise)
      expect(calculation.lineItems.length, equals(2));
      
      final enterpriseLineItem = calculation.lineItems
          .firstWhere((item) => item.itemId == 'item-3');
      expect(enterpriseLineItem.price, equals(300.0));
      expect(enterpriseLineItem.isOverride, isTrue);
    });

    test('validates pricing correctly', () {
      final invalidItems = [
        TemplateItem(
          id: 'invalid-1',
          name: 'Invalid Item',
          description: 'Item with negative price',
          tier1Price: -50.0, // Invalid negative price
          tier2Price: 100.0,
          tier3Price: 150.0,
          tier4Price: 200.0,
          tier1Included: true,
          tier2Included: true,
          tier3Included: true,
          tier4Included: true,
          sortOrder: 1,
        ),
        TemplateItem(
          id: 'invalid-2',
          name: 'Decreasing Tiers',
          description: 'Item with decreasing tier prices',
          tier1Price: 200.0,
          tier2Price: 150.0, // Should be higher than tier1
          tier3Price: 100.0,
          tier4Price: 50.0,
          tier1Included: true,
          tier2Included: true,
          tier3Included: true,
          tier4Included: true,
          sortOrder: 2,
        ),
      ];

      final errors = PricingEngine.validatePricing(items: invalidItems);
      
      expect(errors.length, equals(2));
      expect(errors[0].error, contains('negative pricing'));
      expect(errors[1].error, contains('decreasing tier prices'));
    });

    test('calculates tier pricing correctly', () {
      final tierPricing = PricingEngine.calculateTierPricing(items: sampleItems);
      
      expect(tierPricing[PricingTier.tier1], equals(100.0));
      expect(tierPricing[PricingTier.tier2], equals(250.0));
      expect(tierPricing[PricingTier.tier3], equals(350.0));
      expect(tierPricing[PricingTier.tier4], equals(950.0));
    });

    test('throws error for invalid discount percentage', () {
      expect(
        () => PricingEngine.calculateQuote(
          items: sampleItems,
          selectedTier: PricingTier.tier1,
          itemOverrides: [],
          discountPercent: 150.0, // Invalid percentage > 100
        ),
        throwsArgumentError,
      );
    });

    test('throws error for negative tax percentage', () {
      expect(
        () => PricingEngine.calculateQuote(
          items: sampleItems,
          selectedTier: PricingTier.tier1,
          itemOverrides: [],
          taxPercent: -5.0, // Invalid negative tax
        ),
        throwsArgumentError,
      );
    });

    test('handles zero prices correctly', () {
      final zeroItems = [
        TemplateItem(
          id: 'zero-1',
          name: 'Free Service',
          description: 'Service with zero price',
          tier1Price: 0.0,
          tier2Price: 0.0,
          tier3Price: 0.0,
          tier4Price: 0.0,
          tier1Included: true,
          tier2Included: true,
          tier3Included: true,
          tier4Included: true,
          sortOrder: 1,
        ),
      ];

      final calculation = PricingEngine.calculateQuote(
        items: zeroItems,
        selectedTier: PricingTier.tier1,
        itemOverrides: [],
      );

      expect(calculation.subtotal, equals(0.0));
      expect(calculation.lineItems.length, equals(0)); // Zero-price items are not included in line items
    });
  });
}
