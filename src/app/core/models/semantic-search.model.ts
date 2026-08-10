export interface SemanticSearchRequest {
  query: string;
  topK: number;
  minScore: number;
  documentType?: string;
  employeeId?: string;
}

export interface SemanticSearchResult {
  rank: number;
  score: number;
  chunk_id: string;
  document_id: string;
  file_name: string;
  text: string;
  chunk_index: number;
  start_position: number;
  end_position: number;
  dossier_id: string | null;
  employee_id: string | null;
  employee_name: string | null;
  document_type: string | null;
  metadata: Record<string, unknown>;
}

export interface SemanticSearchResponse {
  query: string;
  total_indexed_documents: number;
  total_indexed_chunks: number;
  result_count: number;
  results: SemanticSearchResult[];
}

export interface SearchIndexStatus {
  ready: boolean;
  model_source: string;
  index_directory: string;
  storage_backend: string;
  pgvector_version: string | null;
  total_documents: number;
  total_chunks: number;
  embedding_dimension: number | null;
}

export interface ReindexResponse {
  eligible_documents: number;
  indexed_documents: number;
  failed_documents: number;
  errors: Array<{
    document_id: number;
    file_name: string;
    message: string;
  }>;
}

export interface DocumentRequirement {
  typeDocumentId: number;
  code: string;
  label: string;
  present: boolean;
  approvedDocumentCount: number;
}

export interface FolderCompletenessResponse {
  dossierId: number;
  matricule: string;
  employeeName: string;
  requiredCount: number;
  presentCount: number;
  missingCount: number;
  completionPercentage: number;
  requirements: DocumentRequirement[];
}
