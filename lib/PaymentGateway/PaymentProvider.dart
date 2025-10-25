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
import 'package:url_launcher/url_launcher.dart';


class PaymentProvider extends ChangeNotifier {
  final _db = FirebaseFirestore.instance;


  //////////////////////////////////////////////////////////////////////////////////////
  /////// Support Bottom Sheet /////////////////////////////////////////////////////////
  //////////////////////////////////////////////////////////////////////////////////////

  // --- Controllers ---

  final TextEditingController nameController = TextEditingController();
  final TextEditingController mobileNumberController = TextEditingController();
  final TextEditingController panchayathController = TextEditingController();
  final TextEditingController wardController = TextEditingController();

  String panchayathId = "";

  // --- Error messages ---
  String? nameError;
  String? mobileError;
  String? wardError;
  String? panchayathError;

  /// --- Panchayath/Municipality/Corporation ---
  bool isExpandedPanchayathMunicipalityCorp = false;

  String? deviceId;

  void togglePanchayathMunicipalityCorpDropdown(value) {
    isExpandedPanchayathMunicipalityCorp = value;
    notifyListeners();
  }

  void selectPanchayathMunicipalityCorp(String panchayathName, String panchayathNo) {
    panchayathController.text = panchayathName.toLowerCase().trim();
    panchayathId = panchayathNo.trim();
    panchayathError = null; // clear error on selection
    isExpandedPanchayathMunicipalityCorp = false;
    notifyListeners();
  }

  /// --- Party / Alliance ---
  String? selectedParty;
  bool isExpandedPartyDropdown = false;

  void togglePartySelectionDropdown() {
    isExpandedPartyDropdown = !isExpandedPartyDropdown;
    notifyListeners();
  }

  /////////////////////////////////////////////////////////////////////////////////////////////
  ////// SEARCH PANCHAYATH WITH ALGOLIA EXTENTION  ////////////////////////////////////////////
  /////////////////////////////////////////////////////////////////////////////////////////////
  int panchayathDataPerPage = 10;

  List<Map<String, dynamic>> searchedStylesPanchayathList = [];
  bool panchayathSearchLoading = false;
  bool isPanchayathSearchLoadingMoreLoding = false;
  bool panchyathSearchHasMore = true;
  String currentPanchayathQuery = '';
  int _panchayathPage = 0;
  int _nbPages = 0;


  /// Perform a fresh search (resets list, page = 0)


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

    // // Panchayath validation
    // if (panchayathController.text.isEmpty) {
    //   panchayathError = "Please select Panchayath/Municipality/Corporation";
    //   isValid = false;
    // } else {
    //   panchayathError = null;
    // }
    //
    // // Ward validation
    // if (wardController.text.trim().isEmpty) {
    //   wardError = "Please enter your ward";
    //   isValid = false;
    // } else {
    //   wardError = null;
    // }

    if (panchayathController.text.isNotEmpty && wardController.text.trim().isEmpty) {
      wardError = "Please select your ward";
      isValid = false;
    } else {
      wardError = null;
    }

