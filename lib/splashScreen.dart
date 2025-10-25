import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:positron_invoice_portal/invoice_list_screen.dart';
import 'package:positron_invoice_portal/login_screen.dart';
import 'package:positron_invoice_portal/provider.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'login_screen.dart';

class SplashScreen extends StatefulWidget {
  String tokenId;
   SplashScreen({super.key,required this.tokenId});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    final provider = Provider.of<InvoiceFormProvider>(context, listen: false);
    initializeApp(provider);
  }

  Future<void> initializeApp(InvoiceFormProvider provider) async {
    try {


      // Delay splash screen for 2 seconds
      Future.delayed(const Duration(seconds: 2), () {
        if (widget.tokenId == null) {
          // Not logged in → Go to LoginScreen
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Token Id is missing")));
        } else {
          // Logged in → Check and navigate if authorized
          provider.userAuthorizedWithToken(widget.tokenId, context);
        }
      });
    } catch (e) {
      print("Error initializing app: $e");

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
          ],
        ),
      ),
    );
  }
}

