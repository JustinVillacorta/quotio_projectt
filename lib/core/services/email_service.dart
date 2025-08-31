import 'package:http/http.dart' as http;
import 'dart:convert';

/// Email service for Spark plan - uses EmailJS for client-side email sending
class EmailService {
  static const String _emailJSUrl = 'https://api.emailjs.com/api/v1.0/email/send';
  
  // You'll need to get these from EmailJS (free service)
  static const String _serviceId = 'YOUR_SERVICE_ID';
  static const String _templateId = 'YOUR_TEMPLATE_ID';
  static const String _publicKey = 'YOUR_PUBLIC_KEY';

  /// Send quote email using EmailJS (free tier: 200 emails/month)
  static Future<bool> sendQuoteEmail({
    required String recipientEmail,
    required String recipientName,
    required String quoteNumber,
    required String quotePdfUrl,
    required String senderName,
    required String senderEmail,
    String? customMessage,
  }) async {
    try {
      final emailData = {
        'service_id': _serviceId,
        'template_id': _templateId,
        'user_id': _publicKey,
        'template_params': {
          'to_email': recipientEmail,
          'to_name': recipientName,
          'from_name': senderName,
          'from_email': senderEmail,
          'quote_number': quoteNumber,
          'quote_pdf_url': quotePdfUrl,
          'custom_message': customMessage ?? 'Please find your quote attached.',
          'subject': 'Quote #$quoteNumber from $senderName',
        },
      };

      final response = await http.post(
        Uri.parse(_emailJSUrl),
        headers: {
          'Content-Type': 'application/json',
        },
        body: json.encode(emailData),
      );

      return response.statusCode == 200;
    } catch (e) {
      print('Error sending email: $e');
      return false;
    }
  }

  /// Send notification email to admin
  static Future<bool> sendAdminNotification({
    required String adminEmail,
    required String event,
    required String details,
  }) async {
    try {
      final emailData = {
        'service_id': _serviceId,
        'template_id': 'admin_notification_template',
        'user_id': _publicKey,
        'template_params': {
          'to_email': adminEmail,
          'event': event,
          'details': details,
          'timestamp': DateTime.now().toIso8601String(),
        },
      };

      final response = await http.post(
        Uri.parse(_emailJSUrl),
        headers: {
          'Content-Type': 'application/json',
        },
        body: json.encode(emailData),
      );

      return response.statusCode == 200;
    } catch (e) {
      print('Error sending admin notification: $e');
      return false;
    }
  }
}

/// Alternative: Formspree service (also free)
class FormspreeEmailService {
  static const String _formspreeUrl = 'https://formspree.io/f/YOUR_FORM_ID';

  static Future<bool> sendEmail({
    required String to,
    required String subject,
    required String message,
    String? attachmentUrl,
  }) async {
    try {
      final formData = {
        'email': to,
        'subject': subject,
        'message': message,
        if (attachmentUrl != null) 'attachment': attachmentUrl,
      };

      final response = await http.post(
        Uri.parse(_formspreeUrl),
        headers: {
          'Content-Type': 'application/json',
        },
        body: json.encode(formData),
      );

      return response.statusCode == 200;
    } catch (e) {
      print('Error sending email via Formspree: $e');
      return false;
    }
  }
}
