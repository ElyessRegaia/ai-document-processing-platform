export interface AnalysisSummary {
  processed: number;
  classified: number;
  matched: number;
  auto_validated: number;
}

export interface ExtractedField {
  value: unknown;
  confidence: number;
  needs_manual_input: boolean;
}

export interface DocumentAnalysisResult {
  file_name: string;
  classification: {
    document_type: string;
    family: string;
    confidence: number;
    matched_keywords: string[];
  };
  extracted_fields: {
    fields: Record<string, ExtractedField>;
    completeness_score: number;
    missing_fields: string[];
  };
  matching: {
    matched: boolean;
    method: string | null;
    confidence: number;
    employee_matricule: string | null;
    employee_name: string | null;
  };
  text_preview: string;
  status: 'auto_validated' | 'pending_validation';
}

export interface DocumentAnalysisResponse {
  summary: AnalysisSummary;
  results: DocumentAnalysisResult[];
}
