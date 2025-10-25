// ignore_for_file: avoid_print

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:easebuzz_flutter/easebuzz_flutter.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:positron_invoice_portal/Const/widget.dart';
import 'package:positron_invoice_portal/PaymentGateway/Service.dart';
import 'package:positron_invoice_portal/invoice_model.dart';
import 'package:url_launcher/url_launcher.dart';


class PaymentProvider extends ChangeNotifier {
  final _db = FirebaseFirestore.instance;

  bool isAttemptsAddingLoading = false;

  Future<bool> submitAttempt({
    required String paymentId,
    required double taxAmount,
    required double totalAmount,
    required String name,
    required String phone,
    required PlanModel plan


  }) async {
    try {
      isAttemptsAddingLoading = true;
      notifyListeners();

      await _db.collection("ATTEMPT").doc(paymentId).set({
        "ACCESS_STATUS": "PENDING",
        "AMOUNT": totalAmount.toStringAsFixed(0),
        "APP_VERSION": "",
        "ATTEMTED_ON": FieldValue.serverTimestamp(),
        "DEVICE_ID": "AD INVOICE",
        "NAME": name,
        "PANCHAYATH": "",
        "PANCHAYATH_ID": "",
        "PAYMENT_ID": paymentId,
        "PAYMENT_STATUS": "PENDING",
        "PHONE_NUMBER": phone,
        "PLAN_NAME": plan.planName,
        "WARD": "",
        "PLAN_INDEX": plan.planIndex,
        "TAX_AMOUNT": taxAmount.toStringAsFixed(0),
        "PLAN_AMOUNT": plan.planAmount,
      }, SetOptions(merge: true));

      return true;
    } catch (e) {
      debugPrint("Error uploading attempt: $e");
      return false;
    } finally {
      isAttemptsAddingLoading = false;
      notifyListeners();
    }
  }

  /////////////////////////////////////////////////////////////////////////////////////////////
  /////////////////////////////////////////////////////////////////////////////////////////////
  /////////////////////////////////////////////////////////////////////////////////////////////
  String? paymentURL;
  bool isUPIPaymentLoading = false;
  bool isQRCodePaymentLoading = false;

  final String baseUrl = "https://polster-2k25-395736832032.us-central1.run.app";



  /// Helper to reduce snackbar repetition

  StreamSubscription<DocumentSnapshot>? _paymentListener;



  bool isJson(String str) {
    try {
      json.decode(str);
      return true;
    } catch (e) {
      return false;
    }
  }





  //////////////////////////////////////////////////////////////////////////////////////////////
  //////////////////////////////////////////////////////////////////////////////////////////////
  //////////////////////////////////////////////////////////////////////////////////////////////
  /// sins plan page
  /////////////////////////////////////////////////////////////////////////
  String _selectedPlan = 'basic';

  // cached values for UI
  String _selectedPlanPrice = "₹0";
  String _selectedPlanStatus = "Coming Soon";
  int _selectedPlanIndex = 0;
  List<MapEntry<String, bool>> _selectedFeatures = [];

  String get selectedPlan => _selectedPlan;
  String get selectedPlanPrice => _selectedPlanPrice;
  String get selectedPlanStatus => _selectedPlanStatus;
  int get selectedPlanIndex => _selectedPlanIndex;
  List<MapEntry<String, bool>> get selectedFeatures => _selectedFeatures;



  // track expanded plans by key
  final Set<String> _expandedPlans = {};

  bool isExpanded(String key) => _expandedPlans.contains(key);

  void toggleExpanded(String key) {
    if (_expandedPlans.contains(key)) {
      _expandedPlans.remove(key);
    } else {
      _expandedPlans.add(key);
    }
    notifyListeners();
  }

  ///fetch wards
  List<String> wards = [];



