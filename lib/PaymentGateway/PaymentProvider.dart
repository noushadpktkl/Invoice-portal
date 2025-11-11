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

import '../algolia_extension/panchayath_search_index.dart';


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




  final TextEditingController nameController = TextEditingController();
  final TextEditingController mobileNumberController = TextEditingController();
  final TextEditingController panchayathController = TextEditingController();

  String panchayathId = "";
  String district = "";

  // --- Error messages ---
  String? nameError;
  String? mobileError;
  String? panchayathError;

  bool isExpandedPanchayathMunicipalityCorp = false;

  void togglePanchayathMunicipalityCorpDropdown(value) {
    isExpandedPanchayathMunicipalityCorp = value;
    notifyListeners();
  }

  int panchayathDataPerPage = 10;

  List<Map<String, dynamic>> searchedStylesPanchayathList = [];
  bool panchayathSearchLoading = false;
  bool isPanchayathSearchLoadingMoreLoding = false;
  bool panchyathSearchHasMore = true;
  String currentPanchayathQuery = '';
  int _panchayathPage = 0;
  int _nbPages = 0;

  final panchayathService = PanchayathSearchIndex();

  /// Perform a fresh search (resets list, page = 0)
  Future<void> searchPanchayath(String query) async {
    currentPanchayathQuery = query.toLowerCase().trim();
    _panchayathPage = 0;
    _nbPages = 0;
    panchyathSearchHasMore = true;
    searchedStylesPanchayathList.clear();
    panchayathSearchLoading = true;
    notifyListeners();

    try {
      final res = await panchayathService.searchPanchayath(query: currentPanchayathQuery, page: _panchayathPage, hitsPerPage: panchayathDataPerPage);

      final hits = (res["hits"] as List?)?.cast<Map<String, dynamic>>() ?? [];
      _nbPages = (res["nbPages"] as int?) ?? 0;
      _panchayathPage = (res["page"] as int?) ?? 0;

      _mergeAndDedupPanchayath(hits);
      // hasMore = whether there are more pages after current
      panchyathSearchHasMore = _panchayathPage < (_nbPages - 1);
    } catch (e, st) {
      debugPrint('Search error: $e\n$st');
      // keep previous state; consider exposing error state if you want
      panchyathSearchHasMore = false;
    } finally {
      panchayathSearchLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadMorePanchayath() async {
    if (panchayathSearchLoading || isPanchayathSearchLoadingMoreLoding || !panchyathSearchHasMore || currentPanchayathQuery.isEmpty) return;
    isPanchayathSearchLoadingMoreLoding = true;

    try {
      final nextPage = _panchayathPage + 1;
      final res = await panchayathService.searchPanchayath(query: currentPanchayathQuery, page: nextPage, hitsPerPage: panchayathDataPerPage);

      final hits = (res["hits"] as List?)?.cast<Map<String, dynamic>>() ?? [];
      _nbPages = (res["nbPages"] as int?) ?? _nbPages;
      _panchayathPage = (res["page"] as int?) ?? nextPage;

      _mergeAndDedupPanchayath(hits);
      panchyathSearchHasMore = _panchayathPage < (_nbPages - 1);
    } catch (e, st) {
      debugPrint('Load more error: $e\n$st');
      // failed to load more -> keep current page; optionally set hasMore = false
    } finally {
      isPanchayathSearchLoadingMoreLoding = false;
      notifyListeners();
    }
  }

  /// Clear everything
  void clearSearchedPanchayathDatas() {
    searchedStylesPanchayathList.clear();
    currentPanchayathQuery = '';
    _panchayathPage = 0;
    _nbPages = 0;
    panchyathSearchHasMore = true;
    panchayathSearchLoading = false;
    isPanchayathSearchLoadingMoreLoding = false;
    notifyListeners();
  }

  /// Merge new hits and remove duplicates by objectID (Algolia standard)
  void _mergeAndDedupPanchayath(List<Map<String, dynamic>> newHits) {
    if (newHits.isEmpty) return;
    final existingIds = searchedStylesPanchayathList.map((h) => h['objectID']?.toString() ?? '').toSet();

    final filtered = newHits.where((h) {
      final id = h['objectID']?.toString() ?? '';
      return id.isNotEmpty && !existingIds.contains(id);
    }).toList();
    if (filtered.isNotEmpty) {
      searchedStylesPanchayathList.addAll(filtered);
      notifyListeners();
    }
  }

  /////////////////////////////////////////////////////////////////////////////////////////////
  /////////////////////////////////////////////////////////////////////////////////////////////
  /// --- Validate Form -----------------------------------------------------------------------

  bool validateForm() {
    bool isValid = true;

    // Name validation
    if (nameController.text.trim().isEmpty) {
      nameError = "Please enter your name";
      isValid = false;
    } else {
      nameError = null;
    }

    // Mobile validation
    if (mobileNumberController.text.trim().isEmpty) {
      mobileError = "Please enter your mobile number";
      isValid = false;
    } else if (mobileNumberController.text.trim().length != 10) {
      mobileError = "Please enter a valid 10-digit number";
      isValid = false;
    } else {
      mobileError = null;
    }


    if (panchayathController.text.isNotEmpty) {
      panchayathError = "Please select your panchayath";
      isValid = false;
    } else {
      panchayathError = null;
    }

    notifyListeners();
    return isValid;
  }

  void selectPanchayathMunicipalityCorp(String panchayathName, String panchayathNo, String districtName) {
    panchayathController.text = panchayathName.toUpperCase().trim();
    panchayathId = panchayathNo.trim();
    district = districtName;
    panchayathError = null; // clear error on selection
    isExpandedPanchayathMunicipalityCorp = false;
    notifyListeners();
  }


  String? selectedAlliance;

  bool isLoading = false;

  final List<String> allianceOptions = ["UDF", "LDF", "NDA", "INDEPENDENT"];

  final Map<String, String> appLinks = {
    "UDF": "https://pollster-deeplink-395736832032.us-central1.run.app/Pollster",
    "LDF": "https://votepulse-deeplink-395736832032.us-central1.run.app/Votepulse",
    "NDA": "https://votemitra-deeplink-395736832032.us-central1.run.app/VoteMitra",
    "INDEPENDENT": "https://winward-deeplink-395736832032.us-central1.run.app/WinWard",
  };

  /// 🧩 Validate all fields
  bool validateFields(String? panchayath) {
    nameError = nameController.text.trim().isEmpty ? "Please enter your name" : null;
    mobileError = mobileNumberController.text.trim().length != 10 ? "Enter valid 10-digit number" : null;
    panchayathError = panchayath == null ? "Please select your panchayath" : null;

    if (selectedAlliance == null) {
      panchayathError ??= "Please select alliance";
    }

    notifyListeners();
    return nameError == null && mobileError == null && panchayathError == null && selectedAlliance != null;
  }


  /// 🧾 Save registration data to Firestore
  Future<void> submitRegistration(deviceId,id) async {

    try {
      isLoading = true;
      notifyListeners();

      await FirebaseFirestore.instance.collection("REGISTRATIONS").doc(id).set({
        "name": nameController.text.trim(),
        "mobile": mobileNumberController.text.trim(),
        "panchayath": panchayathController.text,
        "district": district,
        "alliance": selectedAlliance,
        "timestamp": DateTime.now(),
        "device_id": deviceId,
      });

      debugPrint("✅ Registration added successfully");

      // 🔹 Clear controllers and selections
      nameController.clear();
      mobileNumberController.clear();
      panchayathController.clear();
      district = "";
      panchayathId = "";
      await openAppLink();
      selectedAlliance = null;
      notifyListeners();
    } on FirebaseException catch (e) {
      debugPrint("❌ Firebase Error: ${e.code} - ${e.message}");
    } catch (e) {
      debugPrint("❌ Unknown Error: $e");
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateNameInFirebase(deviceId,id) async {

    try {
      isLoading = false;
      notifyListeners();

      await FirebaseFirestore.instance.collection("REGISTRATIONS").doc(id).set({
        "name":nameController.text.trim(),
        "mobile": mobileNumberController.text.trim(),
        "panchayath": panchayathController.text,
        "district": district,
        "alliance": selectedAlliance,
        "timestamp": DateTime.now(),
        "device_id": deviceId,
      });

      debugPrint("✅ Registration added successfully");

      notifyListeners();
    } on FirebaseException catch (e) {
      debugPrint("❌ Firebase Error: ${e.code} - ${e.message}");
    } catch (e) {
      debugPrint("❌ Unknown Error: $e");
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }


  /// 🌐 Open Play Store link
  Future<void> openAppLink() async {
    final link = appLinks[selectedAlliance];
    print("selectedAlliance - $selectedAlliance -- ");
    print("linkeeeee - $link -- ");
    if (link != null) {
      final uri = Uri.parse(link);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
    }
  }



}

Future<void> launchUrlUPI(BuildContext context, Uri _url) async {
  if (!await launchUrl(_url)) {
    throw 'Could not launch $_url';
  } else {}
}
