import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/core.dart';
import '../widgets/template_item_tier_table.dart';

class TemplatesPage extends ConsumerWidget {
  const TemplatesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Templates'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showCreateTemplateDialog(context),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSampleTemplate(context),
          ],
        ),
      ),
    );
  }

  Widget _buildSampleTemplate(BuildContext context) {
    // Sample template data for demonstration
    final sampleTemplate = TemplateModel(
      id: 'sample-1',
      name: 'Basic Bookkeeping Services',
      description: 'Standard bookkeeping services for small businesses',
      categoryGroupId: 'bookkeeping',
      version: 1,
      isActive: true,
      createdBy: 'user-1',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      items: [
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
        ),
        TemplateItem(
          id: 'item-5',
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
          sortOrder: 5,
        ),
      ],
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        sampleTemplate.name,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        sampleTemplate.description,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: 'edit',
                      child: Text('Edit Template'),
                    ),
                    const PopupMenuItem(
                      value: 'duplicate',
                      child: Text('Duplicate'),
                    ),
                    const PopupMenuItem(
                      value: 'delete',
                      child: Text('Delete'),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            TemplateItemTierTable(
              items: sampleTemplate.items,
              onItemChanged: (item) {
                // Handle item changes
                print('Item changed: ${item.name}');
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showCreateTemplateDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Create New Template'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              decoration: InputDecoration(
                labelText: 'Template Name',
                hintText: 'Enter template name',
              ),
            ),
            SizedBox(height: 16),
            TextField(
              decoration: InputDecoration(
                labelText: 'Description',
                hintText: 'Enter template description',
              ),
              maxLines: 3,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              // TODO: Implement template creation
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
  }
}
