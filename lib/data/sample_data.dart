import '../core/core.dart';

/// Sample data for testing and development
class SampleData {
  static DateTime get now => DateTime.now();

  static List<CategoryGroup> get categoryGroups => [
    CategoryGroup(
      id: 'bookkeeping',
      name: 'Bookkeeping Services',
      description: 'Core bookkeeping and accounting services',
      sortOrder: 1,
      createdAt: now,
      updatedAt: now,
    ),
    CategoryGroup(
      id: 'tax',
      name: 'Tax Services',
      description: 'Tax preparation and planning services',
      sortOrder: 2,
      createdAt: now,
      updatedAt: now,
    ),
    CategoryGroup(
      id: 'advisory',
      name: 'Advisory Services',
      description: 'Business advisory and consulting services',
      sortOrder: 3,
      createdAt: now,
      updatedAt: now,
    ),
  ];

  static List<TemplateItem> get sampleBookkeepingItems => [
    TemplateItem(
      id: 'item-1',
      name: 'Monthly Financial Statements',
      description: 'Preparation of monthly P&L and Balance Sheet',
      tier1Price: 150.0,
      tier2Price: 200.0,
      tier3Price: 300.0,
      tier4Price: 400.0,
      tier1Included: true,
      tier2Included: true,
      tier3Included: true,
      tier4Included: true,
      sortOrder: 1,
      unit: 'monthly',
    ),
    TemplateItem(
      id: 'item-2',
      name: 'Accounts Payable Management',
      description: 'Processing vendor invoices and payments',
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
      name: 'Accounts Receivable Management',
      description: 'Managing customer invoices and collections',
      tier1Price: 0.0,
      tier2Price: 75.0,
      tier3Price: 125.0,
      tier4Price: 175.0,
      tier1Included: false,
      tier2Included: true,
      tier3Included: true,
      tier4Included: true,
      sortOrder: 3,
    ),
    TemplateItem(
      id: 'item-4',
      name: 'Payroll Processing',
      description: 'Complete payroll processing and tax filings',
      tier1Price: 0.0,
      tier2Price: 0.0,
      tier3Price: 200.0,
      tier4Price: 300.0,
      tier1Included: false,
      tier2Included: false,
      tier3Included: true,
      tier4Included: true,
      sortOrder: 4,
      unit: 'per employee',
    ),
    TemplateItem(
      id: 'item-5',
      name: 'Bank Reconciliation',
      description: 'Monthly bank account reconciliation',
      tier1Price: 50.0,
      tier2Price: 75.0,
      tier3Price: 100.0,
      tier4Price: 125.0,
      tier1Included: true,
      tier2Included: true,
      tier3Included: true,
      tier4Included: true,
      sortOrder: 5,
      unit: 'per account',
    ),
    TemplateItem(
      id: 'item-6',
      name: 'Tax Preparation & Planning',
      description: 'Annual tax return preparation and quarterly planning',
      tier1Price: 0.0,
      tier2Price: 0.0,
      tier3Price: 0.0,
      tier4Price: 500.0,
      tier1Included: false,
      tier2Included: false,
      tier3Included: false,
      tier4Included: true,
      sortOrder: 6,
      unit: 'annual',
    ),
  ];

  static TemplateModel get sampleTemplate => TemplateModel(
    id: 'template-1',
    name: 'Basic Bookkeeping Package',
    description: 'Complete bookkeeping solution for small to medium businesses',
    categoryGroupId: 'bookkeeping',
    version: 1,
    isActive: true,
    createdBy: 'user-1',
    createdAt: now,
    updatedAt: now,
    items: sampleBookkeepingItems,
  );

  static List<ClientModel> get sampleClients => [
    ClientModel(
      id: 'client-1',
      companyName: 'Acme Consulting LLC',
      contactName: 'John Smith',
      email: 'john@acmeconsulting.com',
      phone: '+1 (555) 123-4567',
      address: Address(
        street: '123 Main Street',
        city: 'Anytown',
        state: 'CA',
        zipCode: '90210',
        country: 'USA',
      ),
      createdBy: 'user-1',
      createdAt: now,
      updatedAt: now,
    ),
    ClientModel(
      id: 'client-2',
      companyName: 'Tech Startup Inc',
      contactName: 'Sarah Johnson',
      email: 'sarah@techstartup.com',
      phone: '+1 (555) 987-6543',
      address: Address(
        street: '456 Innovation Blvd',
        city: 'Silicon Valley',
        state: 'CA',
        zipCode: '94301',
        country: 'USA',
      ),
      createdBy: 'user-1',
      createdAt: now,
      updatedAt: now,
      additionalEmails: ['finance@techstartup.com'],
    ),
  ];

  static ThemeModel get defaultTheme => ThemeModel(
    id: 'theme-default',
    name: 'Professional Blue',
    fontFamily: 'Roboto',
    fontScale: 1.0,
    primaryColor: '#2563EB',
    secondaryColor: '#64748B',
    neutralColor: '#F8FAFC',
    logoPlacement: LogoPlacement.topLeft,
    headerStyle: HeaderStyle(
      height: 80.0,
      backgroundColor: '#FFFFFF',
      textColor: '#1F2937',
      borderWidth: 1.0,
      borderColor: '#E5E7EB',
    ),
    footerStyle: FooterStyle(
      height: 60.0,
      backgroundColor: '#F9FAFB',
      textColor: '#6B7280',
      borderWidth: 1.0,
      borderColor: '#E5E7EB',
    ),
    isDefault: true,
    createdBy: 'system',
    createdAt: now,
    updatedAt: now,
  );

  /// Example pricing calculations for demonstration
  static void demonstratePricingEngine() {
    print('=== Quotio Pricing Engine Demo ===\n');

    final items = sampleBookkeepingItems;

    // Calculate pricing for different tiers
    for (final tier in PricingTier.values) {
      final calculation = PricingEngine.calculateQuote(
        items: items,
        selectedTier: tier,
        itemOverrides: [],
      );

      print('${tier.name.toUpperCase()}: \$${calculation.subtotal.toStringAsFixed(2)}');
      print('  Included items: ${calculation.lineItems.length}');
      
      for (final lineItem in calculation.lineItems) {
        print('  - ${lineItem.name}: \$${lineItem.price.toStringAsFixed(2)}');
      }
      print('');
    }

    // Demonstrate overrides
    print('=== With Overrides ===');
    final overrides = [
      ItemOverride(itemId: 'item-1', isIncluded: false), // Remove basic service
      ItemOverride(itemId: 'item-6', isIncluded: true, customPrice: 750.0), // Add tax prep with custom price
    ];

    final calculation = PricingEngine.calculateQuote(
      items: items,
      selectedTier: PricingTier.tier2,
      itemOverrides: overrides,
      discountPercent: 10.0,
      taxPercent: 8.5,
    );

    print('Tier 2 with overrides:');
    print('Subtotal: \$${calculation.subtotal.toStringAsFixed(2)}');
    print('Discount: \$${calculation.discountAmount.toStringAsFixed(2)}');
    print('Tax: \$${calculation.taxAmount.toStringAsFixed(2)}');
    print('Total: \$${calculation.total.toStringAsFixed(2)}');
    
    print('\nLine items:');
    for (final lineItem in calculation.lineItems) {
      final override = lineItem.isOverride ? ' (override)' : '';
      print('  - ${lineItem.name}: \$${lineItem.price.toStringAsFixed(2)}$override');
    }
  }
}
