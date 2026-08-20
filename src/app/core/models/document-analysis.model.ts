export interface AnalysisSummary {
  processed: number;
  classified: number;
  matched: number;
  pending_validation: number;
  approved: number;
  rejected: number;
}

export interface ExtractedField {
  value: unknown;
  confidence: number;
  needs_manual_input: boolean;
}

export interface DocumentAnalysisResult {
  document_id?: number;
  dossier_id?: number;
  persisted?: boolean;
  persistence_message?: string;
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
  text_extraction: {
    method: string;
    confidence: number;
    page_count: number;
    ocr_page_count: number;
    requires_review: boolean;
    warnings: string[];
  };
  full_text: string;
  text_preview: string;
  status: 'pending_validation' | 'approved' | 'rejected';
}

export interface DocumentAnalysisResponse {
  summary: AnalysisSummary;
  results: DocumentAnalysisResult[];
  stored?: number;
}
