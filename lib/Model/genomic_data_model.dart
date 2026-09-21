class GenomicDataResponse {
  final GenomicData? genomicData;

  GenomicDataResponse({this.genomicData});

  factory GenomicDataResponse.fromJson(Map<String, dynamic> json) {
    return GenomicDataResponse(
      genomicData: json['genomic_data'] != null
          ? GenomicData.fromJson(json['genomic_data'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'genomic_data': genomicData?.toJson(),
    };
  }
}

class GenomicData {
  final TestInformation? testInformation;
  final ClinicalSummary? summary;
  final List<VariantFinding> primaryFindings;
  final List<OtherFinding> otherFindings;
  final List<CarrierStatus> carrierStatus;
  final List<Pharmacogenomics> pharmacogenomics;
  final List<SecondaryFinding> secondaryFindings;
  final List<FamilyHistory> familyHistory;
  final GeneticCounseling? geneticCounseling;
  final Consent? consent;
  final Quality? quality;
  final List<String> limitations;
  final Report? report;
  final Reanalysis? reanalysis;

  GenomicData({
    this.testInformation,
    this.summary,
    this.primaryFindings = const [],
    this.otherFindings = const [],
    this.carrierStatus = const [],
    this.pharmacogenomics = const [],
    this.secondaryFindings = const [],
    this.familyHistory = const [],
    this.geneticCounseling,
    this.consent,
    this.quality,
    this.limitations = const [],
    this.report,
    this.reanalysis,
  });

  factory GenomicData.fromJson(Map<String, dynamic> json) {
    return GenomicData(
      testInformation: json['test_information'] != null
          ? TestInformation.fromJson(json['test_information'])
          : null,
      summary: json['summary'] != null
          ? ClinicalSummary.fromJson(json['summary'])
          : null,
      primaryFindings: (json['primary_findings'] as List<dynamic>?)
              ?.map((e) => VariantFinding.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      otherFindings: (json['other_findings'] as List<dynamic>?)
              ?.map((e) => OtherFinding.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      carrierStatus: (json['carrier_status'] as List<dynamic>?)
              ?.map((e) => CarrierStatus.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      pharmacogenomics: (json['pharmacogenomics'] as List<dynamic>?)
              ?.map((e) => Pharmacogenomics.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      secondaryFindings: (json['secondary_findings'] as List<dynamic>?)
              ?.map((e) => SecondaryFinding.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      familyHistory: (json['family_history'] as List<dynamic>?)
              ?.map((e) => FamilyHistory.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      geneticCounseling: json['genetic_counseling'] != null
          ? GeneticCounseling.fromJson(json['genetic_counseling'])
          : null,
      consent:
          json['consent'] != null ? Consent.fromJson(json['consent']) : null,
      quality:
          json['quality'] != null ? Quality.fromJson(json['quality']) : null,
      limitations: (json['limitations'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      report: json['report'] != null ? Report.fromJson(json['report']) : null,
      reanalysis: json['reanalysis'] != null
          ? Reanalysis.fromJson(json['reanalysis'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'test_information': testInformation?.toJson(),
      'summary': summary?.toJson(),
      'primary_findings': primaryFindings.map((e) => e.toJson()).toList(),
      'other_findings': otherFindings.map((e) => e.toJson()).toList(),
      'carrier_status': carrierStatus.map((e) => e.toJson()).toList(),
      'pharmacogenomics': pharmacogenomics.map((e) => e.toJson()).toList(),
      'secondary_findings': secondaryFindings.map((e) => e.toJson()).toList(),
      'family_history': familyHistory.map((e) => e.toJson()).toList(),
      'genetic_counseling': geneticCounseling?.toJson(),
      'consent': consent?.toJson(),
      'quality': quality?.toJson(),
      'limitations': limitations,
      'report': report?.toJson(),
      'reanalysis': reanalysis?.toJson(),
    };
  }
}

class TestInformation {
  final String testName;
  final String testType;
  final String testCategory;
  final String sampleType;
  final String testDate;
  final String reportDate;
  final String reportStatus;
  final String laboratory;

  TestInformation({
    this.testName = '',
    this.testType = '',
    this.testCategory = '',
    this.sampleType = '',
    this.testDate = '',
    this.reportDate = '',
    this.reportStatus = '',
    this.laboratory = '',
  });

  factory TestInformation.fromJson(Map<String, dynamic> json) {
    return TestInformation(
      testName: json['test_name'] ?? '',
      testType: json['test_type'] ?? '',
      testCategory: json['test_category'] ?? '',
      sampleType: json['sample_type'] ?? '',
      testDate: json['test_date'] ?? '',
      reportDate: json['report_date'] ?? '',
      reportStatus: json['report_status'] ?? '',
      laboratory: json['laboratory'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'test_name': testName,
      'test_type': testType,
      'test_category': testCategory,
      'sample_type': sampleType,
      'test_date': testDate,
      'report_date': reportDate,
      'report_status': reportStatus,
      'laboratory': laboratory,
    };
  }
}

class ClinicalSummary {
  final String overallResult;
  final int clinicallySignificantFindings;
  final int pathogenic;
  final int likelyPathogenic;
  final int vus;
  final int carrierFindings;
  final int pharmacogenomicFindings;
  final int secondaryFindings;

  ClinicalSummary({
    this.overallResult = '',
    this.clinicallySignificantFindings = 0,
    this.pathogenic = 0,
    this.likelyPathogenic = 0,
    this.vus = 0,
    this.carrierFindings = 0,
    this.pharmacogenomicFindings = 0,
    this.secondaryFindings = 0,
  });

  factory ClinicalSummary.fromJson(Map<String, dynamic> json) {
    return ClinicalSummary(
      overallResult: json['overall_result'] ?? '',
      clinicallySignificantFindings:
          json['clinically_significant_findings'] ?? 0,
      pathogenic: json['pathogenic'] ?? 0,
      likelyPathogenic: json['likely_pathogenic'] ?? 0,
      vus: json['vus'] ?? 0,
      carrierFindings: json['carrier_findings'] ?? 0,
      pharmacogenomicFindings: json['pharmacogenomic_findings'] ?? 0,
      secondaryFindings: json['secondary_findings'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'overall_result': overallResult,
      'clinically_significant_findings': clinicallySignificantFindings,
      'pathogenic': pathogenic,
      'likely_pathogenic': likelyPathogenic,
      'vus': vus,
      'carrier_findings': carrierFindings,
      'pharmacogenomic_findings': pharmacogenomicFindings,
      'secondary_findings': secondaryFindings,
    };
  }
}

class AcmgEvidenceItem {
  final String code;
  final String strength;
  final String description;

  AcmgEvidenceItem({
    required this.code,
    required this.strength,
    required this.description,
  });

  factory AcmgEvidenceItem.fromJson(Map<String, dynamic> json) {
    return AcmgEvidenceItem(
      code: json['code'] ?? '',
      strength: json['strength'] ?? '',
      description: json['description'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'code': code,
      'strength': strength,
      'description': description,
    };
  }
}

class VariantFinding {
  final String gene;
  final String geneDescription;
  final String variant;
  final String proteinChange;
  final String chromosome;
  final dynamic position;
  final String variantType;
  final String molecularConsequence;
  final String zygosity;
  final String origin;
  final String genomeBuild;
  final String classification;
  final String classificationSystem;
  final String clinicalActionability;
  final String associatedCondition;
  final String inheritance;
  final String clinicalInterpretation;
  final List<AcmgEvidenceItem> acmgEvidence;

  VariantFinding({
    this.gene = '',
    this.geneDescription = '',
    this.variant = '',
    this.proteinChange = '',
    this.chromosome = '',
    this.position = '',
    this.variantType = '',
    this.molecularConsequence = '',
    this.zygosity = '',
    this.origin = '',
    this.genomeBuild = 'GRCh38',
    this.classification = '',
    this.classificationSystem = 'ACMG/AMP',
    this.clinicalActionability = '',
    this.associatedCondition = '',
    this.inheritance = '',
    this.clinicalInterpretation = '',
    this.acmgEvidence = const [],
  });

  factory VariantFinding.fromJson(Map<String, dynamic> json) {
    List<AcmgEvidenceItem> evidence = [];
    if (json['acmg_evidence'] != null) {
      evidence = (json['acmg_evidence'] as List<dynamic>)
          .map((e) => AcmgEvidenceItem.fromJson(e as Map<String, dynamic>))
          .toList();
    } else {
      // Default evidence if not supplied directly in mock JSON
      evidence = [
        AcmgEvidenceItem(
          code: 'PVS1',
          strength: 'Very Strong',
          description:
              'Null variant with established loss-of-function mechanism.',
        ),
        AcmgEvidenceItem(
          code: 'PM2',
          strength: 'Moderate',
          description: 'Absent or extremely rare in population databases.',
        ),
        AcmgEvidenceItem(
          code: 'PP3',
          strength: 'Supporting',
          description:
              'Computational and/or functional evidence supports a deleterious effect.',
        ),
      ];
    }

    return VariantFinding(
      gene: json['gene'] ?? '',
      geneDescription: json['gene_description'] ??
          (json['gene'] == 'BRCA1' ? 'BRCA1 DNA Repair Associated' : ''),
      variant: json['variant'] ?? '',
      proteinChange: json['protein_change'] ?? '',
      chromosome: json['chromosome']?.toString() ?? '',
      position: json['position'] ?? '',
      variantType: json['variant_type'] ?? '',
      molecularConsequence: json['molecular_consequence'] ?? '',
      zygosity: json['zygosity'] ?? '',
      origin: json['origin'] ?? '',
      genomeBuild: json['genome_build'] ?? 'GRCh38',
      classification: json['classification'] ?? '',
      classificationSystem: json['classification_system'] ?? 'ACMG/AMP',
      clinicalActionability: json['clinical_actionability'] ?? '',
      associatedCondition: json['associated_condition'] ?? '',
      inheritance: json['inheritance'] ?? '',
      clinicalInterpretation: json['clinical_interpretation'] ?? '',
      acmgEvidence: evidence,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'gene': gene,
      'gene_description': geneDescription,
      'variant': variant,
      'protein_change': proteinChange,
      'chromosome': chromosome,
      'position': position,
      'variant_type': variantType,
      'molecular_consequence': molecularConsequence,
      'zygosity': zygosity,
      'origin': origin,
      'genome_build': genomeBuild,
      'classification': classification,
      'classification_system': classificationSystem,
      'clinical_actionability': clinicalActionability,
      'associated_condition': associatedCondition,
      'inheritance': inheritance,
      'clinical_interpretation': clinicalInterpretation,
      'acmg_evidence': acmgEvidence.map((e) => e.toJson()).toList(),
    };
  }
}

class OtherFinding {
  final String gene;
  final String variant;
  final String classification;
  final String zygosity;
  final String associatedCondition;
  final String clinicalSignificance;

  OtherFinding({
    this.gene = '',
    this.variant = '',
    this.classification = '',
    this.zygosity = '',
    this.associatedCondition = '',
    this.clinicalSignificance = '',
  });

  factory OtherFinding.fromJson(Map<String, dynamic> json) {
    return OtherFinding(
      gene: json['gene'] ?? '',
      variant: json['variant'] ?? '',
      classification: json['classification'] ?? '',
      zygosity: json['zygosity'] ?? '',
      associatedCondition: json['associated_condition'] ??
          (json['gene'] == 'PALB2'
              ? 'Hereditary Breast and Pancreatic Cancer'
              : json['gene'] == 'ATM'
                  ? 'Ataxia-Telangiectasia / Breast Cancer Susceptibility'
                  : json['gene'] == 'CHEK2'
                      ? 'Li-Fraumeni-like / Breast Cancer Susceptibility'
                      : ''),
      clinicalSignificance: json['clinical_significance'] ??
          (json['classification'] == 'Likely Pathogenic'
              ? 'Clinically Significant'
              : 'Uncertain Significance'),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'gene': gene,
      'variant': variant,
      'classification': classification,
      'zygosity': zygosity,
      'associated_condition': associatedCondition,
      'clinical_significance': clinicalSignificance,
    };
  }
}

class CarrierStatus {
  final String gene;
  final String variant;
  final String condition;
  final String classification;
  final String zygosity;
  final String status;
  final String explanation;

  CarrierStatus({
    this.gene = '',
    this.variant = '',
    this.condition = '',
    this.classification = '',
    this.zygosity = '',
    this.status = 'Carrier',
    this.explanation =
        'Carrier status identified. This finding alone does not establish a diagnosis of cystic fibrosis.',
  });

  factory CarrierStatus.fromJson(Map<String, dynamic> json) {
    return CarrierStatus(
      gene: json['gene'] ?? '',
      variant: json['variant'] ?? '',
      condition: json['condition'] ?? '',
      classification: json['classification'] ?? '',
      zygosity: json['zygosity'] ?? '',
      status: json['status'] ?? 'Carrier',
      explanation: json['explanation'] ??
          'Carrier status identified. This finding alone does not establish a diagnosis of cystic fibrosis.',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'gene': gene,
      'variant': variant,
      'condition': condition,
      'classification': classification,
      'zygosity': zygosity,
      'status': status,
      'explanation': explanation,
    };
  }
}

class Pharmacogenomics {
  final String gene;
  final String genotype;
  final String phenotype;
  final String medication;
  final String clinicalImplication;

  Pharmacogenomics({
    this.gene = '',
    this.genotype = '',
    this.phenotype = '',
    this.medication = '',
    this.clinicalImplication = '',
  });

  factory Pharmacogenomics.fromJson(Map<String, dynamic> json) {
    return Pharmacogenomics(
      gene: json['gene'] ?? '',
      genotype: json['genotype'] ?? '',
      phenotype: json['phenotype'] ?? '',
      medication: json['medication'] ?? '',
      clinicalImplication: json['clinical_implication'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'gene': gene,
      'genotype': genotype,
      'phenotype': phenotype,
      'medication': medication,
      'clinical_implication': clinicalImplication,
    };
  }
}

class SecondaryFinding {
  final String gene;
  final String variant;
  final String classification;
  final String condition;
  final String inheritance;
  final String actionability;

  SecondaryFinding({
    this.gene = '',
    this.variant = '',
    this.classification = '',
    this.condition = '',
    this.inheritance = '',
    this.actionability = 'Actionable',
  });

  factory SecondaryFinding.fromJson(Map<String, dynamic> json) {
    return SecondaryFinding(
      gene: json['gene'] ?? '',
      variant: json['variant'] ?? '',
      classification: json['classification'] ?? '',
      condition: json['condition'] ?? '',
      inheritance: json['inheritance'] ?? '',
      actionability: json['actionability'] ?? 'Actionable',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'gene': gene,
      'variant': variant,
      'classification': classification,
      'condition': condition,
      'inheritance': inheritance,
      'actionability': actionability,
    };
  }
}

class FamilyHistory {
  final String relationship;
  final String condition;
  final int ageAtDiagnosis;
  final String? knownGene;

  FamilyHistory({
    this.relationship = '',
    this.condition = '',
    this.ageAtDiagnosis = 0,
    this.knownGene,
  });

  factory FamilyHistory.fromJson(Map<String, dynamic> json) {
    return FamilyHistory(
      relationship: json['relationship'] ?? '',
      condition: json['condition'] ?? '',
      ageAtDiagnosis: json['age_at_diagnosis'] ?? 0,
      knownGene: json['known_gene'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'relationship': relationship,
      'condition': condition,
      'age_at_diagnosis': ageAtDiagnosis,
      if (knownGene != null) 'known_gene': knownGene,
    };
  }
}

class GeneticCounseling {
  final bool preTestCounseling;
  final bool postTestCounseling;
  final String counselor;
  final String postTestCounselingDate;
  final bool familyTestingDiscussed;
  final bool followUpRecommended;

  GeneticCounseling({
    this.preTestCounseling = true,
    this.postTestCounseling = true,
    this.counselor = '',
    this.postTestCounselingDate = '2026-08-30',
    this.familyTestingDiscussed = true,
    this.followUpRecommended = true,
  });

  factory GeneticCounseling.fromJson(Map<String, dynamic> json) {
    return GeneticCounseling(
      preTestCounseling: json['pre_test_counseling'] ?? true,
      postTestCounseling: json['post_test_counseling'] ?? true,
      counselor: json['counselor'] ?? '',
      postTestCounselingDate: json['post_test_counseling_date'] ?? '2026-08-30',
      familyTestingDiscussed: json['family_testing_discussed'] ?? true,
      followUpRecommended: json['follow_up_recommended'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'pre_test_counseling': preTestCounseling,
      'post_test_counseling': postTestCounseling,
      'counselor': counselor,
      'post_test_counseling_date': postTestCounselingDate,
      'family_testing_discussed': familyTestingDiscussed,
      'follow_up_recommended': followUpRecommended,
    };
  }
}

class Consent {
  final bool geneticTesting;
  final bool secondaryFindings;
  final bool research;
  final bool dataSharing;
  final String consentDate;

  Consent({
    this.geneticTesting = true,
    this.secondaryFindings = true,
    this.research = false,
    this.dataSharing = true,
    this.consentDate = '',
  });

  factory Consent.fromJson(Map<String, dynamic> json) {
    return Consent(
      geneticTesting: json['genetic_testing'] ?? true,
      secondaryFindings: json['secondary_findings'] ?? true,
      research: json['research'] ?? false,
      dataSharing: json['data_sharing'] ?? true,
      consentDate: json['consent_date'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'genetic_testing': geneticTesting,
      'secondary_findings': secondaryFindings,
      'research': research,
      'data_sharing': dataSharing,
      'consent_date': consentDate,
    };
  }
}

class Quality {
  final String overallQc;
  final String sampleQuality;
  final String sequencingQuality;
  final String meanCoverage;
  final String targetCoverage20x;

  Quality({
    this.overallQc = 'PASS',
    this.sampleQuality = 'PASS',
    this.sequencingQuality = 'PASS',
    this.meanCoverage = '850x',
    this.targetCoverage20x = '99.2%',
  });

  factory Quality.fromJson(Map<String, dynamic> json) {
    return Quality(
      overallQc: json['overall_qc'] ?? 'PASS',
      sampleQuality: json['sample_quality'] ?? 'PASS',
      sequencingQuality: json['sequencing_quality'] ?? 'PASS',
      meanCoverage: json['mean_coverage'] ?? '',
      targetCoverage20x: json['target_coverage_20x'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'overall_qc': overallQc,
      'sample_quality': sampleQuality,
      'sequencing_quality': sequencingQuality,
      'mean_coverage': meanCoverage,
      'target_coverage_20x': targetCoverage20x,
    };
  }
}

class Report {
  final String status;
  final String reportDate;
  final String laboratory;
  final String reviewedBy;
  final bool originalReportAvailable;

  Report({
    this.status = 'Final',
    this.reportDate = '',
    this.laboratory = '',
    this.reviewedBy = '',
    this.originalReportAvailable = true,
  });

  factory Report.fromJson(Map<String, dynamic> json) {
    return Report(
      status: json['status'] ?? 'Final',
      reportDate: json['report_date'] ?? '',
      laboratory: json['laboratory'] ?? '',
      reviewedBy: json['reviewed_by'] ?? '',
      originalReportAvailable: json['original_report_available'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'status': status,
      'report_date': reportDate,
      'laboratory': laboratory,
      'reviewed_by': reviewedBy,
      'original_report_available': originalReportAvailable,
    };
  }
}

class Reanalysis {
  final bool available;
  final String lastReviewed;
  final String nextReview;
  final String? previousClassification;
  final String? currentClassification;

  Reanalysis({
    this.available = true,
    this.lastReviewed = '',
    this.nextReview = '',
    this.previousClassification,
    this.currentClassification,
  });

  factory Reanalysis.fromJson(Map<String, dynamic> json) {
    return Reanalysis(
      available: json['available'] ?? true,
      lastReviewed: json['last_reviewed'] ?? '',
      nextReview: json['next_review'] ?? '',
      previousClassification: json['previous_classification'] ?? 'Likely Benign',
      currentClassification: json['current_classification'] ?? 'Variant of Uncertain Significance',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'available': available,
      'last_reviewed': lastReviewed,
      'next_review': nextReview,
      if (previousClassification != null)
        'previous_classification': previousClassification,
      if (currentClassification != null)
        'current_classification': currentClassification,
    };
  }
}
