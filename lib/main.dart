import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:positron_invoice_portal/provider.dart';
import 'package:positron_invoice_portal/splashScreen.dart';
import 'package:provider/provider.dart';

import 'PaymentGateway/PaymentProvider.dart' show PaymentProvider;
import 'add_invoice_screen.dart';
import 'invoice_list_screen.dart';
import 'login_screen.dart';
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Initialize Firebase
  await Firebase.initializeApp(
    options: const FirebaseOptions(
      apiKey: "AIzaSyD47hfSSrw2oSVHhLAzZlSRkfvx0KA8RVM",
      authDomain: "polster-2k25.firebaseapp.com",
      databaseURL: "https://polster-2k25-default-rtdb.firebaseio.com",
      projectId: "polster-2k25",
      storageBucket: "polster-2k25.firebasestorage.app",
      messagingSenderId: "988830094117",
      appId: "1:988830094117:web:94f441cdc153d14391c0cc",
      measurementId: "G-3ENBT5R6P9",
    ),
  );
  // Optional: initialize analytics
  FirebaseAnalytics analytics = FirebaseAnalytics.instance;
  final params = Uri.base.queryParameters;
 // final tokenId = params['ID'] ?? '';
  final tokenId = '1761304415749';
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

        title: 'Invoice Generator',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          // This is the theme of your application.
          //
          // TRY THIS: Try running your application with "flutter run". You'll see
          // the application has a purple toolbar. Then, without quitting the app,
          // try changing the seedColor in the colorScheme below to Colors.green
          // and then invoke "hot reload" (save your changes or press the "hot
          // reload" button in a Flutter-supported IDE, or press "r" if you used
          // the command line to start the app).
          //
          // Notice that the counter didn't reset back to zero; the application
          // state is not lost during the reload. To reset the state, use hot
          // restart instead.
          //
          // This works for code too, not just values: Most code changes can be
          // tested with just a hot reload.
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        ),
        home: SplashScreen(tokenId: tokenId,),
      ),
    );
  }
}
