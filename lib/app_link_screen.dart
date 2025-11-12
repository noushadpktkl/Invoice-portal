import 'package:firebase_installations/firebase_installations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'PaymentGateway/PaymentProvider.dart';
import 'panchayath_searching.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';


class AppLinkScreen extends StatefulWidget {
  const AppLinkScreen({super.key});

  @override
  State<AppLinkScreen> createState() => _AppLinkScreenState();
}

class _AppLinkScreenState extends State<AppLinkScreen> {
  final ScrollController _scrollController = ScrollController();
  var id = DateTime.now().millisecondsSinceEpoch.toString();
  String? deviceId;

  // Keys to track widget positions
  final GlobalKey _nameKey = GlobalKey();
  final GlobalKey _mobileKey = GlobalKey();
  final GlobalKey _panchayathKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _getDeviceId();
  }

  Future<void> _getDeviceId() async {
    final id = await DeviceIdHelper.getDeviceId();
    setState(() {
      deviceId = id;
    });
    print("DEVICEIDISSSSSSSSSSSSSSSSSSSSS$deviceId");
  }

  void _scrollToField(GlobalKey key) {
    // Wait for keyboard to appear
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.delayed(const Duration(milliseconds: 400), () {
        final context = key.currentContext;
        if (context != null && _scrollController.hasClients) {
          final box = context.findRenderObject() as RenderBox?;
          if (box != null) {
            final position = box.localToGlobal(Offset.zero);
            final scrollOffset = _scrollController.offset;
            final viewportHeight = _scrollController.position.viewportDimension;

            // Calculate target position (scroll so field is in upper third of screen)
            final targetPosition = scrollOffset + position.dy - (viewportHeight * 0.25);

            _scrollController.animateTo(
              targetPosition.clamp(
                _scrollController.position.minScrollExtent,
                _scrollController.position.maxScrollExtent,
              ),
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOut,
            );
          }
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isLandscape = size.width > size.height;

    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: Colors.white,
        resizeToAvoidBottomInset: true,
        body: SafeArea(
          child: GestureDetector(
            onTap: () => FocusScope.of(context).unfocus(),
            child: Center(
              child: Container(
                width: isLandscape ? size.width * 0.5 : size.width,
                padding: const EdgeInsets.all(20),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    return SingleChildScrollView(
                      controller: _scrollController,
                      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                      physics: const ClampingScrollPhysics(),
                      padding: EdgeInsets.only(
                        bottom: MediaQuery.of(context).viewInsets.bottom + 50,
                      ),
                      child: Card(
                        elevation: 8,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20)),
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Consumer<PaymentProvider>(
                            builder: (context, provider, _) {
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  /// 🌈 Logo
                                  Container(
                                    height: 130,
                                    decoration: const BoxDecoration(
                                      image: DecorationImage(
                                        image: AssetImage("assets/positron.png"),
                                        fit: BoxFit.contain,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 20),

                                  /// ✨ Title
                                  Text(
                                    "Registration Form",
                                    style: GoogleFonts.poppins(
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.teal.shade700,
                                    ),
                                  ),
                                  const SizedBox(height: 20),

                                  /// 🧍 Name
                                  CustomTextFormField(
                                    key: _nameKey,
                                    controller: provider.nameController,
                                    label: "Name",
                                    isRequired: true,
                                    width: double.infinity,
                                    onTap: () {
                                      _scrollToField(_nameKey);
                                    },
                                    onChanged: (value) async {
                                      await provider.updateNameInFirebase(deviceId, id);
                                    },
                                  ),
                                  if (provider.nameError != null)
                                    _errorText(provider.nameError!),

                                  const SizedBox(height: 16),

                                  /// 📞 Mobile Number
                                  CustomTextFormField(
                                    key: _mobileKey,
                                    controller: provider.mobileNumberController,
                                    label: "Mobile Number",
                                    isRequired: true,
                                    inputFormatter: [
                                      FilteringTextInputFormatter.digitsOnly,
                                      LengthLimitingTextInputFormatter(10)
                                    ],
                                    keyboardType: TextInputType.phone,
                                    width: double.infinity,
                                    onTap: () {
                                      _scrollToField(_mobileKey);
                                    },
                                    onChanged: (value) async {
                                      await provider.updateNameInFirebase(deviceId, id);
                                    },
                                  ),
                                  if (provider.mobileError != null)
                                    _errorText(provider.mobileError!),

                                  const SizedBox(height: 16),

                                  /// 🏘 Panchayath
                                  Container(
                                    key: _panchayathKey,
                                    child: PanchayathSearchableDropdown(
                                      deviceId: deviceId,
                                      id: id,
                                      onFocus: () {
                                        _scrollToField(_panchayathKey);
                                      },
                                    ),
                                  ),
                                  if (provider.panchayathError != null)
                                    _errorText(provider.panchayathError!),

                                  const SizedBox(height: 20),

                                  /// ⚙️ Alliance Dropdown
                                  Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 16, vertical: 4),
                                    decoration: BoxDecoration(
                                      border: Border.all(color: Colors.grey.shade300),
                                      borderRadius: BorderRadius.circular(12),
                                      color: Colors.grey.shade50,
                                    ),
                                    child: DropdownButtonHideUnderline(
                                      child: DropdownButton<String>(
                                        value: provider.selectedAlliance,
                                        hint: Text(
                                          "Select Alliance",
                                          style: GoogleFonts.inter(
                                              color: Colors.grey.shade600,
                                              fontSize: 16),
                                        ),
                                        items: provider.allianceOptions
                                            .map((e) => DropdownMenuItem(
                                          value: e,
                                          child: Text(
                                            e,
                                            style: GoogleFonts.inter(
                                                fontSize: 16,
                                                fontWeight:
                                                FontWeight.w500),
                                          ),
                                        ))
                                            .toList(),
                                        onChanged: (value) async {
                                          provider.selectedAlliance = value;
                                          await provider.updateNameInFirebase(deviceId, id);
                                          provider.notifyListeners();
                                        },
                                      ),
                                    ),
                                  ),

                                  const SizedBox(height: 30),

                                  /// 📥 Download Button
                                  provider.isLoading
                                      ? const CircularProgressIndicator()
                                      : ElevatedButton.icon(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.teal,
                                      shape: RoundedRectangleBorder(
                                        borderRadius:
                                        BorderRadius.circular(12),
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 14, horizontal: 30),
                                    ),
                                    onPressed: () async {
                                      FocusScope.of(context).unfocus();
                                      final panchayath = context
                                          .read<PaymentProvider>()
                                          .selectedAlliance;

                                      if (provider.validateFields(panchayath)) {
                                        await provider.submitRegistration(deviceId, id);

                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          const SnackBar(
                                            content: Text(
                                                "Registration successful! Redirecting..."),
                                            backgroundColor: Colors.green,
                                          ),
                                        );
                                        id = DateTime.now()
                                            .millisecondsSinceEpoch
                                            .toString();
                                      }
                                    },
                                    icon: const Icon(Icons.download_rounded,
                                        color: Colors.white),
                                    label: Text(
                                      "Download App",
                                      style: GoogleFonts.poppins(
                                          fontSize: 18, color: Colors.white),
                                    ),
                                  ),

                                  const SizedBox(height: 30),

                                  /// 🔖 Version label at very bottom
                                  Text(
                                    "v1.0.8",
                                    style: GoogleFonts.inter(
                                      fontSize: 14,
                                      color: Colors.grey.shade500,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _errorText(String error) => Padding(
    padding: const EdgeInsets.only(top: 6, left: 8),
    child: Text(
      error,
      style: const TextStyle(color: Colors.red, fontSize: 13),
    ),
  );
}

class CustomTextFormField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final bool isRequired;
  final TextInputType keyboardType;
  final int maxLines;
  final String? Function(String?)? validator;
  final void Function(String?)? onSaved;
  final void Function(String)? onChanged;
  final VoidCallback? onTap;
  final bool enabled;
  final String? hintText;
  final double width;
  final List<TextInputFormatter>? inputFormatter;
  final TextCapitalization textCapitalization;

  const CustomTextFormField({
    super.key,
    required this.controller,
    required this.label,
    this.isRequired = false,
    this.keyboardType = TextInputType.text,
    this.maxLines = 1,
    this.validator,
    this.onSaved,
    this.onChanged,
    this.enabled = true,
    this.hintText,
    required this.width,
    this.inputFormatter,
    this.onTap,
    this.textCapitalization = TextCapitalization.none,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      decoration: BoxDecoration(
        color: enabled ? Colors.grey[50] : Colors.grey[100],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: Colors.grey[300]!,
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Label
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 12, 12, 8),
            child: RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                    text: label,
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 15,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  if (isRequired)
                    const TextSpan(
                      text: '*',
                      style: TextStyle(
                        color: Colors.red,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                ],
              ),
            ),
          ),

          // Text input
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: TextFormField(
              onTap: onTap,
              textCapitalization: textCapitalization,
              inputFormatters: inputFormatter,
              controller: controller,
              keyboardType: keyboardType,
              maxLines: maxLines,
              enabled: enabled,
              onSaved: onSaved,
              onChanged: onChanged,
              style: GoogleFonts.inter(
                fontSize: 18,
                fontWeight: FontWeight.w500,
                color: enabled ? Colors.black87 : Colors.grey[600],
              ),
              decoration: InputDecoration(
                border: InputBorder.none,
                contentPadding: EdgeInsets.zero,
                isDense: true,
                hintText: hintText,
                hintStyle: GoogleFonts.inter(
                  color: Colors.grey[400],
                  fontSize: 18,
                  fontWeight: FontWeight.w400,
                ),
              ),
              validator: validator ?? (isRequired ? _defaultValidator : null),
            ),
          ),
        ],
      ),
    );
  }

  String? _defaultValidator(String? value) {
    if (isRequired && (value == null || value.trim().isEmpty)) {
      return 'This field is required';
    }

    if (label.toLowerCase() == 'age') {
      final age = int.tryParse(value ?? '');
      if (age == null || age < 0 || age > 150) {
        return 'Please enter a valid age';
      }
    }

    return null;
  }
}
class DeviceIdHelper {
  static const _key = 'device_id';

  /// Returns a persistent unique ID for this device/browser.
  static Future<String> getDeviceId() async {
    final prefs = await SharedPreferences.getInstance();
    String? id = prefs.getString(_key);

    if (id == null) {
      id = const Uuid().v4(); // Generate a random UUID
      await prefs.setString(_key, id);
    }

    return id;
  }

  /// Optional: clear it if you ever need to reset
  static Future<void> resetDeviceId() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}
