import 'dart:convert';
import 'package:http/http.dart' as http;

class EasebuzzPaymentService {
  static const String apiUrl = "https://pay.easebuzz.in/payment/initiateLink";
  // static const String apiUrl = "https://pay.easebuzz.in/initiate_seamless_payment";
  // static const String backendUrl = "http://your-backend-server.com"; // Replace with actual backend URL
  // static const String backendUrl = "http://localhost:8080";
  // static const String backendUrl = "https://skssfjariyarun-395736832032.us-central1.run.app";
  // static const String key = "JI715MO8CO"; // Remove later (not needed in frontend)
  static const String key = "SC7AVZX3G0"; // Remove later (not needed in frontend)

  // Fetch hash from backend
  // Change to your IP if needed

  static Future<String?> getPaymentHash({
    required String baseUrl,
    required String txnid,
    required String amount,
    required String productinfo,
    required String firstname,
    required String email,
  }) async {
    try {
      print("Requesting hash from: $baseUrl/generate-hash");

      final response = await http.post(
        Uri.parse(baseUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'txnid': txnid,
          'amount': amount,
          'productinfo': productinfo,
          'firstname': firstname,
          'email': email,
        }),
      );

      print('Hash response status: ${response.statusCode}');
      print('Hash response body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print("ddddddddddddfininv : "+data.toString());
        return data['hash'];
        // if (data['success'] == true) {
        //
        // }
      }

      return null;
    } catch (e) {
      print('Network error getting hash: $e');
      return null;
    }
  }
  // Initiate payment
  static Future<Map<String, dynamic>> initiatePayment({
    required String txnid,
    required String amount,
    required String productinfo,
    required String firstname,
    required String email,
    required String phone,
    required String surl,
    required String furl,
    required String hash,
  }) async {
    try {
      final response = await http.post(
        Uri.parse(apiUrl),
        headers: {"Content-Type": "application/x-www-form-urlencoded"},
        body: {
          "key": key,
          "txnid": txnid,
          "amount": amount,
          "productinfo": productinfo,
          "firstname": firstname,
          "email": email,
          "phone": phone,
          "surl": surl,
          "furl": furl,
          "hash": hash,
          "request_flow": 'SEAMLESS',
        },
      );

      print(response);
      print("rgjhfkdsk");
      if (response.statusCode == 200) {
        print("dddddddddddddddjrelgkf;wdls ${response.body}");
        print("eeegggggggggg ${json.decode(response.body)}");
        return json.decode(response.body);
      } else {
        return {"error": "Failed to initiate payment", "statusCode": response.statusCode};
      }
    } catch (e) {
      return {"error": "Exception occurred: ${e.toString()}"};
    }
  }









  static Future<String?> initiatePaymentSeamLess({
    required String txnid,
    required String amount,
    required String productinfo,
    required String firstname,
    required String email,
    required String phone,
    required String surl,
    required String furl,
    required String hash,
    required String accessKey,
  }) async {
    const apiUrl = "https://pay.easebuzz.in/initiate_seamless_payment/";
    print("sssssssssssssc $amount  $firstname $phone $accessKey ");
    try {
      final response = await http.post(
        Uri.parse(apiUrl),
        headers: {
          "Content-Type": "application/x-www-form-urlencoded",
        },
        body: {
          "access_key": accessKey,
          "payment_mode": "UPI",
          "upi_qr": "true",
          "request_mode": "SUVA",
        },
      );

      print("API Responsewlkdsal: ${response.body}");
      print("API statusCode : ${response.statusCode}");

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        final qrLink = decoded['qr_link'];
        return qrLink; // return only String
      } else {
        return null;
      }
    } catch (e) {
      return null;
    }
  }


}









