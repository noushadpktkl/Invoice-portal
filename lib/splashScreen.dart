import 'package:flutter/material.dart';
import 'package:positron_invoice_portal/invoice_list_screen.dart';
import 'package:positron_invoice_portal/login_screen.dart';
import 'package:positron_invoice_portal/provider.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:html' as html; // Add this import for web

class SplashScreen extends StatefulWidget {
  // String? tokenId; // Make it nullable

  SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  String? userId;
  String? fromPage;

  @override
  void initState() {
    super.initState();

    _getUrlParameters();

    final provider = Provider.of<InvoiceFormProvider>(context, listen: false);
    initializeApp(provider);
  }

  // Extract URL parameters
  void _getUrlParameters() {
    try {
      final uri = Uri.parse(html.window.location.href);

      setState(() {
        userId = uri.queryParameters['userId'];
        fromPage = uri.queryParameters['fromPage'];
      });

      print('URL Parameters received:');
      print('UserId: $userId');
      print('FromPage: $fromPage');

    } catch (e) {
      print('Error getting URL parameters: $e');
    }
  }

  Future<void> initializeApp(InvoiceFormProvider provider) async {
    try {
      // Delay splash screen for 2 seconds
      await Future.delayed(const Duration(seconds: 2));

      if (mounted) {
        // Check if tokenId from constructor or userId from URL exists
        //final effectiveTokenId = userId;
        final effectiveTokenId = '1761304415749';


        if (effectiveTokenId == null || effectiveTokenId.isEmpty) {
          // Not logged in → Go to LoginScreen
          ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("Token Id or User Id is missing"))
          );


        } else {
          await provider.userAuthorizedWithToken(
            effectiveTokenId,
            context,
            fromPage: fromPage, // Pass fromPage if your provider method supports it
          );
        }
      }
    } catch (e) {
      print("Error initializing app: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Error: $e"))
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Invoice Portal',
              style: GoogleFonts.poppins(
                color: const Color(0xFF6B1B4D),
                fontSize: 30,
                fontWeight: FontWeight.w700,
              ),
            ),
            // const SizedBox(height: 20),
            // // Optional: Show loading indicator
            // const CircularProgressIndicator(
            //   color: Color(0xFF6B1B4D),
            // ),
            // const SizedBox(height: 20),
            // // Optional: Show received parameters during debugging
            // if (userId != null)
            //   Text(
            //     'User ID: $userId',
            //     style: GoogleFonts.poppins(
            //       color: Colors.grey,
            //       fontSize: 12,
            //     ),
            //   ),
            // if (fromPage != null)
            //   Text(
            //     'From: $fromPage',
            //     style: GoogleFonts.poppins(
            //       color: Colors.grey,
            //       fontSize: 12,
            //     ),
            //   ),
          ],
        ),
      ),
    );
  }
}
