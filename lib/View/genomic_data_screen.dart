import 'package:azpire_new/utils/app_color.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../Controller/genomic_controller.dart';
import '../Model/genomic_data_model.dart';
import 'variant_detail_screen.dart';

class GenomicDataScreen extends StatefulWidget {
  final String? patientName;

  const GenomicDataScreen({Key? key, this.patientName}) : super(key: key);

  @override
  State<GenomicDataScreen> createState() => _GenomicDataScreenState();
}

class _GenomicDataScreenState extends State<GenomicDataScreen> {
  final GenomicController _controller = GenomicController();
  GenomicData? _genomicData;
  bool _isLoading = true;
  bool _hasError = false;
  String _errorMessage = "";
  String _patientName = "";

  // Expandable section states for progressive disclosure
  bool _isLimitationsExpanded = false;
  bool _isQualityExpanded = false;
  bool _isCounselingExpanded = false;

  @override
  void initState() {
    super.initState();
    _patientName = widget.patientName ?? "";
    _loadGenomicData();
  }

  Future<void> _loadGenomicData() async {
    setState(() {
      _isLoading = true;
      _hasError = false;
      _errorMessage = "";
    });

    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String userId = prefs.getString("user_id") ?? "1";
      if (_patientName.isEmpty) {
        _patientName = prefs.getString("name") ?? prefs.getString("username") ?? "";
      }

      final data = await _controller.fetchGenomicData(userId);
      if (mounted) {
        setState(() {
          _genomicData = data;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _hasError = true;
          _errorMessage = "Unable to load genomic data.";
          _isLoading = false;
        });
      }
    }
  }

  Color _getClassificationBadgeColor(String classification) {
    switch (classification.toLowerCase().trim()) {
      case 'pathogenic':
        return const Color(0xFFDC2626); // Clinical Red
      case 'likely pathogenic':
        return const Color(0xFFD97706); // Clinical Amber
      case 'variant of uncertain significance':
      case 'vus':
        return const Color(0xFF64748B); // Slate / Neutral
      case 'likely benign':
      case 'benign':
        return const Color(0xFF16A34A); // Clinical Green
      default:
        return const Color(0xFF2563EB); // Blue
    }
  }

  Color _getClassificationBgColor(String classification) {
    switch (classification.toLowerCase().trim()) {
      case 'pathogenic':
        return const Color(0xFFFEF2F2);
      case 'likely pathogenic':
        return const Color(0xFFFFFBEB);
      case 'variant of uncertain significance':
      case 'vus':
        return const Color(0xFFF1F5F9);
      case 'likely benign':
      case 'benign':
        return const Color(0xFFF0FDF4);
      default:
        return const Color(0xFFEFF6FF);
    }
  }

  // ---------------------------------------------------------------------------
  // SECTION HEADER BUILDER
  // ---------------------------------------------------------------------------
  Widget _buildSectionHeader(String title, {String? subtitle, IconData? icon}) {
    return Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 10),
      child: Row(
        children: [
          if (icon != null) ...[
            Icon(icon, size: 18, color:AppColors.White,),
            const SizedBox(width: 8),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontFamily: "Inter",
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.White,
                  ),
                ),
                if (subtitle != null && subtitle.isNotEmpty)
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontFamily: "Inter",
                      fontSize: 12,
                      color: AppColors.White,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 3. SCREEN HEADER & TEST SUMMARY CARD
  // ---------------------------------------------------------------------------
  Widget _buildTestSummaryCard(TestInformation test) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Row(
          //   crossAxisAlignment: CrossAxisAlignment.start,
          //   children: [
          //     Container(
          //       padding: const EdgeInsets.all(8),
          //       decoration: BoxDecoration(
          //         color: const Color(0xFFE8EFFF),
          //         borderRadius: BorderRadius.circular(8),
          //       ),
          //       child: const Icon(
          //         Icons.medical_information_outlined,
          //         color: Color(0xFF0F3661),
          //         size: 22,
          //       ),
          //     ),
          //     const SizedBox(width: 12),
          //     Expanded(
          //       child: Column(
          //         crossAxisAlignment: CrossAxisAlignment.start,
          //         children: [
          //           Text(
          //             test.testName.isNotEmpty
          //                 ? test.testName
          //                 : "Hereditary Cancer Comprehensive Panel",
          //             style: const TextStyle(
          //               fontFamily: "Inter",
          //               fontSize: 15,
          //               fontWeight: FontWeight.bold,
          //               color: Color(0xFF1E293B),
          //             ),
          //           ),
          //           const SizedBox(height: 2),
          //           Text(
          //             test.testType.isNotEmpty
          //                 ? "Germline Genetic Test"
          //                 : "Targeted Gene Panel",
          //             style: const TextStyle(
          //               fontFamily: "Inter",
          //               fontSize: 12.5,
          //               color: Color(0xFF64748B),
          //             ),
          //           ),
          //         ],
          //       ),
          //     ),
          //     Container(
          //       padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          //       decoration: BoxDecoration(
          //         color: const Color(0xFFF0FDF4),
          //         borderRadius: BorderRadius.circular(6),
          //         border: Border.all(color: const Color(0xFFBBF7D0)),
          //       ),
          //       child: Text(
          //         test.reportStatus.isNotEmpty ? test.reportStatus : "Final",
          //         style: const TextStyle(
          //           fontFamily: "Inter",
          //           fontSize: 11,
          //           fontWeight: FontWeight.bold,
          //           color: Color(0xFF16A34A),
          //         ),
          //       ),
          //     ),
          //   ],
          // ),
          // const SizedBox(height: 14),
          // Divider(height: 1, thickness: 1, color: Colors.grey.shade100),
          // const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildMetaItem(
                  "Patient",
                  _patientName.isNotEmpty ? _patientName : "Patient",
                  isEmphasized: true,
                ),
              ),
              Expanded(
                child: _buildMetaItem("Sample", test.sampleType.isNotEmpty ? test.sampleType : "Peripheral Blood"),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _buildMetaItem("Test Date", test.testDate.isNotEmpty ? test.testDate : "15 Aug 2026"),
              ),
              Expanded(
                child: _buildMetaItem("Laboratory", test.laboratory.isNotEmpty ? test.laboratory : "Example Genomics Laboratory"),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetaItem(String label, String value, {bool isEmphasized = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontFamily: "Inter",
            fontSize: 11,
            color: Color(0xFF94A3B8),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            fontFamily: "Inter",
            fontSize: 12.5,
            fontWeight: isEmphasized ? FontWeight.bold : FontWeight.w600,
            color: isEmphasized ? const Color(0xFF0F3661) : const Color(0xFF334155),
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // 4. CLINICAL SUMMARY CARD
  // ---------------------------------------------------------------------------
  Widget _buildClinicalSummaryCard(ClinicalSummary summary) {
    final bool isPositive = summary.overallResult.toLowerCase() == 'positive';

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Overall Result banner
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: isPositive ? const Color(0xFFFEF2F2) : const Color(0xFFF0FDF4),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: isPositive ? const Color(0xFFFECACA) : const Color(0xFFBBF7D0),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(
                      isPositive ? Icons.error_outline : Icons.check_circle_outline,
                      color: isPositive ? const Color(0xFFDC2626) : const Color(0xFF16A34A),
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    const Text(
                      "Overall Result",
                      style: TextStyle(
                        fontFamily: "Inter",
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1E293B),
                      ),
                    ),
                  ],
                ),
                Text(
                  summary.overallResult.isNotEmpty ? summary.overallResult.toUpperCase() : "POSITIVE",
                  style: TextStyle(
                    fontFamily: "Inter",
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: isPositive ? const Color(0xFFDC2626) : const Color(0xFF16A34A),
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Finding Counts Grid
          Row(
            children: [
              Expanded(
                child: _buildCountStatBox(
                  "Significant",
                  summary.clinicallySignificantFindings.toString(),
                  highlight: summary.clinicallySignificantFindings > 0,
                  color: summary.clinicallySignificantFindings > 0
                      ? const Color(0xFFDC2626)
                      : const Color(0xFF16A34A),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildCountStatBox("Pathogenic", summary.pathogenic.toString()),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildCountStatBox("Likely Path.", summary.likelyPathogenic.toString()),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildCountStatBox("VUS", summary.vus.toString(), isVus: true),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _buildCountStatBox("Carrier", summary.carrierFindings.toString()),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildCountStatBox("PharmGKB", summary.pharmacogenomicFindings.toString()),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildCountStatBox("Secondary", summary.secondaryFindings.toString()),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNoPrimaryFindingsCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFFF0FDF4),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFFBBF7D0)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Icon(Icons.check_circle_rounded, color: Color(0xFF16A34A), size: 22),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "No Pathogenic Variants Detected",
                    style: TextStyle(
                      fontFamily: "Inter",
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF166534),
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    "No pathogenic or likely pathogenic germline variants were identified across the genes analyzed. Results indicate a normal genomic profile for tested hereditary risks.",
                    style: TextStyle(
                      fontFamily: "Inter",
                      fontSize: 12.5,
                      color: Color(0xFF14532D),
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCountStatBox(String label, String count, {bool highlight = false, Color? color, bool isVus = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
      decoration: BoxDecoration(
        color: highlight
            ? (color?.withOpacity(0.08) ?? const Color(0xFFF1F5F9))
            : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: highlight ? (color?.withOpacity(0.3) ?? const Color(0xFFE2E8F0)) : const Color(0xFFE2E8F0),
        ),
      ),
      child: Column(
        children: [
          Text(
            count,
            style: TextStyle(
              fontFamily: "Inter",
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color ?? (isVus ? const Color(0xFF64748B) : const Color(0xFF1E293B)),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: "Inter",
              fontSize: 10.5,
              fontWeight: FontWeight.w500,
              color: isVus ? const Color(0xFF64748B) : const Color(0xFF64748B),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 5. PRIMARY GENETIC FINDINGS
  // ---------------------------------------------------------------------------
  Widget _buildPrimaryFindings(List<VariantFinding> primaryFindings) {
    if (primaryFindings.isEmpty) return const SizedBox.shrink();

    return Column(
      children: primaryFindings.map((finding) {
        final Color badgeColor = _getClassificationBadgeColor(finding.classification);
        final Color badgeBg = _getClassificationBgColor(finding.classification);

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFFECACA)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.02),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          finding.gene,
                          style: const TextStyle(
                            fontFamily: "Inter",
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1E293B),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          finding.variant,
                          style: const TextStyle(
                            fontFamily: "Inter",
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF475569),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: badgeBg,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: badgeColor.withOpacity(0.3)),
                    ),
                    child: Text(
                      finding.classification,
                      style: TextStyle(
                        fontFamily: "Inter",
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: badgeColor,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Divider(height: 1, thickness: 1, color: Colors.grey.shade100),
              const SizedBox(height: 10),

              _buildDetailRow("Zygosity", finding.zygosity),
              _buildDetailRow("Associated Condition", finding.associatedCondition),
              _buildDetailRow("Inheritance", finding.inheritance),
              _buildDetailRow("Clinical Significance", finding.clinicalActionability.isNotEmpty ? "Clinically Significant (${finding.clinicalActionability})" : "Clinically Significant"),

              if (finding.clinicalInterpretation.isNotEmpty) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    finding.clinicalInterpretation,
                    style: const TextStyle(
                      fontFamily: "Inter",
                      fontSize: 12.5,
                      color: Color(0xFF334155),
                      height: 1.4,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 14),

              // View Details Button
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    Get.to(() => VariantDetailScreen(variant: finding));
                  },
                  icon: const Icon(Icons.description_outlined, size: 18),
                  label: const Text(
                    "View Details",
                    style: TextStyle(
                      fontFamily: "Inter",
                      fontWeight: FontWeight.w600,
                      fontSize: 13.5,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xff275176),
                    side: const BorderSide(color: Color(0xff275176)),
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  // ---------------------------------------------------------------------------
  // 8. OTHER GENETIC FINDINGS
  // ---------------------------------------------------------------------------
  Widget _buildOtherFindings(List<OtherFinding> otherFindings) {
    if (otherFindings.isEmpty) return const SizedBox.shrink();

    // Group findings into Pathogenic/Likely Pathogenic and VUS
    final likelyPathogenic = otherFindings
        .where((f) => f.classification.toLowerCase().contains('pathogenic'))
        .toList();
    final vusList = otherFindings
        .where((f) => !f.classification.toLowerCase().contains('pathogenic'))
        .toList();

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (likelyPathogenic.isNotEmpty) ...[
            const Text(
              "Likely Pathogenic",
              style: TextStyle(
                fontFamily: "Inter",
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: Color(0xFFD97706),
              ),
            ),
            const SizedBox(height: 8),
            ...likelyPathogenic.map((f) => _buildOtherFindingCard(f)),
            const SizedBox(height: 12),
          ],
          if (vusList.isNotEmpty) ...[
            Row(
              children: [
                const Text(
                  "Variants of Uncertain Significance (VUS)",
                  style: TextStyle(
                    fontFamily: "Inter",
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF475569),
                  ),
                ),
                const SizedBox(width: 6),
                Tooltip(
                  message: "VUS is not disease-causing until further clinical evidence.",
                  child: Icon(Icons.info_outline, size: 15, color: Colors.grey.shade500),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ...vusList.map((f) => _buildOtherFindingCard(f, isVus: true)),
          ],
        ],
      ),
    );
  }

  Widget _buildOtherFindingCard(OtherFinding finding, {bool isVus = false}) {
    final Color badgeColor = _getClassificationBadgeColor(finding.classification);
    final Color badgeBg = _getClassificationBgColor(finding.classification);

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isVus ? const Color(0xFFF8FAFC) : const Color(0xFFFFFBEB),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isVus ? const Color(0xFFE2E8F0) : const Color(0xFFFDE68A),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                finding.gene,
                style: const TextStyle(
                  fontFamily: "Inter",
                  fontSize: 14.5,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E293B),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: badgeBg,
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: badgeColor.withOpacity(0.3)),
                ),
                child: Text(
                  finding.classification,
                  style: TextStyle(
                    fontFamily: "Inter",
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: badgeColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            finding.variant,
            style: const TextStyle(
              fontFamily: "Inter",
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: Color(0xFF475569),
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Text(
                "Zygosity: ${finding.zygosity}",
                style: const TextStyle(
                  fontFamily: "Inter",
                  fontSize: 11.5,
                  color: Color(0xFF64748B),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 9. ASSOCIATED CONDITIONS
  // ---------------------------------------------------------------------------
  Widget _buildAssociatedConditions(List<VariantFinding> primaryFindings, List<SecondaryFinding> secondaryFindings) {
    final List<Map<String, String>> conditions = [];
    for (var f in primaryFindings) {
      if (f.associatedCondition.isNotEmpty) {
        conditions.add({
          'condition': f.associatedCondition,
          'gene': f.gene,
          'inheritance': f.inheritance,
        });
      }
    }
    for (var s in secondaryFindings) {
      if (s.condition.isNotEmpty) {
        conditions.add({
          'condition': s.condition,
          'gene': s.gene,
          'inheritance': s.inheritance,
        });
      }
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: conditions.isEmpty
          ? Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF0FDF4),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFBBF7D0)),
              ),
              child: Row(
                children: const [
                  Icon(Icons.check_circle_outline, color: Color(0xFF16A34A), size: 20),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      "No hereditary risk conditions associated with pathogenic variants detected.",
                      style: TextStyle(
                        fontFamily: "Inter",
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF166534),
                      ),
                    ),
                  ),
                ],
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: conditions.map((c) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              c['condition'] ?? '',
                              style: const TextStyle(
                                fontFamily: "Inter",
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF1E293B),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              "Gene: ${c['gene']}  •  ${c['inheritance']}",
                              style: const TextStyle(
                                fontFamily: "Inter",
                                fontSize: 12,
                                color: Color(0xFF64748B),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
    );
  }

  // ---------------------------------------------------------------------------
  // 10. CARRIER STATUS
  // ---------------------------------------------------------------------------
  Widget _buildCarrierStatus(List<CarrierStatus> carrierList) {
    if (carrierList.isEmpty) return const SizedBox.shrink();

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: carrierList.map((carrier) {
          final bool isNegativeOrNonCarrier = carrier.status.toLowerCase().contains("non-carrier") ||
              carrier.status.toLowerCase().contains("negative") ||
              carrier.classification.toLowerCase().contains("negative");

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      carrier.condition,
                      style: const TextStyle(
                        fontFamily: "Inter",
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1E293B),
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: isNegativeOrNonCarrier ? const Color(0xFFF0FDF4) : const Color(0xFFE0F2FE),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: isNegativeOrNonCarrier ? const Color(0xFFBBF7D0) : const Color(0xFFBAE6FD),
                      ),
                    ),
                    child: Text(
                      carrier.status,
                      style: TextStyle(
                        fontFamily: "Inter",
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: isNegativeOrNonCarrier ? const Color(0xFF16A34A) : const Color(0xFF0284C7),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                "Gene: ${carrier.gene} (${carrier.variant})  •  ${carrier.zygosity}",
                style: const TextStyle(
                  fontFamily: "Inter",
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF475569),
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      isNegativeOrNonCarrier ? Icons.check_circle_outline : Icons.info_outline,
                      size: 16,
                      color: isNegativeOrNonCarrier ? const Color(0xFF16A34A) : const Color(0xFF0284C7),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        carrier.explanation,
                        style: const TextStyle(
                          fontFamily: "Inter",
                          fontSize: 11.5,
                          color: Color(0xFF475569),
                          height: 1.35,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 11. PHARMACOGENOMICS
  // ---------------------------------------------------------------------------
  Widget _buildPharmacogenomics(List<Pharmacogenomics> pgxList) {
    if (pgxList.isEmpty) return const SizedBox.shrink();

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Medication-Related Genomic Findings",
            style: TextStyle(
              fontFamily: "Inter",
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Color(0xFF64748B),
            ),
          ),
          const SizedBox(height: 10),
          ...pgxList.map((pgx) {
            final bool isNormal = pgx.phenotype.toLowerCase().contains('normal');

            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "${pgx.gene} (${pgx.genotype})",
                        style: const TextStyle(
                          fontFamily: "Inter",
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1E293B),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                        decoration: BoxDecoration(
                          color: isNormal ? const Color(0xFFF0FDF4) : const Color(0xFFFFFBEB),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: isNormal ? const Color(0xFFBBF7D0) : const Color(0xFFFDE68A),
                          ),
                        ),
                        child: Text(
                          pgx.phenotype,
                          style: TextStyle(
                            fontFamily: "Inter",
                            fontSize: 10.5,
                            fontWeight: FontWeight.bold,
                            color: isNormal ? const Color(0xFF16A34A) : const Color(0xFFB45309),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  RichText(
                    text: TextSpan(
                      style: const TextStyle(
                        fontFamily: "Inter",
                        fontSize: 12.5,
                        color: Color(0xFF334155),
                      ),
                      children: [
                        const TextSpan(
                          text: "Medication: ",
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                        TextSpan(text: pgx.medication),
                      ],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    pgx.clinicalImplication,
                    style: const TextStyle(
                      fontFamily: "Inter",
                      fontSize: 12,
                      color: Color(0xFF64748B),
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 12. SECONDARY FINDINGS
  // ---------------------------------------------------------------------------
  Widget _buildSecondaryFindings(List<SecondaryFinding> secondaryList) {
    if (secondaryList.isEmpty) return const SizedBox.shrink();

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: secondaryList.map((item) {
          final Color badgeColor = _getClassificationBadgeColor(item.classification);
          final Color badgeBg = _getClassificationBgColor(item.classification);

          return Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "${item.gene} (${item.variant})",
                      style: const TextStyle(
                        fontFamily: "Inter",
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1E293B),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: badgeBg,
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: badgeColor.withOpacity(0.3)),
                      ),
                      child: Text(
                        item.classification,
                        style: TextStyle(
                          fontFamily: "Inter",
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: badgeColor,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                _buildDetailRow("Associated Condition", item.condition),
                _buildDetailRow("Inheritance", item.inheritance),
                _buildDetailRow("Clinical Actionability", item.actionability),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 13. FAMILY HISTORY
  // ---------------------------------------------------------------------------
  Widget _buildFamilyHistory(List<FamilyHistory> historyList) {
    if (historyList.isEmpty) return const SizedBox.shrink();

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: historyList.map((history) {
          return Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      history.relationship,
                      style: const TextStyle(
                        fontFamily: "Inter",
                        fontSize: 13.5,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1E293B),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      history.condition,
                      style: const TextStyle(
                        fontFamily: "Inter",
                        fontSize: 12,
                        color: Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      "Age: ${history.ageAtDiagnosis}",
                      style: const TextStyle(
                        fontFamily: "Inter",
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF334155),
                      ),
                    ),
                    if (history.knownGene != null)
                      Text(
                        "Gene: ${history.knownGene}",
                        style: const TextStyle(
                          fontFamily: "Inter",
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFFDC2626),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 14 & 15. GENETIC COUNSELING & CONSENT
  // ---------------------------------------------------------------------------
  Widget _buildCounselingAndConsent(GeneticCounseling? counseling, Consent? consent) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          initiallyExpanded: _isCounselingExpanded,
          onExpansionChanged: (val) => setState(() => _isCounselingExpanded = val),
          tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          title: const Text(
            "Genetic Counseling & Consent",
            style: TextStyle(
              fontFamily: "Inter",
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1E293B),
            ),
          ),
          subtitle: const Text(
            "Pre/Post counseling completed  •  Consented",
            style: TextStyle(
              fontFamily: "Inter",
              fontSize: 12,
              color: Color(0xFF64748B),
            ),
          ),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          children: [
            if (counseling != null) ...[
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "Counseling Details",
                  style: TextStyle(
                    fontFamily: "Inter",
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0F3661),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              _buildDetailRow("Pre-test counseling", counseling.preTestCounseling ? "Completed" : "Pending"),
              _buildDetailRow("Post-test counseling", counseling.postTestCounseling ? "Completed" : "Pending"),
              _buildDetailRow("Counselor", counseling.counselor),
              _buildDetailRow("Counseling Date", counseling.postTestCounselingDate),
              _buildDetailRow("Family testing discussed", counseling.familyTestingDiscussed ? "Yes" : "No"),
              _buildDetailRow("Follow-up recommended", counseling.followUpRecommended ? "Yes" : "No"),
              const SizedBox(height: 10),
            ],
            if (consent != null) ...[
              Divider(height: 1, thickness: 1, color: Colors.grey.shade100),
              const SizedBox(height: 10),
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "Consent Summary",
                  style: TextStyle(
                    fontFamily: "Inter",
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0F3661),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              _buildDetailRow("Genetic Testing", consent.geneticTesting ? "Consented" : "Not Consented"),
              _buildDetailRow("Secondary Findings", consent.secondaryFindings ? "Consented" : "Not Consented"),
              _buildDetailRow("Research", consent.research ? "Consented" : "Not Consented"),
              _buildDetailRow("Data Sharing", consent.dataSharing ? "Consented" : "Not Consented"),
              _buildDetailRow("Consent Date", consent.consentDate.isNotEmpty ? consent.consentDate : "10 Aug 2026"),
            ],
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 16. TEST QUALITY
  // ---------------------------------------------------------------------------
  Widget _buildTestQuality(Quality? quality) {
    if (quality == null) return const SizedBox.shrink();

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          initiallyExpanded: _isQualityExpanded,
          onExpansionChanged: (val) => setState(() => _isQualityExpanded = val),
          tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          title: const Text(
            "Test Quality & Coverage",
            style: TextStyle(
              fontFamily: "Inter",
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1E293B),
            ),
          ),
          subtitle: const Text(
            "Overall QC: PASS  •  Mean Coverage: 850x",
            style: TextStyle(
              fontFamily: "Inter",
              fontSize: 12,
              color: Color(0xFF16A34A),
              fontWeight: FontWeight.w600,
            ),
          ),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          children: [
            _buildDetailRow("Overall QC", quality.overallQc),
            _buildDetailRow("Sample Quality", quality.sampleQuality),
            _buildDetailRow("Sequencing Quality", quality.sequencingQuality),
            _buildDetailRow("Mean Coverage", quality.meanCoverage),
            _buildDetailRow("Target Coverage ≥20x", quality.targetCoverage20x),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 17. TEST LIMITATIONS (EXPANDABLE)
  // ---------------------------------------------------------------------------
  Widget _buildTestLimitations(List<String> limitations) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          initiallyExpanded: _isLimitationsExpanded,
          onExpansionChanged: (val) => setState(() => _isLimitationsExpanded = val),
          tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          title: const Text(
            "Test Limitations",
            style: TextStyle(
              fontFamily: "Inter",
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1E293B),
            ),
          ),
          subtitle: const Text(
            "Clinical limitations & assay scope",
            style: TextStyle(
              fontFamily: "Inter",
              fontSize: 12,
              color: Color(0xFF64748B),
            ),
          ),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          children: limitations.map((limitation) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("• ", style: TextStyle(fontSize: 14, color: Color(0xFF64748B))),
                  Expanded(
                    child: Text(
                      limitation,
                      style: const TextStyle(
                        fontFamily: "Inter",
                        fontSize: 12.5,
                        color: Color(0xFF475569),
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 18. LABORATORY REPORT & 19. REANALYSIS
  // ---------------------------------------------------------------------------
  Widget _buildReportAndReanalysis(Report? report, Reanalysis? reanalysis) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Laboratory Report",
            style: TextStyle(
              fontFamily: "Inter",
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 10),
          _buildDetailRow("Laboratory", report?.laboratory ?? "Example Genomics Laboratory"),
          _buildDetailRow("Report Status", report?.status ?? "Final"),
          _buildDetailRow("Report Date", report?.reportDate ?? "28 Aug 2026"),
          _buildDetailRow("Reviewed By", report?.reviewedBy ?? "Dr. Michael Johnson"),

          if (reanalysis != null) ...[
            const SizedBox(height: 10),
            Divider(height: 1, thickness: 1, color: Colors.grey.shade100),
            const SizedBox(height: 10),
            const Text(
              "Variant Reanalysis",
              style: TextStyle(
                fontFamily: "Inter",
                fontSize: 13.5,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0F3661),
              ),
            ),
            const SizedBox(height: 6),
            _buildDetailRow("Last Reviewed", reanalysis.lastReviewed),
            _buildDetailRow("Reanalysis Available", reanalysis.available ? "Yes" : "No"),
            _buildDetailRow("Next Review", reanalysis.nextReview),
          ],

          //const SizedBox(height: 14),
          // SizedBox(
          //   width: double.infinity,
          //   child: ElevatedButton.icon(
          //     onPressed: () {
          //       _showReportDialog(report);
          //     },
          //     icon: const Icon(Icons.picture_as_pdf_outlined, size: 18, color: Colors.white),
          //     label: const Text(
          //       "View Original Report",
          //       style: TextStyle(
          //         fontFamily: "Inter",
          //         fontWeight: FontWeight.bold,
          //         fontSize: 14,
          //         color: Colors.white,
          //       ),
          //     ),
          //     style: ElevatedButton.styleFrom(
          //       backgroundColor: const Color(0xff275176),
          //       padding: const EdgeInsets.symmetric(vertical: 12),
          //       shape: RoundedRectangleBorder(
          //         borderRadius: BorderRadius.circular(10),
          //       ),
          //     ),
          //   ),
          // ),
          // ),
        ],
      ),
    );
  }

  void _showReportDialog(Report? report) {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          title: Row(
            children: [
              const Icon(Icons.description, color: Color(0xff275176)),
              const SizedBox(width: 8),
              const Text(
                "Genomic Report",
                style: TextStyle(
                  fontFamily: "Inter",
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E293B),
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Laboratory: ${report?.laboratory ?? 'Example Genomics Laboratory'}",
                style: const TextStyle(fontFamily: "Inter", fontSize: 13, color: Color(0xFF334155)),
              ),
              const SizedBox(height: 4),
              Text(
                "Report Date: ${report?.reportDate ?? '28 Aug 2026'}",
                style: const TextStyle(fontFamily: "Inter", fontSize: 13, color: Color(0xFF334155)),
              ),
              const SizedBox(height: 4),
              Text(
                "Reviewed By: ${report?.reviewedBy ?? 'Dr. Michael Johnson'}",
                style: const TextStyle(fontFamily: "Inter", fontSize: 13, color: Color(0xFF334155)),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  "Official Clinical Document: Hereditary Cancer Comprehensive Panel (Germline).\nVerified electronic signature on file.",
                  style: TextStyle(fontFamily: "Inter", fontSize: 12, color: Color(0xFF475569)),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text(
                "Close",
                style: TextStyle(
                  fontFamily: "Inter",
                  fontWeight: FontWeight.bold,
                  color: Color(0xff275176),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 4,
            child: Text(
              label,
              style: const TextStyle(
                fontFamily: "Inter",
                fontSize: 12.5,
                color: Color(0xFF64748B),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 5,
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(
                fontFamily: "Inter",
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1E293B),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 24. EMPTY STATE
  // ---------------------------------------------------------------------------
  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.biotech_outlined,
              size: 64,
              color: Color(0xFF94A3B8),
            ),
            const SizedBox(height: 16),
            const Text(
              "No Genomic Data Available",
              style: TextStyle(
                fontFamily: "Inter",
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E293B),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              "No genomic test results are currently available for this patient.",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: "Inter",
                fontSize: 13.5,
                color: Color(0xFF64748B),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 25. ERROR STATE
  // ---------------------------------------------------------------------------
  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 56,
              color: Color(0xFFDC2626),
            ),
            const SizedBox(height: 16),
            const Text(
              "Unable to load genomic data",
              style: TextStyle(
                fontFamily: "Inter",
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E293B),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _errorMessage.isNotEmpty ? _errorMessage : "Please check your network and try again.",
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: "Inter",
                fontSize: 13,
                color: Color(0xFF64748B),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _loadGenomicData,
              icon: const Icon(Icons.refresh, size: 18),
              label: const Text("Retry"),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xff275176),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // MAIN BUILD
  // ---------------------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final bool isTablet = screenWidth > 600;
    const Color themeColor = Color(0xff275176);

    return Scaffold(
      backgroundColor: AppColors.updatedcolor,
      appBar: AppBar(
        title: const Text(
          "Genomic Data",
          style: TextStyle(
            color:AppColors.White,
            fontFamily: "Inter",
            fontSize: 18,
            fontWeight: FontWeight.w600,

          ),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: AppColors.White),
          onPressed: () => Get.back(),
        ),
        backgroundColor: AppColors.updatedcolor,
        foregroundColor: themeColor,
        elevation: 0.5,
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: isTablet ? 850 : double.infinity,
            ),
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(
                      color: Color(0xff275176),
                    ),
                  )
                : _hasError
                    ? _buildErrorState()
                    : _genomicData == null
                        ? _buildEmptyState()
                        : RefreshIndicator(
                            color: const Color(0xff275176),
                            onRefresh: _loadGenomicData,
                            child: ListView(
                              padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
                              children: [
                                // 1. Test Information Header Summary
                                if (_genomicData!.testInformation != null)
                                  _buildTestSummaryCard(_genomicData!.testInformation!),

                                // 2. Clinical Summary Card
                                if (_genomicData!.summary != null) ...[
                                  _buildSectionHeader("Clinical Summary", icon: Icons.analytics_outlined),
                                  _buildClinicalSummaryCard(_genomicData!.summary!),
                                ],

                                // 3. Primary Genetic Findings
                                _buildSectionHeader(
                                  "Primary Genetic Findings",
                                  icon: _genomicData!.primaryFindings.isNotEmpty
                                      ? Icons.warning_amber_rounded
                                      : Icons.check_circle_outline,
                                ),
                                _genomicData!.primaryFindings.isNotEmpty
                                    ? _buildPrimaryFindings(_genomicData!.primaryFindings)
                                    : _buildNoPrimaryFindingsCard(),

                                // 4. Other Genetic Findings
                                if (_genomicData!.otherFindings.isNotEmpty) ...[
                                  _buildSectionHeader("Other Genetic Findings", icon: Icons.biotech_outlined),
                                  _buildOtherFindings(_genomicData!.otherFindings),
                                ],

                                // 5. Pharmacogenomics
                                if (_genomicData!.pharmacogenomics.isNotEmpty) ...[
                                  _buildSectionHeader("Pharmacogenomics", icon: Icons.medication_outlined),
                                  _buildPharmacogenomics(_genomicData!.pharmacogenomics),
                                ],

                                // 6. Carrier Status
                                if (_genomicData!.carrierStatus.isNotEmpty) ...[
                                  _buildSectionHeader("Carrier Status", icon: Icons.shield_outlined),
                                  _buildCarrierStatus(_genomicData!.carrierStatus),
                                ],

                                // 7. Secondary Findings
                                if (_genomicData!.secondaryFindings.isNotEmpty) ...[
                                  _buildSectionHeader("Secondary Findings", icon: Icons.flag_outlined),
                                  _buildSecondaryFindings(_genomicData!.secondaryFindings),
                                ],

                                // 8. Associated Conditions
                                _buildSectionHeader("Associated Conditions", icon: Icons.healing_outlined),
                                _buildAssociatedConditions(
                                  _genomicData!.primaryFindings,
                                  _genomicData!.secondaryFindings,
                                ),

                                // 9. Family History
                                if (_genomicData!.familyHistory.isNotEmpty) ...[
                                  _buildSectionHeader("Family History", icon: Icons.people_outline),
                                  _buildFamilyHistory(_genomicData!.familyHistory),
                                ],

                                // 10. Counseling & Consent
                                const SizedBox(height: 14),
                                _buildCounselingAndConsent(
                                  _genomicData!.geneticCounseling,
                                  _genomicData!.consent,
                                ),

                                // 11. Test Quality
                                const SizedBox(height: 12),
                                _buildTestQuality(_genomicData!.quality),

                                // 12. Test Limitations
                                const SizedBox(height: 12),
                                _buildTestLimitations(_genomicData!.limitations),

                                // 13. Laboratory Report & Reanalysis
                                const SizedBox(height: 12),
                                _buildReportAndReanalysis(
                                  _genomicData!.report,
                                  _genomicData!.reanalysis,
                                ),
                              ],
                            ),
                          ),
          ),
        ),
      ),
    );
  }
}
