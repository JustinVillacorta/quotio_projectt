# Quotio - Quote Generator for Bookkeeping Firms

A responsive Flutter app for bookkeeping firms to generate and manage client quotes with tiered pricing, PDF generation, and email delivery.

## Features

### Core Features
- **Template Management**: Create templates with 4-tier pricing structure
- **Client Management**: CRUD operations for client information
- **Quote Generation**: Generate quotes from templates with tier selection
- **PDF Export**: Generate branded PDFs with custom themes
- **Email Delivery**: Send quotes via email with secure client access
- **E-signature Integration**: Digital signature workflow (extensible)
- **Dashboard Analytics**: Quote metrics, approval rates, and trends
- **Theme Management**: Custom branding with fonts, colors, and layouts

### Technical Features
- **Responsive Design**: Optimized for phones and tablets
- **Offline Support**: Local caching for offline access
- **Real-time Updates**: Firebase Firestore integration
- **Security**: Role-based access control and data encryption
- **Testing**: Comprehensive unit and widget tests

## Architecture

### Tech Stack
- **Frontend**: Flutter (Dart) with Riverpod state management
- **Backend**: Firebase (Auth, Firestore, Storage, Cloud Functions)
- **PDF Generation**: pdf package with custom themes
- **Routing**: go_router for navigation
- **State Management**: Riverpod (chosen for dependency injection and testability)

### Project Structure
```
lib/
├── core/
│   ├── models/           # Data models with JSON serialization
│   ├── services/         # Business logic (pricing engine, etc.)
│   └── theme/           # App theming system
├── features/
│   ├── auth/            # Authentication
│   ├── templates/       # Template management
│   ├── clients/         # Client management
│   ├── quotes/          # Quote generation
│   ├── themes/          # Theme management
│   └── home/           # Dashboard and navigation
└── main.dart            # App entry point
```

## Setup Instructions

### Prerequisites
- Flutter SDK 3.8.1 or higher
- Firebase CLI
- Node.js 20+ (for Cloud Functions)

### 1. Clone and Setup Flutter Project
```bash
# Clone the repository
git clone <repository-url>
cd quotio_projectt

# Install dependencies
flutter pub get

# Generate code (models, etc.)
dart run build_runner build
```

### 2. Firebase Setup (Spark Plan Ready! 🔥)

Quotio is optimized for Firebase's **free Spark plan** while providing full functionality:

#### ✅ **What's Already Deployed:**
- **Firestore Database** - Quote, client, and template storage
- **Authentication** - User management and organization access  
- **Security Rules** - Organization-based access control
- **Indexes** - Optimized query performance

#### 📊 **Spark Plan Limits:**
- **Firestore:** 50K reads/day, 20K writes/day, 1GB storage
- **Storage:** 5GB storage, 1GB/day downloads  
- **Hosting:** 10GB storage, 10GB/month transfer
- **Authentication:** Unlimited users

#### 🚀 **Quick Deploy:**
```bash
# Firebase CLI is already configured for project 'quotio-66bcd'
firebase deploy --only firestore

# Test the deployment
flutter test
```

#### 💡 **Architecture Highlights:**
- **Client-side PDF generation** - No server processing needed
- **EmailJS integration** - 200 free emails/month
- **Offline-first design** - Works without internet
- **Zero infrastructure costs** - Perfect for small businesses

> **📖 See [Spark Plan Architecture Guide](docs/spark_plan_architecture.md) for detailed technical documentation.**
- `generatePDF` - Server-side PDF generation
- `updateAnalytics` - Real-time analytics updates
- `expireQuotes` - Scheduled quote expiration

### 5. Platform Configuration

#### Android Configuration
```bash
# Add google-services.json to android/app/
# Update android/app/build.gradle with:
# - minSdkVersion 21
# - Firebase dependencies
```

#### iOS Configuration
```bash
# Add GoogleService-Info.plist to ios/Runner/
# Update ios/Runner/Info.plist with required permissions
# Run: cd ios && pod install
```

### 6. Environment Variables