    notifyListeners();
    return isValid;
  }

  void clearEnquiryForm() {
    // Clear text controllers
    nameController.clear();
    mobileNumberController.clear();
    panchayathController.clear();
    wardController.clear();

    // Reset dropdowns
    selectedParty = null;

    // Reset errors
    nameError = null;
    mobileError = null;
    wardError = null;
    panchayathError = null;

    // Reset dropdown expansion
    isExpandedPanchayathMunicipalityCorp = false;
    isExpandedPartyDropdown = false;

    // PAYMENT URL IS NOW ASSIGN TO NULL, WHEN BACK FROM THE GET THE PLAN PAGE
    paymentURL = null;
    _paymentListener?.cancel();

    notifyListeners();
  }

  //////////////////////////////////////////////////////////////////////////////////////
  /////// Constructor: Get Device ID once //////////////////////////////////////////////
  //////////////////////////////////////////////////////////////////////////////////////


  /////////////////////////////////////////////////////////////////////////////////////////////
  ////// Upload to Firestore ENQUIRIES ////////////////////////////////////////////////////////
  /////////////////////////////////////////////////////////////////////////////////////////////

  bool isEnquireesAddingLoading = false;

  Future<bool> submitEnquiry({
    required String appVersion,
  }) async {
    try {
      isEnquireesAddingLoading = true;
      notifyListeners();

      await _db.collection("ENQUIRIES").doc(deviceId).set({
        "ENQUIRY_ID": deviceId,
        "AMOUNT": _selectedPlanPrice.substring(1),
        "ENQUIRY_DATE": FieldValue.serverTimestamp(),
        "DEVICE_ID": deviceId,
        "NAME": nameController.text.trim(),
        "PHONE_NUMBER": mobileNumberController.text.trim(),
        "APP_VERSION": appVersion,
        "PANCHAYATH": panchayathController.text.trim(),
        "PANCHAYATH_ID": panchayathId,
        "WARD": wardController.text.trim(),
      }, SetOptions(merge: true));

      /// ✅ Show success snackbar
      HoverSnackbar.show("Enquiry submitted successfully");
      clearEnquiryForm();

      return true;
    } catch (e) {
      debugPrint("Error uploading enquiry: $e");

      /// ❌ Show error snackbar
      HoverSnackbar.show("Failed to submit enquiry");

      return false;
    } finally {
      isEnquireesAddingLoading = false;
      notifyListeners();
    }
  }

  /////////////////////////////////////////////////////////////////////////////////////////////
  ////// Fetch From Firestore ENQUIRIES ///////////////////////////////////////////////////////
  /////////////////////////////////////////////////////////////////////////////////////////////

  bool isFetchingEnquiry = false;

  Future<void> fetchEnquiry() async {
    if (deviceId == null) return;

    try {
      isFetchingEnquiry = true;
      notifyListeners();

      final docSnapshot = await _db.collection("ENQUIRIES").doc(deviceId).get();

      if (docSnapshot.exists) {
        final data = docSnapshot.data()!;

        // --- Populate Controllers ---
        nameController.text = data["NAME"] ?? "";
        mobileNumberController.text = data["PHONE_NUMBER"] ?? "";
        wardController.text = data["WARD"] ?? "";

        // --- Populate Dropdowns ---
        panchayathController.text = data["PANCHAYATH"];
        panchayathId = data["PANCHAYATH_ID"];
        fetchWardsByPanchayath(panchayathId);
        selectedParty = data["PARTY"];
        wardController.text = data["WARD"] ?? "";

        // Clear errors
        nameError = null;
        mobileError = null;
        wardError = null;
        panchayathError = null;

        notifyListeners();
      } else {
        debugPrint("No enquiry found for deviceId: $deviceId");
      }
    } catch (e) {
      debugPrint("Error fetching enquiry: $e");
    } finally {
      isFetchingEnquiry = false;
      notifyListeners();
    }
  }

  Future<bool> findEnquiry() async {
    if (deviceId == null) return false;

    try {
      isFetchingEnquiry = true;
      notifyListeners();

      final docSnapshot = await _db.collection("ENQUIRIES").doc(deviceId).get();

      if (docSnapshot.exists) {
        print("Enquiry found for deviceId: $deviceId");
        return true;
      } else {
        debugPrint("No enquiry found for deviceId: $deviceId");
        return false;
      }
    } catch (e) {
      debugPrint("Error fetching enquiry: $e");
      return false;
    } finally {
      isFetchingEnquiry = false;
      notifyListeners();
    }
  }

  //////////////////////////////////////////////////////////////////////////////////////////////
  /// PAYMENT FUNCTION  ////////////////////////////////////////////////////////////////////////
  //////////////////////////////////////////////////////////////////////////////////////////////

  bool isAttemptsAddingLoading = false;

  Future<bool> submitAttempt({
    required String paymentId,
    required String appVersion,
    required double taxAmount,
    required double totalAmount,
  }) async {
    try {
      isAttemptsAddingLoading = true;
      notifyListeners();

      await _db.collection("ATTEMPT").doc(paymentId).set({
        "ACCESS_STATUS": "PENDING",
        "AMOUNT": totalAmount.toStringAsFixed(0),
        "APP_VERSION": appVersion,
        "ATTEMTED_ON": FieldValue.serverTimestamp(),
        "DEVICE_ID": deviceId,
        "NAME": nameController.text.trim(),
        "PANCHAYATH": panchayathController.text.trim(),
        "PANCHAYATH_ID": panchayathId,
        "PAYMENT_ID": paymentId,
        "PAYMENT_STATUS": "PENDING",
        "PHONE_NUMBER": mobileNumberController.text.trim(),
        "PLAN_NAME": _selectedPlan,
        "WARD": wardController.text.trim(),
        "PLAN_INDEX": selectedPlanIndex,
        "TAX_AMOUNT": taxAmount.toStringAsFixed(0),
        "PLAN_AMOUNT": _selectedPlanPrice.substring(1),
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

  Future<void> generateOmniWareUrlUPI({
    required BuildContext context,
    required String transactionId,
    required String amount,
    required String userAddress,
    required String planName,
    required String panchayath,
    required String ward,
  }) async {
    String? url;
    var mainResponse;

    // Reset values
    paymentURL = null;
    notifyListeners();

    try {
      isUPIPaymentLoading = true;
      notifyListeners();

      if (kDebugMode) {
        amount = "2";
      }

      final amountString = double.parse(amount).toStringAsFixed(0);
      final uri = Uri.parse('$baseUrl/getpaymentrequesturl');
      final headers = {'Content-Type': 'application/json'};

      final body = {
        'order_id': transactionId,
        'description': '$planName - $panchayath - $ward',
        'amount': amountString,
        'phone': "9446085810",
        'city': userAddress,
      };

      final response = await http.post(uri, headers: headers, body: json.encode(body));
      mainResponse = response.body;

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data["data"] != null) {
          final dataSection = data["data"];

          if (dataSection["upi_intent_url"] != null) {
            url = "${dataSection["upi_intent_url"]}&tn=PLN$transactionId";
            isUPIPaymentLoading = false;
            paymentURL = url;
            notifyListeners();

            // Start listening for payment completion
            listenForPlansPayment(transactionId, planName, panchayath, ward, context);
            return;
          } else {
            throw Exception("upi_intent_url not found in response");
          }
        } else {
          throw Exception("Invalid response structure: 'data' missing or null");
        }
      } else {
        isUPIPaymentLoading = false;
        paymentURL = null;
        notifyListeners();

        // Try parsing error
        try {
          final errorData = jsonDecode(response.body);
          final errorMessage = errorData['error']?['message'] ?? 'Unknown error';
          _showSnackBar(context, "Payment Error: $errorMessage");
        } catch (_) {
          _showSnackBar(context, "Payment request failed. Please try again.");
        }
      }
    } catch (error) {
      isUPIPaymentLoading = false;
      paymentURL = null;
      notifyListeners();

      _showSnackBar(context, "Network error occurred. Please check your connection and try again.");
    }
  }

  Future<String?> generateOmniWareURLForQRCode({
    required BuildContext context,
    required String transactionId,
    required String amount,
    required String userAddress,
    required String planName,
    required String panchayath,
    required String ward,
  }) async {
    String? url;
    var mainResponse;

    try {
      isQRCodePaymentLoading = true;
      notifyListeners();

      final uri = Uri.parse('$baseUrl/getpaymentrequesturl');
      final headers = {'Content-Type': 'application/json'};

      if (kDebugMode) {
        amount = "2";
      }

      final amountString = double.parse(amount).toStringAsFixed(0);

      final body = {
        'order_id': transactionId,
        'description': '$planName - $panchayath - $ward',
        'amount': amountString,
        'phone': "9446085810",
        'city': userAddress,
      };

      final response = await http.post(
        uri,
        headers: headers,
        body: json.encode(body),
      );

      mainResponse = response.body;

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data["data"] != null) {
          final dataSection = data["data"];

          if (dataSection["upi_intent_url"] != null) {
            url = "${dataSection["upi_intent_url"]}&tn=PLN$transactionId";

            // Listen for payment completion
            listenForPlansPayment(transactionId, planName, panchayath, ward, context);

            isQRCodePaymentLoading = false;
            paymentURL = url;
            notifyListeners();
            return url;
          } else {
            throw Exception("upi_intent_url not found in response");
          }
        } else {
          throw Exception("Invalid response structure: 'data' missing or null");
        }
      } else {
        isQRCodePaymentLoading = false;
        notifyListeners();
        return null;
      }
    } catch (error) {
      // Handle JSON error responses
      if (isJson(mainResponse)) {
        final decoded = json.decode(mainResponse);

        if (decoded.containsKey('error')) {
          final errorMessage = decoded['error']['message'] ?? "Unknown error";
          print("🚨 Plans QR Error: $errorMessage");

          if (errorMessage == "Order ID already used in the past") {
            _showSnackBar(context, 'Plans Payment: Try again with different transaction ID');
          } else if (errorMessage == "The Phone field contains an invalid number.") {
            _showSnackBar(context, 'Plans Payment: Enter a valid Phone Number');
          } else if (errorMessage == "The City field is required.") {
            _showSnackBar(context, 'Plans Payment: City information is required');
          } else {
            _showSnackBar(context, 'Plans QR Error: $errorMessage');
          }
        }
      } else {
        if (amount == "1") {
          _showSnackBar(context, 'Plans Payment: Minimum amount: ₹2');
        }
      }

      isQRCodePaymentLoading = false;
      notifyListeners();
      paymentURL = null;
      return null;
    }
  }

  /// Helper to reduce snackbar repetition
  void _showSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 3),
        content: Text(
          message,
          style: const TextStyle(color: Colors.white),
        ),
      ),
    );
  }

  StreamSubscription<DocumentSnapshot>? _paymentListener;

  Future<void> listenForPlansPayment(
      String transactionId,
      String plan,
      String panchayath,
      String ward,
      BuildContext context,
      ) async {
    print("🔍 Listening for Plans Payment in real-time: $transactionId");

    // Cancel any existing listener before starting a new one
    await _paymentListener?.cancel();

    _paymentListener = _db.collection('PAYMENTS').doc(transactionId).snapshots().listen((snapshot) async {
      if (snapshot.exists) {
        print("⏳ Payment document not found yet for: $transactionId");

        final data = snapshot.data() as Map<String, dynamic>;
        final status = data['PAYMENT_STATUS'] ?? '';

        print("📌 Payment Status [$transactionId]: $status");

        switch (status.toUpperCase()) {
          case 'SUCCESS':
            print("✅ Payment successful for $transactionId");

            // Reset loaders
            isUPIPaymentLoading = false;
            paymentURL = null;
            notifyListeners();

            if (context.mounted) {
              fetchPlanHistory();

            }

            // Stop listening after success
            await _paymentListener?.cancel();
            break;

          case 'FAILED':
            print("❌ Payment failed for $transactionId");

            // Reset loaders
            isUPIPaymentLoading = false;
            paymentURL = null;
            notifyListeners();

            if (context.mounted) {

            }

            // Stop listening after failure
            await _paymentListener?.cancel();
            break;

          case 'PENDING':
          default:
            print("⏳ Payment still pending for $transactionId (Status: $status)");
            break;
        }
      }
    }, onError: (error) {
      print("⚠️ Error listening for payment: $error");
    });
  }


  bool isJson(String str) {
    try {
      json.decode(str);
      return true;
    } catch (e) {
      return false;
    }
  }

  /////////////////////////////////////////////////////////////////////////////////////////////
  /// PAYMENT HISTORY
  ///
  List<Map<String, dynamic>> paymentsHistoryList = [];
  bool isPlanHistoryFetching = false;

  Future<void> fetchPlanHistory() async {
    isPlanHistoryFetching = true;
    notifyListeners();
    try {
      QuerySnapshot snapshot = await _db.collection("PAYMENTS").where("DEVICE_ID", isEqualTo: deviceId).get();

      List<Map<String, dynamic>> payments = snapshot.docs.map((doc) => {"ID": doc.id, ...doc.data() as Map<String, dynamic>}).toList();

      paymentsHistoryList = payments;
      setCurrentPlan();
      isPlanHistoryFetching = false;
      notifyListeners();
    } catch (e) {
      print("Error fetching payments: $e");
      isPlanHistoryFetching = false;
      notifyListeners();
    }
  }

  Map<String, dynamic>? currentPlan;

  void setCurrentPlan() {
    if (paymentsHistoryList.isEmpty) {
      currentPlan = null;
      return;
    }

    // Find the payment entry with the highest PLAN_INDEX
    paymentsHistoryList.sort((a, b) {
      final int indexA = a['PLAN_INDEX'] is int ? a['PLAN_INDEX'] : int.tryParse(a['PLAN_INDEX'].toString()) ?? 0;
      final int indexB = b['PLAN_INDEX'] is int ? b['PLAN_INDEX'] : int.tryParse(b['PLAN_INDEX'].toString()) ?? 0;
      return indexB.compareTo(indexA); // descending order
    });

    // Assign the highest one as current plan
    currentPlan = paymentsHistoryList.first;

    debugPrint("✅ Current Plan: ${currentPlan?['PLAN_NAME']} (Index: ${currentPlan?['PLAN_INDEX']})");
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

  /// Fetch wards by Panchayath ID
  String? selectedWard;
  Future<void> fetchWardsByPanchayath(String panchayathId) async {
    try {
      if (panchayathId == null || panchayathId.isEmpty || panchayathController.text.isEmpty) {
        wards = [];
        selectedWard = null;
        wardController.clear();
        notifyListeners();
        return;
      }

      selectedWard = null;
      wardController.clear();
      notifyListeners();

      final snapshot = await FirebaseFirestore.instance.collection("WARD").where("PANCHAYATH NUMBER", isEqualTo: panchayathId).get();
      wards = snapshot.docs.map((doc) {
        return doc['WARD NAME'].toString();
      }).toList();
      print(wards);
      print("wards");

      wardError = null;
      notifyListeners();
    } catch (e) {
      wardError = "Failed to fetch wards";
      notifyListeners();
    }
  }

  void setWard(String wardNumber, TextEditingController wardController) {
    selectedWard = wardNumber;
    wardController.text = wardNumber;
    wardError = null;
    notifyListeners();
  }

  void startPayment(BuildContext ctx, String amount, String txnid, String firstname, String phone) async {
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

    if(kDebugMode) {

    }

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
          listenForPlansPayment(txnid, plan, panchayath, ward, ctx);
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
