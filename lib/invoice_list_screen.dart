import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:positron_invoice_portal/add_invoice_screen.dart';
import 'package:positron_invoice_portal/invoice_model.dart';
import 'package:positron_invoice_portal/provider.dart';
import 'package:printing/printing.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'calender.dart';
import 'dropDown_widget.dart';
import 'invoice_pdf.dart';

class InvoiceListScreen extends StatelessWidget {
  const InvoiceListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<InvoiceFormProvider>(context);
    var width = MediaQuery
        .of(context)
        .size
        .width;

    return Scaffold(
      endDrawer: buildFilterDrawer(context),
      onEndDrawerChanged: (isOpened) {
        if (isOpened) return;
        //  adminSuperAdminProvider.clearFormControllers();
      },

      backgroundColor: Colors.grey[50],
      body: Column(
        children: [
          Container(
            height: 80,
            width: width,
            margin: const EdgeInsets.all(20),
            padding: const EdgeInsets.symmetric(horizontal: 20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.15),
                  blurRadius: 5,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: LayoutBuilder(
                builder: (context, constraints) {
                  final isMobile = constraints.maxWidth < 700;
                  final isTablet = constraints.maxWidth < 1000;

                  return isTablet ?

                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Title
                      Text(
                        'Invoices',
                        style: GoogleFonts.poppins(
                          fontSize: 20,
                          fontWeight: FontWeight.w500,
                          color: Colors.black87,
                        ),
                      ),


                      Row(
                        children: [

                          InkWell(
                            onTap: provider.clearAllFilters,
                            borderRadius: BorderRadius.circular(8),
                            // optional: adds ripple effect nicely
                            child: Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Icon(
                                Icons.restart_alt_sharp,
                                size: 24,
                                color: Colors
                                    .black87, // optional: show disabled color
                              ),
                            ),
                          ),

                          InkWell(
                            onTap: () {
                              Scaffold.of(context).openEndDrawer();
                            },
                            borderRadius: BorderRadius.circular(8),
                            child: Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Icon(
                                Icons.filter_alt_outlined,
                                size: 22,
                                color: Colors.black87,
                              ),
                            ),
                          ),

                          SizedBox(width: width * 0.02),

                          // Add Invoice Button
                          TextButton(
                            onPressed: () {
                              provider.clearForm();
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      AddInvoiceForm(isEditing: false),
                                ),
                              );
                            },

                            style: TextButton.styleFrom(
                              backgroundColor: Colors.yellow,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 20),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.add, size: 20, color: Colors.black87,),
                                Text(
                                  ' Add ',
                                  style: GoogleFonts.poppins(
                                    color: Colors.black,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      )

                      // Reset Button

                    ],
                  ) :

                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Title
                      Text(
                        'Invoices',
                        style: GoogleFonts.poppins(
                          fontSize: 20,
                          fontWeight: FontWeight.w500,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(width: 40),

                      Row(
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(top: 14),
                            child: CommonDropdownPopup(
                              width: 180,
                              buttonHeight: 50,
                              popUpTitle: false,
                              title: 'App Name',
                              items: [
                                'All Apps',
                                ...provider.appList
                                    .map((app) => app.appName)
                                    .toList(),
                              ],
                              onItemSelected: (value) {
                                if (value == 'All Apps') {
                                  provider.setAppNameFilter(
                                      null); // Clear filter
                                } else {
                                  final selectedApp = provider.appList
                                      .firstWhere(
                                        (app) => app.appName == value,
                                  );
                                  provider.setAppNameFilter(
                                      selectedApp.appName);
                                }
                                provider.applyFilters();
                              },
                              selectedValue: provider.selectedAppNameFilter ??
                                  'All Apps',
                              showCheckmark: true,
                              label: 'Select App',
                            ),
                          ),
                          const SizedBox(width: 16),

                          // Plan Dropdown
                          Padding(
                            padding: const EdgeInsets.only(top: 14),
                            child: CommonDropdownPopup(
                              width: 180,
                              buttonHeight: 50,
                              popUpTitle: false,
                              title: 'Plan',
                              items: [
                                'All Plans',
                                ...provider.plansList
                                    .map((p) => p.planName)
                                    .toList()
                              ],
                              onItemSelected: (value) {
                                provider.setPlanFilter(
                                    value == 'All Plans' ? null : value);
                                provider.applyFilters();
                              },
                              selectedValue: provider.selectedPlanFilter ??
                                  'All Plans',
                              showCheckmark: true,
                              label: 'Select Plan',
                            ),
                          ),
                          const SizedBox(width: 16),

                          // Date Range Picker
                          buildDateRangeDropdown(context, provider, 280),
                        ],
                      ),

                      // App Dropdown


                      Row(
                        children: [
                          TextButton(
                              onPressed: provider.clearAllFilters,

                              child: Icon(Icons.restart_alt_sharp, size: 30,
                                color: Colors.black87,)
                          ),
                          const SizedBox(width: 16),

                          // Add Invoice Button
                          TextButton(
                            onPressed: () {
                              provider.clearForm();
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      AddInvoiceForm(isEditing: false),
                                ),
                              );
                            },

                            style: TextButton.styleFrom(
                              backgroundColor: Colors.yellow,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 20, vertical: 20),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.add, size: 20, color: Colors.black87,),
                                Text(
                                  ' Add Invoice',
                                  style: GoogleFonts.poppins(
                                    color: Colors.black,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      )

                      // Reset Button

                    ],
                  );
                }
            ),
          ),

          // 🔹 Divider under AppBar container
          Container(height: 1, color: Colors.grey[200]),
          Expanded(
            child: Consumer<InvoiceFormProvider>(
              builder: (context, invoiceProvider, child) {
                if (invoiceProvider.invoiceList.isEmpty && invoiceProvider.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (invoiceProvider.invoiceList.isEmpty && !invoiceProvider.isLoading) {
                  return Center(
                    child: Text(
                      'No invoices found',
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        color: Colors.grey[600],
                      ),
                    ),
                  );
                }

                return NotificationListener<ScrollNotification>(
                  onNotification: (scrollInfo) {
                    if (!invoiceProvider.isLoading &&
                        invoiceProvider.hasMore &&
                        scrollInfo.metrics.pixels >=
                            scrollInfo.metrics.maxScrollExtent - 200) {
                      invoiceProvider.fetchInvoices(loadMore: true);
                    }
                    return false;
                  },
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                        // bool isWide = constraints.maxWidth > 600;

                      // if (isWide) {
                      //   // 🖥 Grid for Web/Desktop
                      //   return GridView.builder(
                      //     padding: const EdgeInsets.all(20),
                      //     gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      //       crossAxisCount: constraints.maxWidth > 1200 ? 2 : 1,
                      //       mainAxisSpacing: 16,
                      //       crossAxisSpacing: 16,
                      //       mainAxisExtent: 300,
                      //     ),
                      //     itemCount: invoiceProvider.invoiceList.length +
                      //         (invoiceProvider.hasMore ? 1 : 0),
                      //     itemBuilder: (context, index) {
                      //       if (index < invoiceProvider.invoiceList.length) {
                      //         final invoice = invoiceProvider.invoiceList[index];
                      //         return _buildInvoiceCard(invoice, context);
                      //       } else {
                      //         return const Center(
                      //           child: Padding(
                      //             padding: EdgeInsets.all(16),
                      //             child: CircularProgressIndicator(),
                      //           ),
                      //         );
                      //       }
                      //     },
                      //   );
                      // } else {
                        // 📱 List for Mobile
                       return Padding(
                         padding: const EdgeInsets.only(left: 12.0,right: 12),
                         child: Column(
                            children: [
                              // Table Header
                              Container(
                                color: Colors.grey[200],
                                child: Table(
                                  border: TableBorder.all(color: Colors.grey),
                                  columnWidths: const {
                                    0: FlexColumnWidth(2),
                                    1: FlexColumnWidth(2.5),
                                    2: FlexColumnWidth(1.5),
                                    3: FlexColumnWidth(1.5),
                                    4: FlexColumnWidth(1.5),
                                    5: FlexColumnWidth(1.5),
                                    6: FlexColumnWidth(1.5),
                                    7: FlexColumnWidth(1.5),
                                    8: FlexColumnWidth(1),
                                    9: FlexColumnWidth(1),
                                  },
                                  children: [
                                    TableRow(
                                      decoration: BoxDecoration(color: Colors.grey[300]),
                                      children: const [
                                        _HeaderCell('Name'),
                                        _HeaderCell('Address'),
                                        _HeaderCell('Plan'),
                                        _HeaderCell('App Name'),
                                        _HeaderCell('Net Amount'),
                                        _HeaderCell('GST'),
                                        _HeaderCell('Total Amount'),
                                        _HeaderCell('Generated Date'),
                                        _HeaderCell(''),
                                        _HeaderCell(''),
                                      ],
                                    ),
                                  ],
                                ),
                              ),

                              // Table Rows
                              Expanded(
                                child: ListView.builder(
                                  itemCount: invoiceProvider.invoiceList.length +
                                      (invoiceProvider.hasMore ? 1 : 0),
                                  itemBuilder: (context, index) {
                                    if (index < invoiceProvider.invoiceList.length) {
                                      final invoice = invoiceProvider.invoiceList[index];
                                      final formattedDate = invoice.addedTime != null
                                          ? DateFormat('dd/MM/yyyy').format(invoice.addedTime!.toDate())
                                          : '--';

                                      return Table(
                                        border: TableBorder.all(color: Colors.grey.shade300),
                                        columnWidths: const {
                                          0: FlexColumnWidth(2),
                                          1: FlexColumnWidth(2.5),
                                          2: FlexColumnWidth(1.5),
                                          3: FlexColumnWidth(1.5),
                                          4: FlexColumnWidth(1.5),
                                          5: FlexColumnWidth(1.5),
                                          6: FlexColumnWidth(1.5),
                                          7: FlexColumnWidth(1.5),
                                          8: FlexColumnWidth(1),
                                          9: FlexColumnWidth(1),
                                        },
                                        children: [
                                          TableRow(
                                            decoration: BoxDecoration(
                                              color: index % 2 == 0
                                                  ? Colors.white
                                                  : Colors.grey[100],
                                            ),
                                            children: [
                                              _DataCell(invoice.name),
                                              _DataCell(invoice.address),
                                              _DataCell(invoice.plan.toString()),
                                              _DataCell(invoice.app.toString()),
                                              _DataCell(invoice.netAmount.toString()),
                                              _DataCell(invoice.gst.toString()),
                                              _DataCell(invoice.totalAmount.toString()),
                                              _DataCell(formattedDate),
                                              _ButtonCell(
                                                label: 'View',
                                                color: Colors.green,
                                                onTap: () async {
                                                  final pdfBytes =
                                                  await InvoicePdfGenerator.generateOnly(invoice);
                                                  await Printing.layoutPdf(
                                                      onLayout: (format) async => pdfBytes);
                                                },
                                              ),
                                              _ButtonCell(
                                                label: 'Edit',
                                                color: Colors.blue,
                                                onTap: () {
                                                  provider.setControllers(invoice);
                                                  Navigator.push(
                                                    context,
                                                    MaterialPageRoute(
                                                      builder: (_) =>
                                                          AddInvoiceForm(invoice: invoice, isEditing: true),
                                                    ),
                                                  );
                                                },
                                              ),
                                            ],
                                          ),
                                        ],
                                      );
                                    } else {
                                      return const Padding(
                                        padding: EdgeInsets.all(16),
                                        child: Center(child: CircularProgressIndicator()),
                                      );
                                    }
                                  },
                                ),
                              ),

                          ]),
                       );
                    },
                  ),
                );
              },
            ),
          ),

        ],
      ),
    );
  }

  Widget buildDateRangeDropdown(BuildContext context,
      InvoiceFormProvider provider, double? width) {
    return InkWell(
      onTap: () async {
        final result = await showDialog<DateTimeRange>(
          context: context,
          builder: (_) => const CustomDateRangeDialog(),
        );

        if (result != null) {
          provider.setDateRange(result);
          provider.applyFilters();
        }
      },
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: width ?? 280,
        height: 50,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Color(0xffCFCFCF)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                provider.formattedDateRange,
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: provider.selectedDateRange == null
                      ? Colors.grey[600]!
                      : Color(0xff333333),
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Icon(Icons.calendar_today, size: 18, color: Colors.grey[600]),
          ],
        ),
      ),
    );
  }


  Widget _buildInvoiceCard(InvoiceModel invoice, BuildContext context) {
    var outputDayNode = DateFormat('dd/MM/yyyy');
    String formattedDate = "--";
    if (invoice.addedTime != null) {
      formattedDate = outputDayNode.format(invoice.addedTime!.toDate());
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: invoice.appColor?.withOpacity(0.15) ?? Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
            color: invoice.appColor?.withOpacity(0.08) ?? Colors.grey[200]!),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.09),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 🔹 Customer Info
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  invoice.name,
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Row(
                children: [
                  InkWell(
                    onTap: () async {
                      final pdfBytes = await InvoicePdfGenerator.generateOnly(
                          invoice);
                      await Printing.layoutPdf(
                          onLayout: (format) async => pdfBytes);
                    },
                    child: Image.asset(
                        'assets/view.png', scale: 3.5, color: Colors.black87),
                  ),
                  const SizedBox(width: 16),
                  InkWell(
                    onTap: () {
                      final provider = Provider.of<InvoiceFormProvider>(
                          context, listen: false);
                      provider.setControllers(invoice);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              AddInvoiceForm(invoice: invoice, isEditing: true),
                        ),
                      );
                    },
                    child: Image.asset('assets/edit-2.png', scale: 4),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            invoice.address,
            style: GoogleFonts.poppins(fontSize: 13, color: Colors.grey[600]),
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            invoice.phone,
            style: TextStyle(fontSize: 13, color: Colors.grey[600]),
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 16),

          // 🔹 Plan & Amount Info
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildInfoItem('Plan', invoice.plan.toString(), null),
                    const SizedBox(height: 11),
                    _buildInfoItem(
                        'App Name', invoice.app.toString(), invoice.appColor),
                    const SizedBox(height: 11),
                    _buildInfoItem('Generated Date', formattedDate, null),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    _buildInfoItemNumber(
                        'Net Amount', invoice.netAmount.toString()),
                    const SizedBox(height: 11),
                    _buildInfoItemNumber('GST', invoice.gst.toString()),
                    const SizedBox(height: 11),
                    _buildInfoItemNumber(
                        'Total Amount', invoice.totalAmount.toString()),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoItem(String label, String value, Color? color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 13,
            color: Colors.grey[600],
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 15,
            color: color ?? Colors.black87,
            fontWeight: FontWeight.w600,
            overflow: TextOverflow.ellipsis,
          ),
          maxLines: 1,
        ),
      ],
    );
  }

  Widget _buildInfoItemNumber(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 13,
            color: Colors.grey[600],
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 15,
            color: Colors.black87,
            fontWeight: FontWeight.w600,
            overflow: TextOverflow.ellipsis,
          ),
          maxLines: 1,
        ),
      ],
    );
  }

  Widget buildFilterDrawer(BuildContext context) {
    final provider = Provider.of<InvoiceFormProvider>(context);
    final hasFilters = provider.hasActiveFilters;

    return Align(
      alignment: Alignment.centerRight,
      child: Container(
        width: 240,
        height: double.infinity,
        color: Colors.white,
        child: SingleChildScrollView(
          child: Column(
            children: [
              const SizedBox(width: 60),
              const SizedBox(height: 16),

              // App Dropdown
              CommonDropdownPopup(
                width: 200,
                buttonHeight: 50,
                popUpTitle: false,
                title: 'App Name',
                items: [
                  'All Apps',
                  ...provider.appList.map((app) => app.appName).toList()
                ],
                onItemSelected: (value) {
                  if (value == 'All Apps') {
                    provider.setAppNameFilter(null);
                  } else {
                    final selectedApp = provider.appList.firstWhere(
                          (app) => app.appName == value,
                    );
                    provider.setAppNameFilter(selectedApp.appName);
                    provider.applyFilters();
                  }
                },
                selectedValue: provider.selectedAppNameFilter ?? 'All Apps',
                showCheckmark: true,
                label: 'Select App',
              ),
              const SizedBox(height: 16),

              // Plan Dropdown
              CommonDropdownPopup(
                width: 200,
                buttonHeight: 50,

                popUpTitle: false,
                title: 'Plan',
                items: [
                  'All Plans',
                  ...provider.plansList.map((p) => p.planName).toList()
                ],
                onItemSelected: (value) {
                  provider.setPlanFilter(value == 'All Plans' ? null : value);
                  provider.applyFilters();
                },
                selectedValue: provider.selectedPlanFilter ?? 'All Plans',
                showCheckmark: true,
                label: 'Select Plan',
              ),
              const SizedBox(height: 16),

              // Date Range Picker
              buildDateRangeDropdown(context, provider, 200),


            ],
          ),
        ),
      ),
    );
  }

}

class _HeaderCell extends StatelessWidget {
  final String label;
  const _HeaderCell(this.label);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8),
      alignment: Alignment.center,
      child: Text(
        label,
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
    );
  }
}

class _DataCell extends StatelessWidget {
  final String text;
  const _DataCell(this.text);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8),
      alignment: Alignment.centerLeft,
      child: Text(text, style: const TextStyle(color: Colors.black87)),
    );
  }
}

class _ButtonCell extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ButtonCell({
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        alignment: Alignment.center,
        padding: const EdgeInsets.all(8),
        child: Text(
          label,
          style: TextStyle(
              color: color, fontWeight: FontWeight.bold, fontSize: 14),
        ),
      ),
    );
  }
}
