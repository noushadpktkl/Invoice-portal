import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:positron_invoice_portal/provider.dart';
import 'package:positron_invoice_portal/registration_list.dart';
import 'package:positron_invoice_portal/splashScreen.dart';
import 'package:positron_invoice_portal/view/grouping/grouping_portal.dart';
import 'package:provider/provider.dart';

import 'PaymentGateway/PaymentProvider.dart' show PaymentProvider;
import 'add_invoice_screen.dart';
import 'app_link_screen.dart';
import 'invoice_list_screen.dart';
import 'login_screen.dart';
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Initialize Firebase
  // await Firebase.initializeApp(
  //   options: const FirebaseOptions(
  //     apiKey: "AIzaSyD47hfSSrw2oSVHhLAzZlSRkfvx0KA8RVM",
  //     authDomain: "polster-2k25.firebaseapp.com",
  //     databaseURL: "https://polster-2k25-default-rtdb.firebaseio.com",
  //     projectId: "polster-2k25",
  //     storageBucket: "polster-2k25.firebasestorage.app",
  //     messagingSenderId: "988830094117",
  //     appId: "1:988830094117:web:94f441cdc153d14391c0cc",
  //     measurementId: "G-3ENBT5R6P9",
  //   ),
  // );
  await Firebase.initializeApp(
    options: const FirebaseOptions(
        apiKey: "AIzaSyDU7NsLz8Ns8uELRf-Dg9nuIy0kHm7WrM4",
        authDomain: "positron-registration.firebaseapp.com",
        projectId: "positron-registration",
        storageBucket: "positron-registration.firebasestorage.app",
        messagingSenderId: "329705105259",
        appId: "1:329705105259:web:0a490b677c21a0839bce2e",
        measurementId: "G-K8S1CSGPGK"
    ),
  );
  // Optional: initialize analytics
  FirebaseAnalytics analytics = FirebaseAnalytics.instance;
  final params = Uri.base.queryParameters;
  final tokenId = params['ID'] ?? '';
  runApp( MyApp(tokenId: tokenId,));
}

class MyApp extends StatelessWidget {
  String tokenId;
   MyApp({super.key,required this.tokenId});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [

        ChangeNotifierProvider(create: (context) => InvoiceFormProvider()),
        ChangeNotifierProvider(create: (context) => PaymentProvider()),

      ],

      child: MaterialApp(
        navigatorKey: navigatorKey,

        title: 'Positron Registration',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        ),
        home: RegistrationListPage(),
        // home: AppLinkScreen(),
        // home:SplashScreen(),
      ),
    );
  }
}