Create `.env` file in project root:
```env
FIREBASE_PROJECT_ID=your-project-id
FIREBASE_API_KEY=your-api-key
EMAIL_SENDER_ADDRESS=noreply@yourcompany.com
ESIGNATURE_WEBHOOK_URL=https://your-domain.com/webhook/esign
```

### 7. Run the Application

#### Development
```bash
# Run on emulator/device
flutter run

# Run tests
flutter test

# Run with hot reload
flutter run --hot
```

#### Production Build
```bash
# Android
flutter build apk --release
flutter build appbundle --release

# iOS  
flutter build ios --release

# Web
flutter build web --release
```

## Pricing Engine

### Core Pricing Logic
```dart
// Calculate quote with tier selection and overrides
final calculation = PricingEngine.calculateQuote(
  items: templateItems,
  selectedTier: PricingTier.tier2,
  itemOverrides: [
    ItemOverride(itemId: 'item-1', isIncluded: false),
    ItemOverride(itemId: 'item-3', customPrice: 500.0),
  ],
  discountPercent: 10.0,
  taxPercent: 8.5,
);

print('Total: \$${calculation.total}');
```

### Tier Business Rules
- **Tier 1 (Basic)**: Essential services only
- **Tier 2 (Standard)**: Includes Tier 1 + additional services  
- **Tier 3 (Premium)**: Includes Tier 2 + premium features
- **Tier 4 (Enterprise)**: All services included

### Edge Cases Handled
- Zero-price items with inclusion flags
- Custom pricing overrides per item
- Bulk tier defaults with item-level exceptions
- Discount and tax calculations with proper order
- Validation for negative prices and invalid configurations

## Testing

### Run Tests
```bash
# Unit tests
flutter test test/core/services/pricing_engine_test.dart

# Widget tests
flutter test test/features/templates/

# Integration tests
flutter test integration_test/
```

### Test Coverage
- ✅ Pricing engine calculations
- ✅ Tier logic validation  
- ✅ Discount and tax handling
- ✅ Item override scenarios
- ⏳ Widget testing for tier table
- ⏳ Integration testing for quote flow

## Deployment

### Firebase Hosting (Web)
```bash
firebase deploy --only hosting
```

### App Stores
```bash
# Android Play Store
flutter build appbundle --release

# iOS App Store  
flutter build ios --release
# Upload via Xcode or fastlane
```

## E-signature Integration

### Current Implementation
- Stub integration with webhook endpoints
- Status update handlers for signed/rejected events
- Extensible provider interface

### Supported Providers (Future)
- DocuSign API integration
- HelloSign/Dropbox Sign
- Adobe Sign
- PandaDoc

### Adding New Provider
1. Implement `ESignatureProvider` interface
2. Add webhook handler in Cloud Functions
3. Update quote status workflow
4. Configure provider credentials

## Email Provider Setup

### Current Implementation
- SendGrid integration (recommended)
- Firebase email extensions support
- Template-based email system

### Alternative Providers
- Mailgun
- AWS SES  
- Custom SMTP

### Swapping Email Providers
1. Update Cloud Function `sendQuoteEmail`
2. Change provider credentials in environment
3. Modify email templates if needed
4. Test delivery and tracking

## Troubleshooting

### Common Issues

#### FlutterFire Configuration
```bash
# Regenerate configuration
flutterfire configure --force
```

#### Build Issues
```bash
# Clean and rebuild
flutter clean
flutter pub get
dart run build_runner build --delete-conflicting-outputs
```

#### Firestore Rules
```bash
# Test rules locally
firebase emulators:start --only firestore
```

### Performance Optimization
- Enable Firestore offline persistence
- Implement proper query pagination
- Use cached network images
- Optimize PDF generation with background processing

## Contributing

1. Fork the repository
2. Create feature branch: `git checkout -b feature/new-feature`
3. Run tests: `flutter test`
4. Commit changes: `git commit -am 'Add new feature'`
5. Push branch: `git push origin feature/new-feature`
6. Submit pull request

## License

This project is licensed under the MIT License - see LICENSE file for details.

## Support

For support and questions:
- Create an issue in the repository
- Check the documentation in `/docs`
- Review the Firebase console for backend issues

---

**Built with Flutter & Firebase for bookkeeping professionals** 📊✨