  void startPayment(
      BuildContext ctx,
      String amount,
      String txnid,
      String firstname,
      String phone
      ) async {
    bool isLoading = true;

    String productinfo = "Test Product";
    String email = "spinegeneral@gmail.com";
    String surl = "https://pollstereazbuzz-395736832032.us-central1.run.app/eazebuzzcallback"; // Replace with your IP
    String furl = "https://pollstereazbuzz-395736832032.us-central1.run.app/eazebuzzcallback";
    const String baseUrl = "https://pollstereazbuzz-395736832032.us-central1.run.app/generate-hash";
    // Fetch hash from backend
    String? hash = await EasebuzzPaymentService.getPaymentHash(
      baseUrl: baseUrl,
      txnid: txnid,
      amount: amount,
      productinfo: productinfo,
      firstname: firstname,
      email: email,
    );

    if (hash == null) {
      print("Error: Unable to fetch hash from backend.");
      return;
    }

    // Initiate Payment
    var response = await EasebuzzPaymentService.initiatePayment(
      // var response = await EasebuzzPaymentService.initiatePaymentSeamLess(
      txnid: txnid,
      amount: amount,
      productinfo: productinfo,
      firstname: firstname,
      email: email,
      phone: phone,
      surl: surl,
      furl: furl,
      hash: hash,
    );

    isLoading = false;

    if (response.containsKey("error")) {
      print("Error: ${response["error"]}");
    } else {
      print("Payment Initiated: $response");

      String paymentId = response["data"];
      print("ssssssssssss :$paymentId");
      String payMode = "production"; // Use "production" for live mode

      String? response2 = await EasebuzzPaymentService.initiatePaymentSeamLess(
        txnid: txnid,
        amount: amount,
        productinfo: productinfo,
        firstname: firstname,
        email: email,
        phone: phone,
        surl: surl,
        furl: furl,
        hash: hash,
        accessKey: paymentId,
      );

      if (response2 != null && response2.isNotEmpty) {
        print(response2);
        print("fhdkjsala");
        launchUrlUPI(ctx, Uri.parse(response2));
      } else {
        print("QR link generation failed.");
      }
    }
  }

  final _easebuzzFlutterPlugin = EasebuzzFlutter();

  void startPaymentOld(
      BuildContext ctx,
      String amount,
      String txnid,
      String firstname,
      String phone,
      String plan,
      String panchayath,
      String ward,
      ) async {
    bool isLoading = true;
    String productinfo = "Test Product";
    String email = "spinegeneral@gmail.com";
    String surl = "https://pollstereazbuzz-395736832032.us-central1.run.app/eazebuzzcallback"; // Replace with your IP
    String furl = "https://pollstereazbuzz-395736832032.us-central1.run.app/eazebuzzcallback";
    const String baseUrl = "https://pollstereazbuzz-395736832032.us-central1.run.app/generate-hash";
    // Fetch hash from backend
    String? hash = await EasebuzzPaymentService.getPaymentHash(
      baseUrl: baseUrl,
      txnid: txnid,
      amount: amount,
      productinfo: productinfo,
      firstname: firstname,
      email: email,
    );
    if (hash == null) {
      print("Error: Unable to fetch hash from backend.");
      return;
    }
    // Initiate Payment
    var response = await EasebuzzPaymentService.initiatePayment(
      // var response = await EasebuzzPaymentService.initiatePaymentSeamLess(
      txnid: txnid,
      amount: amount,
      productinfo: productinfo,
      firstname: firstname,
      email: email,
      phone: phone,
      surl: surl,
      furl: furl,
      hash: hash,
    );

    print(response);
    print("kjefdesm");
    isLoading = false;

    if (response.containsKey("error")) {
      print("Errorl'ekwd;l,s;: ${response["error"]}");
    } else {
      print("Payment Initiated: $response");

      String paymentId = response["data"];
      String payMode = "production"; // Use "production" for live mode

      try {
        final paymentResponseString = await _easebuzzFlutterPlugin.payWithEasebuzz(paymentId, payMode);
        print("payment success $paymentResponseString");
        // Parse the JSON string
        Map<String, dynamic> paymentResponse = json.decode(paymentResponseString!);
        // Extract just the result
        String result = paymentResponse['result'];

        print("djndndnvifvie " + paymentResponse['result']);
        if (result == 'payment_successfull') {
          print("ffugdychskjlxkl");
          // listenForPlansPayment(txnid, plan, panchayath, ward, ctx);
          // listenForPayment(txnid, ctx);
        }
      } catch (e) {
        print("Payment failed: ${e.toString()}");
      }
    }
  }
}

Future<void> launchUrlUPI(BuildContext context, Uri _url) async {
  if (!await launchUrl(_url)) {
    throw 'Could not launch $_url';
  } else {}
}
