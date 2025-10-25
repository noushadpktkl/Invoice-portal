
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class CommonDropdownPopup extends StatelessWidget {
  final String title;
  final List<dynamic> items; // String or Map<String, String>
  final String? selectedValue;
  final String label;
  final String extraButtonText;
  final Function(String) onItemSelected;
  final Function(String)? onSelectedextraButton;
  final double? width;
  final double? buttonHeight;
  final double? hight;
  final bool showCheckmark;
  final bool popUpTitle;
  final bool extraButton;
  final Color? headerColor;
  final Color? backgroundColor;
  final Color? buttonBackgroundColor;
  final String? Function(String?)? validator; // ✅ NEW (for validation)

  const CommonDropdownPopup({
    Key? key,
    required this.title,
    required this.items,
    required this.onItemSelected,
    required this.label,
    this.extraButtonText = "Add",
    this.onSelectedextraButton,
    this.selectedValue,
    this.width,
    this.buttonHeight = 40,
    this.hight,
    this.showCheckmark = true,
    this.popUpTitle = true,
    this.extraButton = false,
    this.headerColor,
    this.backgroundColor,
    this.buttonBackgroundColor,
    this.validator, // ✅ NEW
  }) : super(key: key);

  String _getItemValue(dynamic item) {
    if (item is String) return item;
    if (item is Map<String, String>) return item["value"] ?? "";
    return "";
  }

  String _getItemLabel(dynamic item) {
    if (item is String) return item;
    if (item is Map<String, String>) {
      return item["label"] ?? item["value"] ?? "";
    }
    return "";
  }

  @override
  Widget build(BuildContext context) {
    return FormField<String>(
      validator: validator,
      initialValue: selectedValue,
      builder: (FormFieldState<String> fieldState) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: width ?? 200,
              height: buttonHeight,
              child: PopupMenuButton<String>(
                tooltip: '$title',
                onSelected: (value) {
                  onItemSelected(value);
                  fieldState.didChange(value); // ✅ update form state
                },
                offset: const Offset(0, 40),
                padding: const EdgeInsets.symmetric(horizontal: 8),
                color: backgroundColor ?? const Color(0xfff7f7f7f7),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                itemBuilder: (BuildContext context) {
                  return [
                    if (popUpTitle)
                      PopupMenuItem<String>(
                        enabled: false,
                        child: Container(
                          alignment: Alignment.centerLeft,
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Text(
                            title,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.black87,
                            ),
                          ),
                        ),
                      ),
                    PopupMenuItem<String>(
                      enabled: false,
                      padding: EdgeInsets.zero,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minWidth: width ?? 300,
                          maxHeight: 400,
                        ),
                        child: SingleChildScrollView(
                          child: Column(
                            children: items.map((dynamic item) {
                              final value = _getItemValue(item);
                              final label = _getItemLabel(item);
                              final isSelected = selectedValue == value;

                              return PopupMenuItem<String>(
                                value: value,
                                height: 48,
                                padding: EdgeInsets.zero,
                                child: Container(
                                  width: width,
                                  height: 40,
                                  padding: const EdgeInsets.symmetric(horizontal: 16),
                                  margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                                  alignment: Alignment.centerLeft,
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          label,
                                          style: TextStyle(fontSize: 14.5, color: Colors.grey[800]),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      if (showCheckmark && isSelected)
                                        const Icon(Icons.check, size: 18, color: Color.fromARGB(255, 0, 140, 255)),
                                    ],
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ),
                    ),
                    if (extraButton)
                      PopupMenuItem<String>(
                        enabled: false,
                        padding: EdgeInsets.zero,
                        child: Center(
                          child: OutlinedButton(
                            onPressed: () {
                              Navigator.pop(context);
                              if (onSelectedextraButton != null) {
                                onSelectedextraButton!(extraButtonText);
                              }
                            },
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                              side: BorderSide(color: Colors.blue.shade900),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                              minimumSize: const Size(0, 32),
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            child: Text(
                              extraButtonText,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: Colors.blue.shade900,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ];
                },
                child: Container(
                  height: buttonHeight,
                  width: width,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  decoration: BoxDecoration(
                    color: buttonBackgroundColor ?? Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: fieldState.hasError
                          ? Colors.red
                          : const Color(0xffcfcfcf),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          selectedValue ?? label,
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xff333333),
                          ),
                          overflow: TextOverflow.fade,
                        ),
                      ),
                      const Icon(Icons.keyboard_arrow_down_outlined),
                    ],
                  ),
                ),
              ),
            ),
            if (fieldState.hasError)
              Padding(
                padding: const EdgeInsets.only(left: 8.0, top: 4.0),
                child: Text(
                  fieldState.errorText ?? '',
                  style: const TextStyle(color: Colors.red, fontSize: 12),
                ),
              ),
          ],
        );
      },
    );
  }
}
