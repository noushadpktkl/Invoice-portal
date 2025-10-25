import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/cupertino.dart';

class InvoiceModel {
  final String id;
  final String name;
  final String phone;
  final String address;
  final String? app;
  final String? plan;
  final int? amount;
  final int? totalAmount;
  final int? gst;
  final Timestamp? addedTime;
  final Timestamp? editedTime;
  final String? addedBy;
  final String? editedBy;


  InvoiceModel({
    required this.id,
    required this.name,
    required this.phone,
    required this.address,
    this.app,
    this.plan,
    required this.amount,
    required this.totalAmount,
    required this.gst,
    this.addedTime,
    this.editedTime,
    this.addedBy,
    this.editedBy,
  });

  // Convert InvoiceModel to Map
  Map<String, dynamic> toMap() {
    return {
      'ID': id,
      'NAME': name,
      'PHONE': phone,
      'ADDRESS': address,
      'APP': app,
      'PLAN': plan,
      'AMOUNT': amount,
      'TOTAL_AMOUNT': totalAmount,
      'GST': gst,
      'ADDED_TIME': addedTime ?? FieldValue.serverTimestamp(),
      'EDITED_TIME': editedTime ?? FieldValue.serverTimestamp(),
      'ADDED_BY': addedBy,
      'EDITED_BY': addedBy,
    };
  }

  // Convert Map to InvoiceModel
  factory InvoiceModel.fromMap(Map<String, dynamic> map) {
    return InvoiceModel(
      id: map['ID'] ?? '',
      name: map['NAME'] ?? '',
      phone: map['PHONE'] ?? '',
      address: map['ADDRESS'] ?? '',
      app: map['APP'],
      plan: map['PLAN'],
      amount: map['AMOUNT'] ?? 0,
      totalAmount: map['TOTAL_AMOUNT'] ?? 0,
      gst: map['GST'] ?? 0,
      addedTime: map['ADDED_TIME'],
      editedTime: map['EDITED_TIME'],
      addedBy: map['ADDED_BY']??'',
      editedBy: map['EDITED_BY']??'',
    );
  }
}




////////////////////////////////////////////////////////////
//////////////////////////////////////////////////////////
///////////////////////////////////////////////////////////

class PlanModel {
  final String id;
  final int originalAmount;
  final int planAmount;
  final int planIndex;
  final int planOrder;
  final String planName;
  final String status;
  final Map<String, bool> planFeatures;

  PlanModel({
    required this.id,
    required this.originalAmount,
    required this.planAmount,
    required this.planIndex,
    required this.planOrder,
    required this.planName,
    required this.status,
    required this.planFeatures,
  });

  factory PlanModel.fromMap(String id, Map<String, dynamic> map) {
    // Safely extract plan features
    final Map<String, bool> features = {};
    if (map['PLAN_FEATURES'] != null && map['PLAN_FEATURES'] is Map) {
      (map['PLAN_FEATURES'] as Map).forEach((key, value) {
        features[key.toString()] = value == true;
      });
    }

    return PlanModel(
      id: id,
      originalAmount: map['ORIGINAL_AMOUNT'] is int
          ? map['ORIGINAL_AMOUNT']
          : int.tryParse(map['ORIGINAL_AMOUNT']?.toString() ?? '0') ?? 0,
      planAmount: map['PLAN_AMOUNT'] is int
          ? map['PLAN_AMOUNT']
          : int.tryParse(map['PLAN_AMOUNT']?.toString() ?? '0') ?? 0,
      planIndex: map['PLAN_INDEX'] ?? 0,
      planOrder: map['PLAN_ORDER'] ?? 0,
      planName: map['PLAN_NAME']?.toString() ?? '',
      status: map['STATUS']?.toString() ?? 'ACTIVE',
      planFeatures: features,
    );
  }
}


//////////////////////////////////////////////////////////////////
////////////////////////////////////////////////////////////////
///////////////////////////////////////////////////////////////

class AppModel {
  final String appName;
  final Color appColor;

  const AppModel({
    required this.appName,
    required this.appColor,
  });
}