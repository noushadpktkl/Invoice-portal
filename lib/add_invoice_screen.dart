import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:positron_invoice_portal/PaymentGateway/PaymentProvider.dart';
import 'package:positron_invoice_portal/invoice_list_screen.dart';
import 'package:positron_invoice_portal/invoice_model.dart';
import 'package:positron_invoice_portal/provider.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';

import 'dropDown_widget.dart';

class AddInvoiceForm extends StatelessWidget {
  InvoiceModel? invoice;
  bool? isEditing;

  AddInvoiceForm({Key? key, this.invoice, this.isEditing}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<InvoiceFormProvider>(context);
    final formKey = GlobalKey<FormState>();
    var width = MediaQuery.of(context).size.width;

    return Scaffold(

      backgroundColor: Colors.grey[50],
      body: Column(
        children: [
          Container(
            height: 80,
            margin:  EdgeInsets.symmetric(vertical: 25,horizontal: width / 35),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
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
            child: Row(
              children: [

                TextButton(
                    onPressed: () {
                     Navigator.pop(context);
                    },

                    child: Icon(CupertinoIcons.back)
                ),
                Text(
                  isEditing == true ? 'Edit Invoice' : 'Add Invoice',
                  style: GoogleFonts.poppins(
                    fontSize: 20,
                    fontWeight: FontWeight.w500,
                    color: Colors.black87,
                  ),
                ),

              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      margin: EdgeInsets.symmetric(horizontal: width / 35),
                      padding: EdgeInsets.symmetric(horizontal: width / 8, vertical: width / 20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey[200]!),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Details',
                            style: GoogleFonts.poppins(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 24),
                          _buildLabel('Full Name'),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: provider.nameController,
                            decoration: _inputDecoration('Enter Name'),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please enter name';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 20),
                          _buildLabel('Phone Number'),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: provider.phoneController,
                            keyboardType: TextInputType.phone,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(10),
                            ],
                            decoration: _inputDecoration('Enter Phone'),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please enter phone number';
                              } else if (!RegExp(r'^\d{10}$').hasMatch(value)) {
                                return 'Enter valid 10-digit number';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 20),
                          _buildLabel('Address'),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: provider.addressController,
                            decoration: _inputDecoration('Enter Address'),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please enter address';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 20),
                          _buildLabel('App Name'),
                          const SizedBox(height: 8),


                          Consumer<InvoiceFormProvider>(
                            builder: (context,value,child) {
                              return DropdownButtonFormField<AppModel>(
                                value: value.selectedApp, // type: AppModel?
                                decoration: _inputDecoration('Select App Name'),
                                icon: const Icon(Icons.keyboard_arrow_down_outlined),
                                dropdownColor: Colors.white,
                                items: value.appList.map((app) {
                                  return DropdownMenuItem<AppModel>(
                                    value: app, // store the whole model
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 14,
                                          height: 14,
                                          decoration: BoxDecoration(
                                            color: app.appColor,
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Text(app.appName, style: GoogleFonts.poppins()),
                                      ],
                                    ),
                                  );
                                }).toList(),
                                onChanged: (AppModel? newApp) {
                                  if (newApp != null) {
                                    value.setApp(newApp); // pass the model directly
                                  }
                                },
                                validator: (value) {
                                  if (value == null) return 'Please select an app';
                                  return null;
                                },
                              );
                            }
                          ),


                          const SizedBox(height: 20),
                          _buildLabel('Plan'),
                          const SizedBox(height: 8),
                          DropdownButtonFormField<PlanModel>(

                            value: provider.selectedPlan, // type: PlanModel?
                            decoration: _inputDecoration('Select Plan'),
                            isExpanded: true,
                            icon: Icon(Icons.keyboard_arrow_down_outlined),
                            dropdownColor: Colors.white,
                            items: provider.plansList.map((plan) {
                              return DropdownMenuItem<PlanModel>(
                                value: plan,
                                child: Text(
                                  plan.planName,
                                  style: GoogleFonts.poppins(),
                                ),
                              );
                            }).toList(),
                            onChanged: (PlanModel? newPlan) {
                              if (newPlan != null) {
                                provider.setPlan(newPlan);
                              }
                            },
                            validator: (value) {
                              if (value == null) {
                                return 'Please select a plan';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 20),
                          _buildLabel('Quantity'),
                          const SizedBox(height: 8),

                          TextFormField(
                            controller: provider.quantityController,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            decoration: _inputDecoration('Enter Quantity'),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please enter quantity';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 30),
                          Align(
                            alignment: Alignment.topRight,
                            child: SizedBox(
                              width: width / 5,
                              height: 50,
                              child: Consumer<InvoiceFormProvider>(
                                builder: (context5, provider, _) {
                                  return ElevatedButton(
                                    onPressed: provider.isInvoiceGeneratingLoading
                                        ? null
                                        : () async {
                                      if (formKey.currentState!.validate()) {
                                        try {
                                          // Generate invoice
                                          await provider.generateInvoice(
                                            context: context,
                                            existingInvoice: invoice,
                                            isEdit: isEditing!,
                                          );

                                          // Success message
                                          if (!context.mounted) return;

                                          ScaffoldMessenger.of(context).showSnackBar(
                                            SnackBar(
                                              backgroundColor: Colors.green,
                                              content: Text(
                                                isEditing! ? 'Invoice Updated Successfully!' : 'Invoice Generated Successfully!',
                                                style: const TextStyle(color: Colors.white),
                                              ),
                                              duration: const Duration(seconds: 2),
                                            ),
                                          );

                                        } catch (e) {
                                          // Error message
                                          if (!context.mounted) return;

                                          ScaffoldMessenger.of(context).showSnackBar(
                                            SnackBar(
                                              backgroundColor: Colors.red,
                                              content: Text(
                                                'Error saving invoice: $e',
                                                style: const TextStyle(color: Colors.white),
                                              ),
                                              duration: const Duration(seconds: 3),
                                            ),
                                          );
                                        }finally{
                                          // Navigate back
                                          if (!context.mounted) return;
                                          Navigator.pop(context);

                                        }
                                      }
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFF6B1B4D),
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(vertical: 16),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      elevation: 0,
                                    ),
                                    child: provider.isInvoiceGeneratingLoading
                                        ? const SizedBox(
                                      height: 20,
                                      width: 20,
                                      child: CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 2,
                                      ),
                                    ) : Text(
                                      'Generate Invoice',
                                      style: GoogleFonts.poppins(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),

                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLabel(String text) {
    return RichText(
      text: TextSpan(
        text: text,
        style: GoogleFonts.poppins(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: Colors.grey[800],
        ),
        children: const [
          TextSpan(
            text: ' *',
            style: TextStyle(color: Colors.red),
          ),
        ],
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: GoogleFonts.poppins(
        color: Colors.grey[400],
        fontSize: 14,
      ),
      filled: true,
      fillColor: Colors.grey[50],
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: Colors.grey[300]!),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: Colors.grey[300]!),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(
          color: Color(0xFF6B1B4D),
          width: 0.6,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: Colors.red[300]!),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(
          color: Colors.red,
          width: 2,
        ),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    );
  }
}





class CommonScreenLoader extends StatelessWidget {
  final Color color;
  final double size;
  final String message;
  final Color backgroundColor;
  final double elevation;
  final EdgeInsets padding;

  const CommonScreenLoader({
    super.key,
    this.color = Colors.black,
    this.size = 50.0,
    this.message = "Please Wait..",
    this.backgroundColor = Colors.white,
    this.elevation = 0.0,
    this.padding = const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Card(
            elevation: elevation,
            color: backgroundColor,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            child: Padding(
              padding: padding,
              child: Column(
                children: [
                  SizedBox(
                    width: size + 20,
                    height: size + 20,
                    child: Center(
                      child: LoadingAnimationWidget.fourRotatingDots(color: color, size: size),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    message,
                    style: GoogleFonts.inter(fontSize: 12, color: Colors.black87, fontWeight: FontWeight.w500),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 5),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
