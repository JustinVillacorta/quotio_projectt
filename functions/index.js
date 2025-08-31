const functions = require('firebase-functions');
const admin = require('firebase-admin');
const { sendEmail } = require('./email-service');
const { generatePDF } = require('./pdf-generator');

admin.initializeApp();

// Send quote via email
exports.sendQuoteEmail = functions.https.onCall(async (data, context) => {
  // Verify user authentication
  if (!context.auth) {
    throw new functions.https.HttpsError('unauthenticated', 'User must be authenticated');
  }

  const { quoteId, recipientEmail, message } = data;

  try {
    // Get quote data
    const quoteDoc = await admin.firestore().collection('clientQuotes').doc(quoteId).get();
    if (!quoteDoc.exists) {
      throw new functions.https.HttpsError('not-found', 'Quote not found');
    }

    const quote = quoteDoc.data();
    
    // Generate secure access token for client viewing
    const accessToken = admin.auth().createCustomToken(quoteId);
    const viewUrl = `https://your-domain.com/quote/view/${quoteId}?token=${accessToken}`;

    // Send email
    await sendEmail({
      to: recipientEmail,
      subject: `Quote from ${quote.organizationName} - ${quote.templateSnapshot.templateName}`,
      template: 'quote-notification',
      data: {
        quoteName: quote.templateSnapshot.templateName,
        total: quote.total,
        viewUrl: viewUrl,
        message: message || '',
      }
    });

    // Update quote status
    await admin.firestore().collection('clientQuotes').doc(quoteId).update({
      status: 'sent',
      sentAt: admin.firestore.FieldValue.serverTimestamp(),
      clientEmails: admin.firestore.FieldValue.arrayUnion(recipientEmail),
      activityLog: admin.firestore.FieldValue.arrayUnion({
        id: admin.firestore().collection('tmp').doc().id,
        action: 'quote_sent',
        userId: context.auth.uid,
        userName: context.auth.token.name || context.auth.token.email,
        timestamp: admin.firestore.FieldValue.serverTimestamp(),
        details: `Sent to ${recipientEmail}`
      })
    });

    return { success: true, viewUrl };
  } catch (error) {
    console.error('Error sending quote email:', error);
    throw new functions.https.HttpsError('internal', 'Failed to send email');
  }
});

// Generate PDF for quote
exports.generateQuotePDF = functions.https.onCall(async (data, context) => {
  if (!context.auth) {
    throw new functions.https.HttpsError('unauthenticated', 'User must be authenticated');
  }

  const { quoteId, themeId } = data;

  try {
    // Get quote and theme data
    const [quoteDoc, themeDoc] = await Promise.all([
      admin.firestore().collection('clientQuotes').doc(quoteId).get(),
      themeId ? admin.firestore().collection('themes').doc(themeId).get() : null
    ]);

    if (!quoteDoc.exists) {
      throw new functions.https.HttpsError('not-found', 'Quote not found');
    }

    const quote = quoteDoc.data();
    const theme = themeDoc?.data();

    // Generate PDF
    const pdfBuffer = await generatePDF(quote, theme);
    
    // Upload to Storage
    const bucket = admin.storage().bucket();
    const fileName = `clients/${quote.clientId}/quotes/${quoteId}/quote-${Date.now()}.pdf`;
    const file = bucket.file(fileName);
    
    await file.save(pdfBuffer, {
      metadata: {
        contentType: 'application/pdf'
      }
    });

    // Get signed URL
    const [signedUrl] = await file.getSignedUrl({
      action: 'read',
      expires: Date.now() + 24 * 60 * 60 * 1000 // 24 hours
    });

    // Log activity
    await admin.firestore().collection('clientQuotes').doc(quoteId).update({
      activityLog: admin.firestore.FieldValue.arrayUnion({
        id: admin.firestore().collection('tmp').doc().id,
        action: 'pdf_generated',
        userId: context.auth.uid,
        userName: context.auth.token.name || context.auth.token.email,
        timestamp: admin.firestore.FieldValue.serverTimestamp(),
        details: 'PDF generated and stored'
      })
    });

    return { pdfUrl: signedUrl, fileName };
  } catch (error) {
    console.error('Error generating PDF:', error);
    throw new functions.https.HttpsError('internal', 'Failed to generate PDF');
  }
});

