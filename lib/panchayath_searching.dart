import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import 'PaymentGateway/PaymentProvider.dart';
import 'app_link_screen.dart';

class PanchayathSearchableDropdown extends StatelessWidget {
  final VoidCallback? onFocus; // ✅ new parameter
  final ScrollController _scrollController = ScrollController();
  final id;
  final deviceId;

  PanchayathSearchableDropdown({super.key, this.onFocus, required this.id,required this.deviceId});

  @override
  Widget build(BuildContext context) {
    final styleProvider = Provider.of<PaymentProvider>(context, listen: false);

    return Column(
      children: [
        CustomTextFormField(
          label: 'Panchayath/Municipality/Corporation ',
          isRequired: false,
          controller: styleProvider.panchayathController,
          onTap: () {
            onFocus?.call(); // ✅ triggers scroll from parent
            if (styleProvider.panchayathController.text.isNotEmpty) {
              styleProvider.togglePanchayathMunicipalityCorpDropdown(true);
            }
          },
          onChanged: (p0)async{
            await styleProvider.updateNameInFirebase( deviceId, id);
            onFocus?.call(); // ✅ triggers scroll again when typing
            if (p0.isNotEmpty) {
              styleProvider.searchPanchayath(p0.trim());
              styleProvider.togglePanchayathMunicipalityCorpDropdown(true);
            } else {
              styleProvider.togglePanchayathMunicipalityCorpDropdown(false);
            }
          },
          width: double.infinity,
        ),

        /// Expanded dropdown list With Load More Function
        Consumer<PaymentProvider>(
          builder: (context, searchProvider, child) => searchProvider.isExpandedPanchayathMunicipalityCorp
              ? Container(
                  margin: const EdgeInsets.only(top: 10),
                  constraints: const BoxConstraints(maxHeight: 250),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade200),
                    borderRadius: BorderRadius.circular(6),
                    color: Colors.white,
                  ),
                  child: Scrollbar(
                    controller: _scrollController,
                    thumbVisibility: true,
                    thickness: 6,
                    radius: const Radius.circular(12),
                    trackVisibility: true,
                    interactive: true,
                    child: ListView.builder(
                      controller: _scrollController,
                      shrinkWrap: true,
                      padding: EdgeInsets.zero,
                      itemCount: searchProvider.panchayathSearchLoading ? 6 : searchProvider.searchedStylesPanchayathList.length + (searchProvider.panchyathSearchHasMore ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (searchProvider.panchayathSearchLoading) {
                          // Shimmer placeholder
                          return Shimmer.fromColors(
                            baseColor: Colors.grey.shade300,
                            highlightColor: Colors.grey.shade100,
                            child: Container(
                              width: double.infinity,
                              margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              height: 20,
                              color: Colors.white,
                            ),
                          );
                        } else {
                          // Actual data

                          final query = searchProvider.panchayathController.text.toLowerCase().trim();
                          final filteredList = searchProvider.searchedStylesPanchayathList.where((style) {
                            final name = (style["PANCHAYATH"] ?? "").toString().toLowerCase();
                            return name.contains(query);
                          }).toList();
                          if (index < filteredList.length) {
                            final style = filteredList[index];
                            final panchayath = style["PANCHAYATH"] ?? "Unknown";
                            final panchayathNumber = style["PANCHAYATH NUMBER"] ?? "Unknown";
                            final districtName = style["DISTRICT"] ?? "Unknown";

                            return InkWell(
                              onTap: () async {
                                searchProvider.selectPanchayathMunicipalityCorp(
                                  panchayath.toString().toLowerCase().trim(),
                                  panchayathNumber,districtName
                                );
                                await styleProvider.updateNameInFirebase( deviceId, id);
                              },
                              child: Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                                child: Text(
                                  panchayath.toString().toUpperCase(),
                                  style: GoogleFonts.inter(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.black87,
                                  ),
                                ),
                              ),
                            );
                          } else {
                            if (query.isEmpty) {
                              searchProvider.loadMorePanchayath();
                              return const Padding(
                                padding: EdgeInsets.symmetric(vertical: 16),
                                child: Center(child: CircularProgressIndicator()),
                              );
                            } else {
                              // no more filtered results
                              return const SizedBox.shrink();
                            }
                          }
                        }
                      },
                    ),
                  ),
                )
              : SizedBox(),
        )
      ],
    );
  }
}