import 'package:azpire_new/utils/app_color.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../Model/genomic_data_model.dart';

class VariantDetailScreen extends StatefulWidget {
  final VariantFinding variant;

  const VariantDetailScreen({
    Key? key,
    required this.variant,
  }) : super(key: key);

  @override
  State<VariantDetailScreen> createState() => _VariantDetailScreenState();
}

class _VariantDetailScreenState extends State<VariantDetailScreen> {
  bool _isAcmgExpanded = false;

  Color _getClassificationBadgeColor(String classification) {
    switch (classification.toLowerCase().trim()) {
      case 'pathogenic':
        return const Color(0xFFDC2626); // Calm clinical red
      case 'likely pathogenic':
        return const Color(0xFFD97706); // Clinical amber
      case 'variant of uncertain significance':
      case 'vus':
        return const Color(0xFF475569); // Slate / neutral
      case 'likely benign':
      case 'benign':
        return const Color(0xFF16A34A); // Clinical green
      default:
        return const Color(0xFF2563EB); // Slate blue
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

  Widget _buildFieldRow(String label, String value, {bool isLast = false}) {
    if (value.trim().isEmpty) return const SizedBox.shrink();
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 4,
                child: Text(
                  label,
                  style: const TextStyle(
                    fontFamily: "Inter",
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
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
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1E293B),
                  ),
                ),
              ),
            ],
          ),
        ),
        if (!isLast)
          Divider(
            height: 1,
            thickness: 1,
            color: Colors.grey.shade100,
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final bool isTablet = screenWidth > 600;
    const Color themeColor = AppColors.White;

    final String classification = widget.variant.classification;
    final Color badgeColor = _getClassificationBadgeColor(classification);
    final Color badgeBg = _getClassificationBgColor(classification);

    return Scaffold(
      backgroundColor: AppColors.updatedcolor,
      appBar: AppBar(
        title: const Text(
          "Variant Details",
          style: TextStyle(
            fontFamily: "Inter",
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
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
            child: ListView(
              padding: const EdgeInsets.all(16.0),
              children: [
                // Top Gene Header Card
                Container(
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
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE8EFFF),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(
                              Icons.biotech_rounded,
                              color: Color(0xFF0F3661),
                              size: 26,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  widget.variant.gene,
                                  style: const TextStyle(
                                    fontFamily: "Inter",
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF1E293B),
                                  ),
                                ),
                                if (widget.variant.geneDescription.isNotEmpty)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 2),
                                    child: Text(
                                      widget.variant.geneDescription,
                                      style: const TextStyle(
                                        fontFamily: "Inter",
                                        fontSize: 13,
                                        color: Color(0xFF64748B),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: badgeBg,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: badgeColor.withOpacity(0.3),
                              ),
                            ),
                            child: Text(
                              classification,
                              style: TextStyle(
                                fontFamily: "Inter",
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: badgeColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: Text(
                          widget.variant.variant,
                          style: const TextStyle(
                            fontFamily: "Inter",
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF334155),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Molecular & Genomic Identifiers Card
                Container(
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
                        "Genomic & Molecular Details",
                        style: TextStyle(
                          fontFamily: "Inter",
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1E293B),
                        ),
                      ),
                      const SizedBox(height: 6),
                      _buildFieldRow("Protein Change", widget.variant.proteinChange),
                      _buildFieldRow("Chromosome", widget.variant.chromosome),
                      _buildFieldRow("Genomic Position", widget.variant.position.toString()),
                      _buildFieldRow("Genome Build", widget.variant.genomeBuild),
                      _buildFieldRow("Variant Type", widget.variant.variantType),
                      _buildFieldRow("Molecular Consequence", widget.variant.molecularConsequence),
                      _buildFieldRow("Zygosity", widget.variant.zygosity),
                      _buildFieldRow("Origin", widget.variant.origin, isLast: true),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Clinical Classification & Actionability Card
                Container(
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
                        "Clinical Classification",
                        style: TextStyle(
                          fontFamily: "Inter",
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1E293B),
                        ),
                      ),
                      const SizedBox(height: 6),
                      _buildFieldRow("Classification", widget.variant.classification),
                      _buildFieldRow("Classification System", widget.variant.classificationSystem),
                      _buildFieldRow("Clinical Actionability", widget.variant.clinicalActionability),
                      _buildFieldRow("Associated Condition", widget.variant.associatedCondition),
                      _buildFieldRow("Inheritance", widget.variant.inheritance, isLast: true),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Clinical Interpretation Card
                if (widget.variant.clinicalInterpretation.isNotEmpty) ...[
                  Container(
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
                          "Clinical Interpretation",
                          style: TextStyle(
                            fontFamily: "Inter",
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1E293B),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          widget.variant.clinicalInterpretation,
                          style: const TextStyle(
                            fontFamily: "Inter",
                            fontSize: 13.5,
                            color: Color(0xFF334155),
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                ],

                // ACMG Evidence (Expandable)
                Container(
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
                      initiallyExpanded: _isAcmgExpanded,
                      onExpansionChanged: (val) {
                        setState(() {
                          _isAcmgExpanded = val;
                        });
                      },
                      tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      title: const Text(
                        "ACMG Evidence",
                        style: TextStyle(
                          fontFamily: "Inter",
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1E293B),
                        ),
                      ),
                      subtitle: Text(
                        "${widget.variant.acmgEvidence.length} criteria met",
                        style: const TextStyle(
                          fontFamily: "Inter",
                          fontSize: 12,
                          color: Color(0xFF64748B),
                        ),
                      ),
                      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      children: widget.variant.acmgEvidence.map((evidence) {
                        return Container(
                          margin: const EdgeInsets.only(top: 8),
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
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF0F3661),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      evidence.code,
                                      style: const TextStyle(
                                        fontFamily: "Inter",
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    evidence.strength,
                                    style: const TextStyle(
                                      fontFamily: "Inter",
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF1E293B),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                evidence.description,
                                style: const TextStyle(
                                  fontFamily: "Inter",
                                  fontSize: 12.5,
                                  color: Color(0xFF475569),
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
