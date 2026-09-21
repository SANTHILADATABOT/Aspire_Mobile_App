import 'dart:async';
import 'package:flutter/foundation.dart';
import '../Model/genomic_data_model.dart';

class GenomicController {
  // Static mock JSON representing normal / negative clinical genomic results for a healthy person
  static const Map<String, dynamic> mockGenomicJson = {
    "genomic_data": {
      "test_information": {
        "test_name": "Comprehensive Health & Wellness Genomic Screen",
        "test_type": "Targeted Gene Panel",
        "test_category": "Germline",
        "sample_type": "Peripheral Blood",
        "test_date": "2026-08-15",
        "report_date": "2026-08-28",
        "report_status": "Final",
        "laboratory": "Aspire Genomics Laboratory"
      },
      "summary": {
        "overall_result": "Negative",
        "clinically_significant_findings": 0,
        "pathogenic": 0,
        "likely_pathogenic": 0,
        "vus": 0,
        "carrier_findings": 0,
        "pharmacogenomic_findings": 2,
        "secondary_findings": 0
      },
      "primary_findings": [],
      "other_findings": [],
      "carrier_status": [
        {
          "gene": "CFTR",
          "variant": "Negative for tested pathogenic variants",
          "condition": "Cystic Fibrosis",
          "classification": "Negative",
          "zygosity": "Homozygous Wild-Type",
          "status": "Non-Carrier",
          "explanation":
              "No pathogenic carrier variants were identified. Patient is not an identified carrier for tested autosomal recessive conditions."
        }
      ],
      "pharmacogenomics": [
        {
          "gene": "CYP2C19",
          "genotype": "*1/*1",
          "phenotype": "Normal Metabolizer",
          "medication": "Clopidogrel / PPIs",
          "clinical_implication":
              "Normal conversion of clopidogrel to its active metabolite. Standard dosing recommendations apply."
        },
        {
          "gene": "DPYD",
          "genotype": "*1/*1",
          "phenotype": "Normal Metabolizer",
          "medication": "Fluoropyrimidines",
          "clinical_implication":
              "Normal risk of fluoropyrimidine-related toxicity. Standard dosing recommendations apply."
        }
      ],
      "secondary_findings": [],
      "family_history": [
        {
          "relationship": "Father",
          "condition": "Hypertension",
          "age_at_diagnosis": 62
        }
      ],
      "genetic_counseling": {
        "pre_test_counseling": true,
        "post_test_counseling": true,
        "counselor": "Jennifer Smith, MS, CGC",
        "post_test_counseling_date": "2026-08-30",
        "family_testing_discussed": false,
        "follow_up_recommended": false
      },
      "consent": {
        "genetic_testing": true,
        "secondary_findings": true,
        "research": false,
        "data_sharing": true,
        "consent_date": "2026-08-10"
      },
      "quality": {
        "overall_qc": "PASS",
        "sample_quality": "PASS",
        "sequencing_quality": "PASS",
        "mean_coverage": "850x",
        "target_coverage_20x": "99.8%"
      },
      "limitations": [
        "Variants outside regions covered by the assay may not be detected.",
        "Some complex structural variants or deep intronic mutations may not be reliably detected.",
        "Low-level mosaicism may not be detected.",
        "A negative result significantly reduces but does not completely eliminate the possibility of a genetic condition.",
        "Variant classifications may evolve as new medical literature and population data emerge.",
        "Clinical interpretation should always be correlated with the patient's individual clinical history."
      ],
      "report": {
        "status": "Final",
        "report_date": "2026-08-28",
        "laboratory": "Aspire Genomics Laboratory",
        "reviewed_by": "Dr. Michael Johnson",
        "original_report_available": true
      },
      "reanalysis": {
        "available": true,
        "last_reviewed": "2026-08-28",
        "next_review": "2028-08-28",
        "previous_classification": "Negative / Benign",
        "current_classification": "Negative / Benign"
      }
    }
  };

  /// Fetches genomic data for a specific patient/user
  Future<GenomicData?> fetchGenomicData(String userId) async {
    try {
      // Simulate network latency for realistic clinical loading experience
      await Future.delayed(const Duration(milliseconds: 600));

      // In the future when the hospital API is active, replace with:
      // final response = await http.get(Uri.parse('$root/genomics/$userId'));
      // final data = json.decode(response.body);

      final response = GenomicDataResponse.fromJson(mockGenomicJson);
      return response.genomicData;
    } catch (e) {
      debugPrint("Error fetching genomic data: $e");
      rethrow;
    }
  }
}
