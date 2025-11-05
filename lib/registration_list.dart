import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import 'PaymentGateway/PaymentProvider.dart';
import 'panchayath_searching.dart';

class RegistrationListPage extends StatefulWidget {
  const RegistrationListPage({super.key});

  @override
  State<RegistrationListPage> createState() => _RegistrationListPageState();
}

class _RegistrationListPageState extends State<RegistrationListPage> {
  final ScrollController _scrollController = ScrollController();

  // Pagination variables
  final int _limit = 15;
  DocumentSnapshot? _lastDoc;
  bool _isLoading = false;
  bool _hasMore = true;
  List<DocumentSnapshot> _docs = [];

  // Filters
  String? _selectedAlliance;
  DateTimeRange? _selectedDateRange;

  @override
  void initState() {
    super.initState();
    _fetchRegistrations(reset: true);
    _scrollController.addListener(_scrollListener);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  // Lock back button
  Future<bool> _onWillPop() async => false;

  void _scrollListener() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200 &&
        !_isLoading &&
        _hasMore) {
      _fetchRegistrations();
    }
  }

  Future<void> _fetchRegistrations({bool reset = false}) async {
    if (_isLoading) return;
    setState(() => _isLoading = true);

    try {
      Query query = FirebaseFirestore.instance
          .collection('REGISTRATIONS')
          .orderBy('timestamp', descending: true)
          .limit(_limit);

      // Apply filters
      if (_selectedAlliance != null && _selectedAlliance!.isNotEmpty) {
        query = query.where('alliance', isEqualTo: _selectedAlliance);
      }

      final provider = context.read<PaymentProvider>();
      if (provider.panchayathController.text.trim().isNotEmpty) {
        query = query.where('panchayath',
            isEqualTo: provider.panchayathController.text.trim().toLowerCase());
      }

      if (_selectedDateRange != null) {
        final start = DateTime(
          _selectedDateRange!.start.year,
          _selectedDateRange!.start.month,
          _selectedDateRange!.start.day,
          0, 0, 0,
        );

        final end = DateTime(
          _selectedDateRange!.end.year,
          _selectedDateRange!.end.month,
          _selectedDateRange!.end.day,
          23, 59, 59, 999,
        );

        query = query
            .where('timestamp', isGreaterThanOrEqualTo: start)
            .where('timestamp', isLessThanOrEqualTo: end);
      }


      if (_lastDoc != null && !reset) {
        query = query.startAfterDocument(_lastDoc!);
      }

      final snapshot = await query.get();
      if (reset) {
        _docs.clear();
        _lastDoc = null;
        _hasMore = true;
      }

      if (snapshot.docs.isNotEmpty) {
        _lastDoc = snapshot.docs.last;
        _docs.addAll(snapshot.docs);
      } else {
        _hasMore = false;
      }
    } catch (e) {
      debugPrint("❌ Error fetching registrations: $e");
    }

    setState(() => _isLoading = false);
  }

  void _applyFilters() => _fetchRegistrations(reset: true);

  @override
  Widget build(BuildContext context) {
    final provider = context.read<PaymentProvider>();
    final size = MediaQuery.of(context).size;
    final isWide = size.width > 700;

    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        backgroundColor: Colors.grey.shade100,
        appBar: AppBar(
          automaticallyImplyLeading: false,
          title: const Text("Registration List"),
          backgroundColor: Colors.teal,
          centerTitle: true,
        ),
        body: Center(
          child: Container(
            width: isWide ? size.width * 0.9 : size.width,
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _buildFilterBar(provider, isWide),
                const SizedBox(height: 10),
                Expanded(
                  child: _isLoading && _docs.isEmpty
                      ? const Center(child: CircularProgressIndicator())
                      : _buildDataTable(isWide),
                ),
                if (_isLoading && _docs.isNotEmpty)
                  const Padding(
                    padding: EdgeInsets.all(16),
                    child: CircularProgressIndicator(),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFilterBar(PaymentProvider provider, bool isWide) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: isWide
            ? Row(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // 🗳 Alliance Dropdown
            SizedBox(
              width: 200,
              child: DropdownButtonFormField<String>(
                value: _selectedAlliance,
                decoration: InputDecoration(
                  labelText: "Alliance",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  contentPadding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                ),
                items: ["UDF", "LDF", "NDA", "INDEPENDENT"]
                    .map((e) =>
                    DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: (v) {
                  setState(() => _selectedAlliance = v);
                  _applyFilters();
                },
              ),
            ),
            const SizedBox(width: 16),

            // 📅 Multi-date range selector
            SizedBox(
              width: 240,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.date_range),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.teal.shade700,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  padding: const EdgeInsets.symmetric(
                      vertical: 14, horizontal: 12),
                ),
                onPressed: () async {
                  final range = await showDateRangePicker(
                    context: context,
                    firstDate: DateTime(2020),
                    lastDate: DateTime.now(),
                    initialDateRange: _selectedDateRange ??
                        DateTimeRange(
                          start: DateTime.now()
                              .subtract(const Duration(days: 7)),
                          end: DateTime.now(),
                        ),
                  );
                  if (range != null) {
                    setState(() => _selectedDateRange = range);
                    _applyFilters();
                  }
                },
                label: Text(
                  _selectedDateRange == null
                      ? "Select Date Range"
                      : "${DateFormat('dd/MM/yyyy').format(_selectedDateRange!.start)} - ${DateFormat('dd/MM/yyyy').format(_selectedDateRange!.end)}",
                  style: GoogleFonts.inter(color: Colors.white),
                ),
              ),
            ),

            const SizedBox(width: 16),

            // 🔄 Reset Button
            ElevatedButton.icon(
              icon: const Icon(Icons.refresh, color: Colors.white),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.grey.shade700,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                padding: const EdgeInsets.symmetric(
                    vertical: 14, horizontal: 20),
              ),
              onPressed: () {
                setState(() {
                  _selectedAlliance = null;
                  _selectedDateRange = null;
                  _hasMore = true;
                  _lastDoc = null;
                });
                _fetchRegistrations(reset: true);
              },
              label: const Text("Reset",
                  style: TextStyle(color: Colors.white, fontSize: 15)),
            ),
          ],
        )
            : Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 📱 Alliance + Reset Row (side by side)
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _selectedAlliance,
                    decoration: InputDecoration(
                      labelText: "Alliance",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                    ),
                    items: ["UDF", "LDF", "NDA", "INDEPENDENT"]
                        .map((e) =>
                        DropdownMenuItem(value: e, child: Text(e)))
                        .toList(),
                    onChanged: (v) {
                      setState(() => _selectedAlliance = v);
                      _applyFilters();
                    },
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton.icon(
                  icon: const Icon(Icons.refresh, color: Colors.white),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.grey.shade700,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    padding: const EdgeInsets.symmetric(
                        vertical: 14, horizontal: 14),
                  ),
                  onPressed: () {
                    setState(() {
                      _selectedAlliance = null;
                      _selectedDateRange = null;
                      _hasMore = true;
                      _lastDoc = null;
                    });
                    _fetchRegistrations(reset: true);
                  },
                  label: const Text("Reset",
                      style:
                      TextStyle(color: Colors.white, fontSize: 15)),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // 📱 Date Range Picker below
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.date_range),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.teal.shade700,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  padding: const EdgeInsets.symmetric(
                      vertical: 14, horizontal: 12),
                ),
                onPressed: () async {
                  final range = await showDateRangePicker(
                    context: context,
                    firstDate: DateTime(2020),
                    lastDate: DateTime.now(),
                    initialDateRange: _selectedDateRange ??
                        DateTimeRange(
                          start: DateTime.now()
                              .subtract(const Duration(days: 7)),
                          end: DateTime.now(),
                        ),
                  );
                  if (range != null) {
                    setState(() => _selectedDateRange = range);
                    _applyFilters();
                  }
                },
                label: Text(
                  _selectedDateRange == null
                      ? "Select Date Range"
                      : "${DateFormat('dd/MM/yyyy').format(_selectedDateRange!.start)} - ${DateFormat('dd/MM/yyyy').format(_selectedDateRange!.end)}",
                  style: GoogleFonts.inter(color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }


  Widget _buildDataTable(bool isWide) {
    if (_docs.isEmpty) {
      return const Center(child: Text("No registrations found."));
    }

    final columns = [
      "SN",
      "Name",
      "Mobile",
      "Panchayath",
      "District",
      "Alliance",
      "Registered On"
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final screenWidth = MediaQuery.of(context).size.width;

        // If small screen, set a min scrollable width
        final tableMinWidth = screenWidth < 650 ? 750.0 : constraints.maxWidth;

        return Container(
          width: double.infinity,
          margin: const EdgeInsets.only(top: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(color: Colors.grey.shade300, blurRadius: 5, spreadRadius: 1)
            ],
          ),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            child: ConstrainedBox(
              constraints: BoxConstraints(minWidth: tableMinWidth),
              child: DataTable(
                dataRowMinHeight: 48,
                dataRowMaxHeight: 52,
                columnSpacing: 22,
                horizontalMargin: 14,
                border: TableBorder.all(color: Colors.grey.shade300),
                headingRowColor: WidgetStateProperty.all(Colors.teal.shade700),
                headingTextStyle: GoogleFonts.poppins(
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  fontSize: 14.5,
                ),
                dataTextStyle:
                GoogleFonts.inter(fontSize: 13.5, color: Colors.black87),

                // ✅ Left align columns
                columns: columns
                    .map(
                      (c) => DataColumn(
                    label: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(c),
                    ),
                  ),
                )
                    .toList(),

                // ✅ Add SN and align cells
                rows: List<DataRow>.generate(_docs.length, (index) {
                  final data = _docs[index].data() as Map<String, dynamic>;
                  final date = (data['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now();
                  final formatted = DateFormat('dd/MM/yyyy  hh:mm a').format(date);

                  return DataRow(
                    cells: [
                      DataCell(Align(
                          alignment: Alignment.centerLeft,
                          child: Text("${index + 1}"))), // SN Column
                      DataCell(Align(
                          alignment: Alignment.centerLeft,
                          child: Text(data['name'] ?? ''))),
                      DataCell(Align(
                          alignment: Alignment.centerLeft,
                          child: Text(data['mobile'] ?? ''))),
                      DataCell(Align(
                          alignment: Alignment.centerLeft,
                          child: Text(data['panchayath'] ?? ''))),
                      DataCell(Align(
                          alignment: Alignment.centerLeft,
                          child: Text(data['district'] ?? ''))),
                      DataCell(Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            data['alliance'] ?? '',
                            style: TextStyle(
                                color: Colors.teal.shade700,
                                fontWeight: FontWeight.w600),
                          ))),
                      DataCell(Align(
                          alignment: Alignment.centerLeft,
                          child: Text(formatted))),
                    ],
                  );
                }),
              ),
            ),
          ),
        );
      },
    );
  }



}
