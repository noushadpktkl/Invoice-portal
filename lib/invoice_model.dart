import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/cupertino.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class InvoiceModel {
  final String id;
  final String name;
  final String phone;
  final String address;
  final String? app;
  final String? plan;
  final double? amount;
  final double? totalAmount;
  final double? gst;
  final Timestamp? addedTime;
  final Timestamp? editedTime;
  final String? addedBy;
  final String? addedByName;
  final String? addedByPhone;
  final String? editedBy;
  final String? editedByName;
  final String? editedByPhone;
  final Color? appColor;
  final double? originalAmount;
  final int? quantity;
  final double? netAmount;

  InvoiceModel({
    required this.id,
    required this.name,
    required this.phone,
    required this.address,
    this.app,
    this.plan,
    this.amount,
    this.totalAmount,
    this.gst,
    this.addedTime,
    this.editedTime,
    this.addedBy,
    this.addedByName,
    this.addedByPhone,
    this.editedBy,
    this.editedByName,
    this.editedByPhone,
    this.appColor,
    this.originalAmount,
    this.quantity,
    this.netAmount,
  });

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
      'ADDED_BY_NAME': addedByName,
      'ADDED_BY_PHONE': addedByPhone,
      'EDITED_BY': editedBy,
      'EDITED_BY_NAME': editedByName,
      'EDITED_BY_PHONE': editedByPhone,
      // 🔹 Store color as an integer (for Firestore compatibility)
      'APP_COLOR': appColor != null ? appColor!.value : null,
      'ORIGINAL_AMOUNT': originalAmount,
      'QUANTITY': quantity,
      'NET_AMOUNT': netAmount,
    };
  }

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
      addedTime: map['ADDED_TIME'] is Timestamp ? map['ADDED_TIME'] : null,
      editedTime: map['EDITED_TIME'] is Timestamp ? map['EDITED_TIME'] : null,
      addedBy: map['ADDED_BY'],
      addedByName: map['ADDED_BY_NAME'],
      addedByPhone: map['ADDED_BY_PHONE'],
      editedBy: map['EDITED_BY'],
      editedByName: map['EDITED_BY_NAME'],
      editedByPhone: map['EDITED_BY_PHONE'],
      // 🔹 Convert color integer back to Color
      appColor: map['APP_COLOR'] != null ? Color(map['APP_COLOR']) : null,
      originalAmount: map['ORIGINAL_AMOUNT']??0,
      quantity: map['QUANTITY']??0,
      netAmount: map['NET_AMOUNT']??0,
    );
  }
}





////////////////////////////////////////////////////////////
//////////////////////////////////////////////////////////
///////////////////////////////////////////////////////////

class PlanModel {
  final String id;
  final double originalAmount;
  final double planAmount;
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
    // ✅ Safely extract plan features
    final Map<String, bool> features = {};
    if (map['PLAN_FEATURES'] != null && map['PLAN_FEATURES'] is Map) {
      (map['PLAN_FEATURES'] as Map).forEach((key, value) {
        features[key.toString()] = value == true;
      });
    }

    // ✅ Helper function to safely parse any numeric value to double
    double parseToDouble(dynamic value) {
      if (value is int) return value.toDouble();
      if (value is double) return value;
      if (value is String) return double.tryParse(value) ?? 0.0;
      return 0.0;
    }

    return PlanModel(
      id: id,
      originalAmount: parseToDouble(map['ORIGINAL_AMOUNT']),
      planAmount: parseToDouble(map['PLAN_AMOUNT']),
      planIndex: map['PLAN_INDEX'] is int
          ? map['PLAN_INDEX']
          : int.tryParse(map['PLAN_INDEX']?.toString() ?? '0') ?? 0,
      planOrder: map['PLAN_ORDER'] is int
          ? map['PLAN_ORDER']
          : int.tryParse(map['PLAN_ORDER']?.toString() ?? '0') ?? 0,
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