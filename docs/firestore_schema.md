# Firestore Schema Documentation

## Collections Overview

### users/{userId}
```json
{
  "id": "string",
  "email": "string",
  "displayName": "string",
  "organizationId": "string",
  "photoUrl": "string?",
  "isEmailVerified": "boolean",
  "createdAt": "timestamp",
  "updatedAt": "timestamp"
}
```

### organizations/{orgId}
```json
{
  "id": "string",
  "name": "string",
  "members": ["string"], // Array of user IDs
  "settings": {
    "defaultThemeId": "string?",
    "logoUrl": "string?",
    "companyName": "string",
    "address": {
      "street": "string",
      "city": "string",
      "state": "string",
      "zipCode": "string",
      "country": "string"
    }
  },
  "createdAt": "timestamp",
  "updatedAt": "timestamp"
}
```

### categoryGroups/{groupId}
```json
{
  "id": "string",
  "name": "string",
  "description": "string",
  "organizationId": "string",
  "sortOrder": "number",
  "createdAt": "timestamp",
  "updatedAt": "timestamp"
}
```

### templates/{templateId}
```json
{
  "id": "string",
  "name": "string",
  "description": "string",
  "categoryGroupId": "string",
  "organizationId": "string",
  "version": "number",
  "isActive": "boolean",
  "createdBy": "string",
  "themeId": "string?",
  "items": [
    {
      "id": "string",
      "name": "string",
      "description": "string",
      "tier1Price": "number",
      "tier2Price": "number",
      "tier3Price": "number",
      "tier4Price": "number",
      "tier1Included": "boolean",
      "tier2Included": "boolean",
      "tier3Included": "boolean",
      "tier4Included": "boolean",
      "sortOrder": "number",
      "unit": "string?"
    }
  ],
  "createdAt": "timestamp",
  "updatedAt": "timestamp"
}
```

### clients/{clientId}
```json
{
  "id": "string",
  "companyName": "string",
  "contactName": "string",
  "email": "string",
  "phone": "string",
  "address": {
    "street": "string",
    "city": "string",
    "state": "string",
    "zipCode": "string",
    "country": "string"
  },
  "additionalEmails": ["string"],
  "organizationId": "string",
  "createdBy": "string",
  "createdAt": "timestamp",
  "updatedAt": "timestamp"
}
```

### clientQuotes/{quoteId}
```json
{
  "id": "string",
  "clientId": "string",
  "templateId": "string",
  "organizationId": "string",
  "templateSnapshot": {
    "templateName": "string",
    "templateVersion": "number",
    "categoryGroupName": "string",
    "items": [] // Same structure as template items
  },
  "selectedTier": "string", // "tier1", "tier2", "tier3", "tier4"
  "itemOverrides": [
    {
      "itemId": "string",
      "isIncluded": "boolean",
      "customPrice": "number?"
    }
  ],
  "status": "string", // "draft", "sent", "viewed", "approved", "rejected", "expired"
  "subtotal": "number",
  "discount": "number",
  "tax": "number",
  "total": "number",
  "notes": "string?",
  "themeId": "string?",
  "clientEmails": ["string"], // For security rules
  "activityLog": [
    {
      "id": "string",
      "action": "string",
      "userId": "string",
      "userName": "string",
      "timestamp": "timestamp",
      "details": "string?"
    }
  ],
  "createdBy": "string",
  "sentAt": "timestamp?",
  "viewedAt": "timestamp?",
  "approvedAt": "timestamp?",
  "rejectedAt": "timestamp?",
  "expiredAt": "timestamp?",
  "createdAt": "timestamp",
  "updatedAt": "timestamp"
}
```

### themes/{themeId}
```json
{
  "id": "string",
  "name": "string",
  "organizationId": "string",
  "fontFamily": "string",
  "fontScale": "number",
  "primaryColor": "string", // Hex color
  "secondaryColor": "string",
  "neutralColor": "string",
  "logoPlacement": "string", // "topLeft", "topCenter", "topRight"
  "headerStyle": {
    "height": "number",
    "backgroundColor": "string",
    "textColor": "string",
    "borderWidth": "number",
    "borderColor": "string?"
  },
  "footerStyle": {
    "height": "number",
    "backgroundColor": "string",
    "textColor": "string",
    "borderWidth": "number",
    "borderColor": "string?"
  },
  "isDefault": "boolean",
  "createdBy": "string",
  "createdAt": "timestamp",
  "updatedAt": "timestamp"
}
```

### analytics/quoteSummary
```json
{
  "organizationId": "string",
  "totalQuotes": "number",
  "quotesThisMonth": "number",
  "approvalRate": "number", // Percentage
  "averageQuoteValue": "number",
  "topTemplates": [
    {
      "templateId": "string",
      "templateName": "string",
      "usageCount": "number"
    }
  ],
  "monthlyStats": [
    {
      "month": "string", // YYYY-MM format
      "quotesGenerated": "number",
      "quotesApproved": "number",
      "totalValue": "number"
    }
  ],
  "lastUpdated": "timestamp"
}
```

## Indexes Required

```javascript
// Composite indexes for efficient queries
db.clientQuotes.createIndex({
  "organizationId": 1,
  "status": 1,
  "createdAt": -1
});

db.clientQuotes.createIndex({
  "organizationId": 1,
  "clientId": 1,
  "createdAt": -1
});

db.templates.createIndex({
  "organizationId": 1,
  "isActive": 1,
  "categoryGroupId": 1
});

db.clients.createIndex({
  "organizationId": 1,
  "companyName": 1
});
```
