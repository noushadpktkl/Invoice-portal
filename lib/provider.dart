import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:positron_invoice_portal/login_screen.dart';
import 'package:positron_invoice_portal/view/grouping/grouping_portal.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'invoice_list_screen.dart';
import 'invoice_model.dart';
import 'invoice_pdf.dart';


// Provider class for managing form state
class InvoiceFormProvider extends ChangeNotifier {

  //////////////////////////////////////////////////////////
 //================ login ===============================//

  final TextEditingController userPhoneController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  final FirebaseFirestore db = FirebaseFirestore.instance;


  Future<void> loginAdmin({
    required BuildContext context,
  }) async {
    String phoneNumber = userPhoneController.text.trim();
    String password = passwordController.text.trim();

    try {
      final querySnapshot = await FirebaseFirestore.instance
          .collection('ADMINS')
          .where('PHONE', isEqualTo: phoneNumber)
          .where('STATUS', isEqualTo: 'ACTIVE')
          .get();

      if (querySnapshot.docs.isEmpty) {
        // No account found
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("No active admin found with this phone number"),backgroundColor: Colors.red,),
        );
        return;
      }

      // Check password
      var adminData = querySnapshot.docs.first.data();
      if (adminData['PASSWORD'] == password) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Login successful!"),backgroundColor: Colors.green,),
        );

        await userAuthorized(phoneNumber, password, context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Incorrect password"),backgroundColor: Colors.red,),
        );
      }
    } catch (e) {
      print("Login error: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }
  }


  Future<void> userAuthorized(String phoneNumber, String password, BuildContext context) async {
    print(phoneNumber);
    print(password);
    print("pkjevnkejfbvkjfehoneNumber");

    try {
      final value = await FirebaseFirestore.instance
          .collection('ADMINS')
          .where('PHONE', isEqualTo: phoneNumber)
          .where('STATUS', isEqualTo: 'ACTIVE')
          .get();

      if (value.docs.isNotEmpty) {
        for (var elements in value.docs) {
          Map<String, dynamic> map = elements.data() as Map<String, dynamic>;
          String name = map['NAME'] ?? "";
          String phone = map['PHONE'] ?? "";
          String id = map['ID'] ?? "";


          final SharedPreferences pref = await SharedPreferences.getInstance();
          await pref.setString("phone", phone);
          await pref.setString("name", name);
          await pref.setString("id", id);
          fetchInitialInvoices();
          // fetchInvoices();
          fetchPlans();


          // Navigate to InvoiceListScreen
          Navigator.pushReplacement(
              context, MaterialPageRoute(builder: (_) => InvoiceListScreen()));
        }
      } else {
        Navigator.pushReplacement(
            context, MaterialPageRoute(builder: (_) => LoginScreen()));
      }

      userPhoneController.clear();
      passwordController.clear();
    } catch (e) {
      print("Error in superAdminUserAuthorized: $e");
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("Error: $e")));
    }
  }


  /////////////////////////////////////////////////////////////////
  ////////////////////////////////////////////////////////////////
  ////////////////////////////////////////////////////////////////
  ////////////////////////////////////////////////////////////////


 Future<void> userAuthorizedWithToken(String tokenId, BuildContext context,{String? fromPage}) async {

    print(tokenId);
    print("pkjevnkejfbvkjfehoneNumber");

    try {
      final value = await FirebaseFirestore.instance
          .collection('ADMINS')
          .where('ID', isEqualTo: tokenId)
          .get();

      if (value.docs.isNotEmpty) {
        for (var elements in value.docs) {
          Map<String, dynamic> map = elements.data();
          String name = map['NAME'] ?? "";
          String phone = map['PHONE'] ?? "";
          String id = map['ID'] ?? "";


          final SharedPreferences pref = await SharedPreferences.getInstance();
          await pref.setString("phone", phone);
          await pref.setString("name", name);
          await pref.setString("id", id);

          // Reset pagination before fetching
          resetPagination();
          await fetchInitialInvoices(); // Initial load
          // await fetchInvoicesAtPage(0); // Initial load
          await fetchPlans();

         if(fromPage=='invoice') {
           // Navigate to InvoiceListScreen
           Navigator.pushReplacement(
               context, MaterialPageRoute(builder: (_) => InvoiceListScreen()));
         }else if(fromPage=='grouping'){
           Navigator.pushReplacement(
               context, MaterialPageRoute(builder: (_) => GroupingPortal()));
         }else{
           Navigator.pushReplacement(
               context, MaterialPageRoute(builder: (_) => InvoiceListScreen()));
         }
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Admin not found")));
      }


    } catch (e) {
      print("Error in : $e");
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
    }
  }





  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController addressController = TextEditingController();
  final TextEditingController quantityController = TextEditingController();

  String? _selectedAppName;
  // String? _selectedPlan;
  Color? _selectedAppColor;
  int? _selectedPlanAmount;
  int? _selectPlanIndex;


  final List<AppModel> appList = [
    AppModel(
      appName: 'Pollster',
      appColor: Color(0xff016E57),
    ),
    AppModel(
      appName: 'Win Ward',
      appColor: Color(0xff23024E),
    ),
    AppModel(
      appName: 'Vote Pulse',
      appColor: Color(0xffE22938),
    ),
    AppModel(
      appName: 'Vote Mitra',
      appColor: Color(0xffF76F00),
    ),
  ];



  List<PlanModel> plansList = [];

  Future<void> fetchPlans() async {
    try {
      final querySnapshot = await db.collection('PLANS').get();

      if (querySnapshot.docs.isNotEmpty) {
        plansList.clear();

        for (var doc in querySnapshot.docs) {
          plansList.add(
            PlanModel.fromMap(doc.id, doc.data()),
          );
        }
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error fetching plans: $e');
    }
  }


  String? get selectedAppName => _selectedAppName;
  Color? get selectedAppColor => _selectedAppColor;

  // String? get selectedPlan => _selectedPlan;
  int? get selectedPlanIndex => _selectPlanIndex;


  AppModel? selectedApp;

  void setApp(AppModel app) {
    selectedApp = app;
    _selectedAppName = app.appName;
    _selectedAppColor = app.appColor;
    notifyListeners();
  }

  PlanModel? selectedPlan;

  void setPlan(PlanModel plan) {
    selectedPlan = plan;
    notifyListeners();
  }

  // void setPlan(String? name,int? amount,int? palnIndex ) {
  //   _selectedPlan = name;
  //   _selectedPlanAmount = amount;
  //   _selectPlanIndex=palnIndex;
  //   notifyListeners();
  // }



  bool isInvoiceGeneratingLoading = false;

  void setInvoiceGeneratingLoading(value) {
    isInvoiceGeneratingLoading = value;
    notifyListeners();
  }

  Future<void> generateInvoice({
    required BuildContext context,
    bool isEdit = false,
    InvoiceModel? existingInvoice, // Pass if editing
  }) async {
    final SharedPreferences pref = await SharedPreferences.getInstance();
    String? userId = pref.getString("id");
    String? userName = pref.getString("name");
    String? userPhone = pref.getString("phone");

    try {
      setInvoiceGeneratingLoading(true);

      final invoiceId = isEdit
          ? existingInvoice!.id
          : DateTime.now().millisecondsSinceEpoch.toString();


      int qty = int.tryParse(quantityController.text) ?? 0;
      double gst = (((selectedPlan!.planAmount ?? 0) * qty) * 18 / 100);
      double netAmount = (selectedPlan!.planAmount ?? 0) * qty;
      double totalAmount = netAmount + gst;



      final now = Timestamp.now();

      // Create invoice model
      final invoice = InvoiceModel(
        id: invoiceId,
        name: nameController.text.trim(),
        phone: phoneController.text.trim(),
        address: addressController.text.trim(),
        app: selectedApp?.appName ?? '',
        plan: selectedPlan!.planName ?? '',
        amount: selectedPlan!.planAmount ?? 0.0,
        gst: gst,
        totalAmount: totalAmount,
        addedBy: isEdit ? (existingInvoice!.addedBy ?? userId) : userId,
        addedByName: isEdit ? (existingInvoice!.addedByName ?? userName) : userName,
        addedByPhone: isEdit ? (existingInvoice!.addedByPhone ?? userPhone) : userPhone,
        addedTime: isEdit ? (existingInvoice!.addedTime ?? now) : now,
        editedBy: isEdit ? userId : null,
        editedByName: isEdit ? userName : null,
        editedByPhone: isEdit ? userPhone : null,
        editedTime: isEdit ? now : null,
        appColor:  selectedApp?.appColor,
        originalAmount:selectedPlan!.originalAmount,
        quantity: qty,
        netAmount: netAmount,
      );

      // Update local list
      if (!isEdit) {
        invoiceList.add(invoice);
      } else {
        final index = invoiceList.indexWhere((inv) => inv.id == invoiceId);
        if (index != -1) {
          invoiceList[index] = invoice;
        }
      }

      // Save to Firestore
      await db
          .collection('INVOICE_PORTAL')
          .doc(invoiceId)
          .set(invoice.toMap(), SetOptions(merge: true));

      // Generate PDF
      await InvoicePdfGenerator.generateAndSave(invoice);

      setInvoiceGeneratingLoading(false);
      clearForm();


    } catch (e) {
      setInvoiceGeneratingLoading(false);
      debugPrint('Error saving invoice: $e');
      rethrow;
    }
  }



  void clearForm() {
    nameController.clear();
    phoneController.clear();
    addressController.clear();
    quantityController.clear();
    _selectedAppName = null;
    selectedPlan = null;
    notifyListeners();
  }

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    addressController.dispose();
    quantityController.dispose();
    super.dispose();
  }



  void setControllers(InvoiceModel invoice) {
    nameController.text = invoice.name;
    phoneController.text = invoice.phone;
    addressController.text = invoice.address;
    quantityController.text = invoice.quantity.toString();

    print("righyfujd");
    selectedApp=appList.firstWhere((element) => element.appName==invoice.app);

    if (selectedApp != null) {
      _selectedAppName = selectedApp?.appName;
      _selectedAppColor = selectedApp?.appColor;
    }

    // Use firstWhereOrNull to safely return null if not found
    selectedPlan = plansList.firstWhereOrNull(
          (plan) => plan.planName == invoice.plan,
    );


    notifyListeners();
  }


  List<DocumentSnapshot> _invoiceDocs = [];
  List<InvoiceModel> invoiceList = [];
  bool isLoading = false;
  bool hasMore = true;
  DocumentSnapshot? lastDocument;


  DateTimeRange? _selectedDateRange;
  String? _selectedFilteredAppName;
  String? _selectedPlanFilter;

  DateTimeRange? get selectedDateRange => _selectedDateRange;
  String? get selectedAppNameFilter => _selectedFilteredAppName;
  String? get selectedPlanFilter => _selectedPlanFilter;


  String get formattedDateRange {
    if (_selectedDateRange == null) return 'Select Date Range';
    final start = _selectedDateRange!.start;
    final end = _selectedDateRange!.end;
    return '${DateFormat('dd MMM yyyy').format(start)} - ${DateFormat('dd MMM yyyy').format(end)}';
  }

  bool get hasActiveFilters {
    return _selectedDateRange != null ||
        _selectedFilteredAppName != null ||
        _selectedPlanFilter != null;

  }


  void setDateRange(DateTimeRange? range) {
    _selectedDateRange = range;
    notifyListeners();
  }

  void setAppNameFilter(String? value) {
    _selectedFilteredAppName = value;
    notifyListeners();
  }

  void setPlanFilter(String? name) {
    _selectedPlanFilter = name;
    notifyListeners();
  }



  void clearAllFilters() {
    _selectedDateRange = null;
    _selectedFilteredAppName = null;
    _selectedPlanFilter = null;
    notifyListeners();
    resetPagination();
    fetchInitialInvoices();
    // fetchInvoicesAtPage(0);
  }


  void applyFilters() {
    resetPagination();
    fetchInitialInvoices();
  }

  int currentPage = 0;
  int totalPages = 1;
  final int pageSize = 15;
  List<DocumentSnapshot> pageCursors = []; // 🔹 stores last doc of each page

  // 🔹 Pagination variables
  List<List<DocumentSnapshot>> invoicePages = [];
  int invoiceCurrentPageIndex = 0;
  DocumentSnapshot? invoiceLastDocument;
  int invoiceDocCount = 0;
  final int invoicePageSize = 25;

  bool isLoadingInvoices = false;

  Future<void> fetchInitialInvoices() async {
    if (isLoadingInvoices) return;
    isLoadingInvoices = true;
    notifyListeners();

    invoicePages.clear();
    invoiceCurrentPageIndex = 0;
    invoiceLastDocument = null;
    invoiceDocCount = 0;
    invoiceList.clear();

    try {
      Query baseQuery = FirebaseFirestore.instance
          .collection('INVOICE_PORTAL')
          .orderBy('ADDED_TIME', descending: true);

      // 🔹 Apply filters
      if (_selectedDateRange != null) {
        final startOfDay = DateTime(
          _selectedDateRange!.start.year,
          _selectedDateRange!.start.month,
          _selectedDateRange!.start.day,
        );
        final endOfDay = DateTime(
          _selectedDateRange!.end.year,
          _selectedDateRange!.end.month,
          _selectedDateRange!.end.day,
          23, 59, 59,
        );

        baseQuery = baseQuery
            .where('ADDED_TIME', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
            .where('ADDED_TIME', isLessThanOrEqualTo: Timestamp.fromDate(endOfDay));
      }

      if (_selectedFilteredAppName != null &&
          _selectedFilteredAppName!.isNotEmpty &&
          _selectedFilteredAppName != 'All Apps') {
        baseQuery = baseQuery.where('APP', isEqualTo: _selectedFilteredAppName);
      }

      if (_selectedPlanFilter != null && _selectedPlanFilter!.isNotEmpty) {
        baseQuery = baseQuery.where('PLAN', isEqualTo: _selectedPlanFilter);
      }

      // 🔹 Fetch total count once
      final countSnap = await baseQuery.count().get();
      invoiceDocCount = countSnap.count ?? 0;

      // 🔹 Initial fetch
      Query query = baseQuery.limit(invoicePageSize);
      final snapshot = await query.get();

      if (snapshot.docs.isNotEmpty) {
        invoicePages = [snapshot.docs];
        invoiceCurrentPageIndex = 0;
        invoiceLastDocument = snapshot.docs.last;
        processFetchedInvoices(snapshot.docs);
      } else {
        invoiceList.clear();
      }

      print("✅ Initial invoices loaded: ${invoiceList.length}");
    } catch (e, st) {
      print("❌ Error fetching initial invoices: $e");
      print(st);
    } finally {
      isLoadingInvoices = false;
      notifyListeners();
    }
  }
  Future<void> fetchNextInvoices() async {
    if (isLoadingInvoices || invoiceLastDocument == null) return;
    isLoadingInvoices = true;
    notifyListeners();

    try {
      Query baseQuery = FirebaseFirestore.instance
          .collection('INVOICE_PORTAL')
          .orderBy('ADDED_TIME', descending: true);

      // 🔹 Apply filters again
      if (_selectedDateRange != null) {
        final startOfDay = DateTime(
          _selectedDateRange!.start.year,
          _selectedDateRange!.start.month,
          _selectedDateRange!.start.day,
        );
        final endOfDay = DateTime(
          _selectedDateRange!.end.year,
          _selectedDateRange!.end.month,
          _selectedDateRange!.end.day,
          23, 59, 59,
        );

        baseQuery = baseQuery
            .where('ADDED_TIME', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
            .where('ADDED_TIME', isLessThanOrEqualTo: Timestamp.fromDate(endOfDay));
      }

      if (_selectedFilteredAppName != null &&
          _selectedFilteredAppName!.isNotEmpty &&
          _selectedFilteredAppName != 'All Apps') {
        baseQuery = baseQuery.where('APP', isEqualTo: _selectedFilteredAppName);
      }

      if (_selectedPlanFilter != null && _selectedPlanFilter!.isNotEmpty) {
        baseQuery = baseQuery.where('PLAN', isEqualTo: _selectedPlanFilter);
      }

      Query query = baseQuery.limit(invoicePageSize);

      if (invoiceLastDocument != null) {
        query = query.startAfterDocument(invoiceLastDocument!);
      }

      final snapshot = await query.get();

      if (snapshot.docs.isNotEmpty) {
        invoicePages.add(snapshot.docs);
        invoiceLastDocument = snapshot.docs.last;

        // 👇 ADD THIS
        invoiceCurrentPageIndex = invoicePages.length - 1;
        processFetchedInvoices(snapshot.docs);

        print("✅ Fetched next page: ${invoicePages.length}");
      } else {
        print("⚠️ No more invoices found");
      }
    } catch (e, st) {
      print("❌ Error fetching next invoices: $e");
      print(st);
    } finally {
      isLoadingInvoices = false;
      notifyListeners();
    }
  }
  void processFetchedInvoices(List<DocumentSnapshot> docs) {
    invoiceList.clear();
    int sl = invoiceCurrentPageIndex * invoicePageSize + 1;

    for (int i = 0; i < docs.length; i++) {
      DocumentSnapshot doc = docs[i];
      invoiceList.add(InvoiceModel.fromMap(doc.data() as Map<String, dynamic>));
    }

    notifyListeners();
  }
  Future<void> fetchInvoicesAtPage(int pageIndex) async {
    if (pageIndex < 0 || pageIndex >= (invoiceDocCount / invoicePageSize).ceil()) return;

    if (pageIndex < invoicePages.length) {
      invoiceCurrentPageIndex = pageIndex;
      processFetchedInvoices(invoicePages[pageIndex]);
      return;
    }

    await fetchNextInvoices();
  }


/*  Future<void> fetchInvoices({int page = 0}) async {
    if (isLoading) return;

    isLoading = true;
    notifyListeners();

    try {
      Query query = FirebaseFirestore.instance
          .collection('INVOICE_PORTAL')
          .orderBy('ADDED_TIME', descending: true);

      // Apply filters
      if (_selectedDateRange != null) {
        final startOfDay = DateTime(
          _selectedDateRange!.start.year,
          _selectedDateRange!.start.month,
          _selectedDateRange!.start.day,
        );
        final endOfDay = DateTime(
          _selectedDateRange!.end.year,
          _selectedDateRange!.end.month,
          _selectedDateRange!.end.day,
          23, 59, 59,
        );

        query = query
            .where('ADDED_TIME', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
            .where('ADDED_TIME', isLessThanOrEqualTo: Timestamp.fromDate(endOfDay));
      }

      if (_selectedFilteredAppName != null &&
          _selectedFilteredAppName!.isNotEmpty &&
          _selectedFilteredAppName != 'All Apps') {
        query = query.where('APP', isEqualTo: _selectedFilteredAppName);
      }

      if (_selectedPlanFilter != null && _selectedPlanFilter!.isNotEmpty) {
        query = query.where('PLAN', isEqualTo: _selectedPlanFilter);
      }

      // Pagination
      query = query.limit(pageSize);
      if (page > 0 && lastDocuments.containsKey(page - 1)) {
        query = query.startAfterDocument(lastDocuments[page - 1]!);
      }

      final snapshot = await query.get();

      // Convert to models
      invoiceList = snapshot.docs
          .map((doc) => InvoiceModel.fromMap(doc.data() as Map<String, dynamic>))
          .toList();

      // Store last document
      if (snapshot.docs.isNotEmpty) {
        lastDocuments[page] = snapshot.docs.last;
      }

      // Update page index
      currentPage = page;

      // 🔹 Get total count only once (for pagination buttons)
      if (totalInvoices == 0) {
        final countSnap = await FirebaseFirestore.instance
            .collection('INVOICE_PORTAL')
            .count()
            .get();
        totalInvoices = countSnap.count ?? 0;
      }

      print("✅ Loaded page: ${page + 1}");
      print("Invoices fetched: ${invoiceList.length}");
      print("Total invoices: $totalInvoices");
    } catch (e) {
      debugPrint("Error fetching invoices: $e");
    }

    isLoading = false;
    notifyListeners();
  }*/

  // Future<void> fetchInvoices({int page = 0}) async {
  //   if (isLoading) return;
  //
  //   isLoading = true;
  //   notifyListeners();
  //
  //   Query query = FirebaseFirestore.instance
  //       .collection('INVOICE_PORTAL')
  //       .orderBy('ADDED_TIME', descending: true);
  //
  //   // Apply filters
  //   if (_selectedDateRange != null) {
  //     final startOfDay = DateTime(_selectedDateRange!.start.year,
  //         _selectedDateRange!.start.month, _selectedDateRange!.start.day);
  //     final endOfDay = DateTime(_selectedDateRange!.end.year,
  //         _selectedDateRange!.end.month, _selectedDateRange!.end.day, 23, 59, 59);
  //     query = query
  //         .where('ADDED_TIME', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
  //         .where('ADDED_TIME', isLessThanOrEqualTo: Timestamp.fromDate(endOfDay));
  //   }
  //
  //   if (_selectedFilteredAppName != null &&
  //       _selectedFilteredAppName!.isNotEmpty &&
  //       _selectedFilteredAppName != 'All Apps') {
  //     query = query.where('APP', isEqualTo: _selectedFilteredAppName);
  //   }
  //
  //   if (_selectedPlanFilter != null && _selectedPlanFilter!.isNotEmpty) {
  //     query = query.where('PLAN', isEqualTo: _selectedPlanFilter);
  //   }
  //
  //   try {
  //     // ✅ Fetch all filtered docs
  //     final allSnapshot = await query.get();
  //
  //     // ✅ Total count
  //     totalInvoices = allSnapshot.docs.length;
  //
  //     // ✅ Slice the page
  //     final startIndex = page * pageSize;
  //     final endIndex = (startIndex + pageSize) > totalInvoices
  //         ? totalInvoices
  //         : (startIndex + pageSize);
  //
  //     final pageDocs = allSnapshot.docs.sublist(startIndex, endIndex);
  //
  //     // Map to model
  //     invoiceList = pageDocs.map((doc) {
  //       return InvoiceModel.fromMap(doc.data() as Map<String, dynamic>);
  //     }).toList();
  //
  //     currentPage = page;
  //   } catch (e) {
  //     debugPrint("Error fetching invoices: $e");
  //   }
  //
  //   isLoading = false;
  //   notifyListeners();
  // }


  // Future<void> fetchInvoices({bool loadMore = false}) async {
  //   if (isLoading) return;
  //
  //   // Reset pagination if not loading more (initial load)
  //   if (!loadMore) {
  //     _invoiceDocs.clear();
  //     invoiceList.clear();
  //     lastDocument = null;
  //     hasMore = true;
  //   }
  //
  //   // Check hasMore only for loadMore case
  //   if (loadMore && !hasMore) return;
  //
  //   isLoading = true;
  //   notifyListeners();
  //
  //   Query query = FirebaseFirestore.instance
  //       .collection('INVOICE_PORTAL')
  //       .orderBy('ADDED_TIME', descending: true);
  //
  //   // Apply date range filter
  //   if (_selectedDateRange != null) {
  //     final startOfDay = DateTime(
  //       _selectedDateRange!.start.year,
  //       _selectedDateRange!.start.month,
  //       _selectedDateRange!.start.day,
  //     );
  //     final endOfDay = DateTime(
  //       _selectedDateRange!.end.year,
  //       _selectedDateRange!.end.month,
  //       _selectedDateRange!.end.day,
  //       23,
  //       59,
  //       59,
  //     );
  //
  //     query = query
  //         .where('ADDED_TIME', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
  //         .where('ADDED_TIME', isLessThanOrEqualTo: Timestamp.fromDate(endOfDay));
  //   }
  //
  //   // Apply app name filter
  //   // if (_selectedFilteredAppName != null && _selectedFilteredAppName!.isNotEmpty) {
  //   //   query = query.where('APP', isEqualTo: _selectedFilteredAppName);
  //   // }
  //   if (_selectedFilteredAppName != null &&
  //       _selectedFilteredAppName!.isNotEmpty &&
  //       _selectedFilteredAppName != 'All Apps') {
  //     query = query.where('APP', isEqualTo: _selectedFilteredAppName);
  //   }
  //
  //   // Apply plan filter
  //   if (_selectedPlanFilter != null && _selectedPlanFilter!.isNotEmpty) {
  //     query = query.where('PLAN', isEqualTo: _selectedPlanFilter);
  //   }
  //
  //   // Apply limit AFTER all filters
  //   query = query.limit(pageSize);
  //
  //   // Apply pagination cursor
  //   if (lastDocument != null && loadMore) {
  //     query = query.startAfterDocument(lastDocument!);
  //   }
  //
  //   try {
  //     final snapshot = await query.get();
  //
  //     if (snapshot.docs.isNotEmpty) {
  //       lastDocument = snapshot.docs.last;
  //       _invoiceDocs.addAll(snapshot.docs);
  //
  //       invoiceList.addAll(snapshot.docs.map((doc) {
  //         return InvoiceModel.fromMap(doc.data() as Map<String, dynamic>);
  //       }).toList());
  //
  //       if (snapshot.docs.length < pageSize) {
  //         hasMore = false;
  //       }
  //     } else {
  //       hasMore = false;
  //     }
  //   } catch (e) {
  //     print("Error fetching invoices: $e");
  //     // Show error to user
  //     debugPrint("Firestore Error: $e");
  //   }
  //
  //   isLoading = false;
  //   notifyListeners();
  // }

  void resetPagination() {
    _invoiceDocs.clear();
    invoiceList.clear();
    lastDocument = null;
    hasMore = true;
    invoicePages.clear();
    invoiceCurrentPageIndex = 0;
    notifyListeners();
  }












}