// Handle e-signature webhook
exports.handleESignatureWebhook = functions.https.onRequest(async (req, res) => {
  try {
    const { quoteId, status, signedAt, signerEmail } = req.body;

    if (!quoteId || !status) {
      return res.status(400).json({ error: 'Missing required fields' });
    }

    const updateData = {
      activityLog: admin.firestore.FieldValue.arrayUnion({
        id: admin.firestore().collection('tmp').doc().id,
        action: `signature_${status}`,
        userId: 'system',
        userName: 'E-signature System',
        timestamp: admin.firestore.FieldValue.serverTimestamp(),
        details: `Document ${status} by ${signerEmail}`
      }),
      updatedAt: admin.firestore.FieldValue.serverTimestamp()
    };

    if (status === 'signed') {
      updateData.status = 'approved';
      updateData.approvedAt = signedAt ? new Date(signedAt) : admin.firestore.FieldValue.serverTimestamp();
    } else if (status === 'rejected') {
      updateData.status = 'rejected';
      updateData.rejectedAt = admin.firestore.FieldValue.serverTimestamp();
    }

    await admin.firestore().collection('clientQuotes').doc(quoteId).update(updateData);

    res.json({ success: true });
  } catch (error) {
    console.error('Error handling e-signature webhook:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

// Scheduled function to expire old quotes
exports.expireOldQuotes = functions.pubsub.schedule('every 24 hours').onRun(async (context) => {
  const thirtyDaysAgo = new Date();
  thirtyDaysAgo.setDate(thirtyDaysAgo.getDate() - 30);

  const expiredQuotes = await admin.firestore()
    .collection('clientQuotes')
    .where('status', '==', 'sent')
    .where('sentAt', '<', thirtyDaysAgo)
    .get();

  const batch = admin.firestore().batch();

  expiredQuotes.forEach((doc) => {
    batch.update(doc.ref, {
      status: 'expired',
      expiredAt: admin.firestore.FieldValue.serverTimestamp(),
      activityLog: admin.firestore.FieldValue.arrayUnion({
        id: admin.firestore().collection('tmp').doc().id,
        action: 'auto_expired',
        userId: 'system',
        userName: 'System',
        timestamp: admin.firestore.FieldValue.serverTimestamp(),
        details: 'Quote automatically expired after 30 days'
      })
    });
  });

  if (expiredQuotes.size > 0) {
    await batch.commit();
    console.log(`Expired ${expiredQuotes.size} quotes`);
  }

  return null;
});

// Update analytics on quote changes
exports.updateAnalytics = functions.firestore
  .document('clientQuotes/{quoteId}')
  .onWrite(async (change, context) => {
    const before = change.before.data();
    const after = change.after.data();

    if (!after) return; // Document deleted

    const organizationId = after.organizationId;
    const analyticsRef = admin.firestore().collection('analytics').doc('quoteSummary');

    // Get current analytics
    const analyticsDoc = await analyticsRef.get();
    const analytics = analyticsDoc.exists ? analyticsDoc.data() : {
      organizationId,
      totalQuotes: 0,
      quotesThisMonth: 0,
      approvalRate: 0,
      averageQuoteValue: 0,
      topTemplates: [],
      monthlyStats: [],
      lastUpdated: null
    };

    // Update counters based on status changes
    if (!before && after) {
      // New quote created
      analytics.totalQuotes += 1;
      
      const now = new Date();
      const currentMonth = `${now.getFullYear()}-${String(now.getMonth() + 1).padStart(2, '0')}`;
      
      // Update monthly stats
      const monthIndex = analytics.monthlyStats.findIndex(stat => stat.month === currentMonth);
      if (monthIndex >= 0) {
        analytics.monthlyStats[monthIndex].quotesGenerated += 1;
      } else {
        analytics.monthlyStats.push({
          month: currentMonth,
          quotesGenerated: 1,
          quotesApproved: 0,
          totalValue: 0
        });
      }
    }

    if (before?.status !== 'approved' && after.status === 'approved') {
      // Quote approved
      const currentMonth = `${new Date().getFullYear()}-${String(new Date().getMonth() + 1).padStart(2, '0')}`;
      const monthIndex = analytics.monthlyStats.findIndex(stat => stat.month === currentMonth);
      
      if (monthIndex >= 0) {
        analytics.monthlyStats[monthIndex].quotesApproved += 1;
        analytics.monthlyStats[monthIndex].totalValue += after.total;
      }
    }

    // Recalculate approval rate
    const approvedCount = analytics.monthlyStats.reduce((sum, stat) => sum + stat.quotesApproved, 0);
    analytics.approvalRate = analytics.totalQuotes > 0 ? (approvedCount / analytics.totalQuotes) * 100 : 0;

    // Update average quote value
    const totalValue = analytics.monthlyStats.reduce((sum, stat) => sum + stat.totalValue, 0);
    analytics.averageQuoteValue = approvedCount > 0 ? totalValue / approvedCount : 0;

    analytics.lastUpdated = admin.firestore.FieldValue.serverTimestamp();

    await analyticsRef.set(analytics, { merge: true });
  });
