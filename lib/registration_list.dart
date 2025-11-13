import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:syncfusion_flutter_xlsio/xlsio.dart' as xls;
import 'dart:html' as html;

import 'PaymentGateway/PaymentProvider.dart';

class RegistrationListPage extends StatefulWidget {
  const RegistrationListPage({super.key});

  @override
  State<RegistrationListPage> createState() => _RegistrationListPageState();
}

class _RegistrationListPageState extends State<RegistrationListPage> {
  final ScrollController _scrollController = ScrollController();

  final int _limit = 50;
  DocumentSnapshot? _lastDoc;
  bool _isLoading = false;
  bool _hasMore = true;
  int _currentPage = 1;

  String? _selectedAlliance;
  DateTimeRange? _selectedDateRange;

  List<DocumentSnapshot> _docs = [];

  @override
  void initState() {
    super.initState();
    _fetchRegistrations(reset: true);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<bool> _onWillPop() async => false;

  Future<void> _fetchRegistrations({bool reset = false, bool nextPage = false}) async {
    if (_isLoading) return;

    setState(() => _isLoading = true);

    try {
      Query query = FirebaseFirestore.instance
          .collection('REGISTRATIONS')
          .orderBy('timestamp', descending: true)
          .limit(_limit);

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

      if (_lastDoc != null && !reset && nextPage) {
        query = query.startAfterDocument(_lastDoc!);
      }

      final snapshot = await query.get();

      if (reset) {
        _docs = [];
        _lastDoc = null;
        _hasMore = true;
        _currentPage = 1;
      }

      if (snapshot.docs.isNotEmpty) {
        _lastDoc = snapshot.docs.last;
        final List<DocumentSnapshot> newDocs = List<DocumentSnapshot>.from(snapshot.docs);

        if (nextPage) {
          _docs.addAll(newDocs);
          _currentPage++;
        } else {
          _docs = List<DocumentSnapshot>.from(newDocs);
        }

        _hasMore = snapshot.docs.length == _limit;
      } else {
        _hasMore = false;
      }
    } catch (e) {
      debugPrint("❌ Error fetching registrations: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error loading registrations: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }

    setState(() => _isLoading = false);
  }

  void _applyFilters() => _fetchRegistrations(reset: true);
// ... inside _RegistrationListPageState ...

  Future<void> _exportToExcel() async {
    try {
      if (_docs.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No data to export'),
            backgroundColor: Colors.orange,
          ),
        );
        return;
      }

      final workbook = xls.Workbook();
      final sheet = workbook.worksheets[0];

      final headers = [
        'SL No',
        'Name',
        'Mobile',
        'Panchayath',
        'District',
        'Alliance',
        'Registered On'
      ];

      // Header Styling
      for (int i = 0; i < headers.length; i++) {
        final cell = sheet.getRangeByIndex(1, i + 1);
        cell.setText(headers[i]);
        cell.cellStyle.backColor = '#00796B';
        cell.cellStyle.fontColor = '#FFFFFF';
        cell.cellStyle.bold = true;
        cell.columnWidth = 18;
      }

      // Data Population
      for (int i = 0; i < _docs.length; i++) {
        final data = _docs[i].data() as Map<String, dynamic>;
        final timestamp = data['timestamp'] as Timestamp?;
        final date = timestamp?.toDate() ?? DateTime.now();
        final formattedDate = DateFormat('dd/MM/yyyy hh:mm a').format(date);

        int row = i + 2;
        sheet.getRangeByIndex(row, 1).setText('${i + 1}');
        sheet.getRangeByIndex(row, 2).setText(data['name']?.toString() ?? '');
        sheet.getRangeByIndex(row, 3).setText(data['mobile']?.toString() ?? '');
        sheet.getRangeByIndex(row, 4).setText(data['panchayath']?.toString() ?? '');
        sheet.getRangeByIndex(row, 5).setText(data['district']?.toString() ?? '');
        sheet.getRangeByIndex(row, 6).setText(data['alliance']?.toString() ?? '');
        sheet.getRangeByIndex(row, 7).setText(formattedDate);

        if (i % 2 == 0) {
          for (int c = 1; c <= headers.length; c++) {
            sheet.getRangeByIndex(row, c).cellStyle.backColor = '#F5F5F5';
          }
        }
      }

      // THE FIX: Save to bytes and create a new Uint8List buffer
      final List<int> bytes = workbook.saveAsStream();

      // workbook.dispose();

      // Create a completely new Uint8List buffer from the bytes
      final buffer = Uint8List.fromList(bytes);

      final fileName = 'Registrations_${DateFormat('ddMMyyyy_HHmmss').format(DateTime.now())}.xlsx';

      // Create blob with proper binary type - wrap buffer in another list
      final blob = html.Blob(
        [buffer.buffer],  // Use .buffer property for ArrayBuffer
        'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
      );

      // File Download
      final url = html.Url.createObjectUrlFromBlob(blob);
      final anchor = html.AnchorElement(href: url)
        ..setAttribute('download', fileName)
        ..click();
      html.Url.revokeObjectUrl(url);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Excel downloaded successfully! (${_docs.length} records)'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e, stackTrace) {
      debugPrint('❌ Excel Export Error: $e');
      debugPrint('Stack trace: $stackTrace');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error exporting data: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Widget _buildFilterDropdowns() {
    return Row(
      children: [
        Container(
          width: 150,
          height: 40,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _selectedAlliance,
              isExpanded: true,
              hint: const Text('Alliance', style: TextStyle(fontSize: 14)),
              items: ["UDF", "LDF", "NDA", "INDEPENDENT", ""]
                  .map((e) => DropdownMenuItem(
                value: e.isEmpty ? null : e,
                child: Text(
                  e.isEmpty ? 'All Alliance' : e,
                  style: const TextStyle(fontSize: 14),
                ),
              ))
                  .toList(),
              onChanged: (value) {
                setState(() => _selectedAlliance = value);
                _applyFilters();
              },
            ),
          ),
        ),
        const SizedBox(width: 12),
        Container(
          height: 40,
          child: ElevatedButton.icon(
            icon: const Icon(Icons.date_range, size: 18),
            label: Text(
              _selectedDateRange == null
                  ? "Date Range"
                  : "${DateFormat('dd/MM/yy').format(_selectedDateRange!.start)}-${DateFormat('dd/MM/yy').format(_selectedDateRange!.end)}",
              style: const TextStyle(fontSize: 14),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.teal.shade50,
              foregroundColor: Colors.teal.shade800,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
                side: BorderSide(color: Colors.teal.shade300),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            ),
            onPressed: () async {
              final range = await showDateRangePicker(
                context: context,
                firstDate: DateTime(2020),
                lastDate: DateTime.now(),
                initialDateRange: _selectedDateRange ??
                    DateTimeRange(
                      start: DateTime.now().subtract(const Duration(days: 7)),
                      end: DateTime.now(),
                    ),
              );
              if (range != null) {
                setState(() => _selectedDateRange = range);
                _applyFilters();
              }
            },
          ),
        ),
        const SizedBox(width: 12),
        Container(
          height: 40,
          child: ElevatedButton.icon(
            icon: const Icon(Icons.refresh, size: 18),
            label: const Text("Reset", style: TextStyle(fontSize: 14)),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.grey.shade200,
              foregroundColor: Colors.grey.shade800,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            ),
            onPressed: () {
              setState(() {
                _selectedAlliance = null;
                _selectedDateRange = null;
              });
              _fetchRegistrations(reset: true);
            },
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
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
          actions: [
            _buildFilterDropdowns(),
            const SizedBox(width: 12),
            Container(
              height: 40,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.download, size: 18),
                label: const Text("Excel", style: TextStyle(fontSize: 14)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green.shade600,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                ),
                onPressed: _exportToExcel,
              ),
            ),
            const SizedBox(width: 16),
          ],
        ),
        body: Stack(
          children: [
            Center(
              child: Container(
                width: isWide ? size.width * 0.9 : size.width,
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Expanded(
                      child: _isLoading && _docs.isEmpty
                          ? const Center(child: CircularProgressIndicator())
                          : _buildDataTable(isWide),
                    ),
                  ],
                ),
              ),
            ),
            _buildPaginationControls(),
          ],
        ),
      ),
    );
  }

  Widget _buildPaginationControls() {
    return Positioned(
      bottom: 20,
      right: 20,
      child: Card(
        elevation: 8,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 2))],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Page $_currentPage',
                  style: GoogleFonts.inter(
                    fontWeight: FontWeight.w600,
                    color: Colors.teal.shade800,
                  )),
              const SizedBox(width: 16),
              ElevatedButton(
                onPressed: _currentPage > 1 ? () => _fetchRegistrations(reset: true) : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.grey.shade300,
                  foregroundColor: Colors.grey.shade700,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                ),
                child: const Text('Prev'),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: _hasMore && !_isLoading ? () => _fetchRegistrations(nextPage: true) : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.teal.shade600,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                ),
                child: _isLoading
                    ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                )
                    : const Text('Next'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDataTable(bool isWide) {
    if (_docs.isEmpty) {
      return Center(
        child: Text("No registrations found.",
            style: GoogleFonts.inter(fontSize: 16, color: Colors.grey.shade600)),
      );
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
        final tableMinWidth = screenWidth < 650 ? 750.0 : constraints.maxWidth;

        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [BoxShadow(color: Colors.grey.shade300, blurRadius: 5, spreadRadius: 1)],
          ),
          child: Column(
            children: [
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.teal.shade700,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(12),
                    topRight: Radius.circular(12),
                  ),
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minWidth: tableMinWidth),
                  child: DataTable(
                    headingRowHeight: 52,
                    columnSpacing: 22,
                    horizontalMargin: 14,
                    headingTextStyle: GoogleFonts.poppins(
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      fontSize: 14.5,
                    ),
                    columns: columns
                        .map((c) => DataColumn(
                        label: Align(alignment: Alignment.centerLeft, child: Text(c))))
                        .toList(),
                    rows: const [],
                  ),
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: SingleChildScrollView(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minWidth: tableMinWidth),
                      child: DataTable(
                        dataRowMinHeight: 48,
                        dataRowMaxHeight: 52,
                        headingRowHeight: 0,
                        columnSpacing: 22,
                        horizontalMargin: 14,
                        columns:
                        columns.map((c) => const DataColumn(label: Text(''))).toList(),
                        rows: List.generate(_docs.length, (index) {
                          final data = _docs[index].data() as Map<String, dynamic>;
                          final date =
                              (data['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now();
                          final formatted =
                          DateFormat('dd/MM/yyyy  hh:mm a').format(date);
                          return DataRow(
                            color: WidgetStateProperty.resolveWith<Color?>(
                                    (states) => index % 2 == 0 ? Colors.grey.shade50 : null),
                            cells: [
                              DataCell(Text("${index + 1}")),
                              DataCell(Text(data['name'] ?? '')),
                              DataCell(Text(data['mobile'] ?? '')),
                              DataCell(Text(data['panchayath'] ?? '')),
                              DataCell(Text(data['district'] ?? '')),
                              DataCell(Text(
                                data['alliance'] ?? '',
                                style: TextStyle(
                                    color: Colors.teal.shade700,
                                    fontWeight: FontWeight.w600),
                              )),
                              DataCell(Text(formatted)),
                            ],
                          );
                        }),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
