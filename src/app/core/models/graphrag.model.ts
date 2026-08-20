export type GraphRagIntent =
  | 'CONVERSATION'
  | 'EMPLOYEE_COUNT'
  | 'DOCUMENT_COUNT'
  | 'EMPLOYEE_DOCUMENT_RANKING'
  | 'EMPLOYEE_PROFILE'
  | 'MISSING_DOCUMENTS'
  | 'EMPLOYEE_DOCUMENTS'
  | 'TYPE_OR_SERVICE'
  | 'GENERAL_KNOWLEDGE'
  | 'RETURN_TO_WORK'
  | 'SEMANTIC_CONTENT';

export type RetrievalMode = 'GRAPH' | 'SEMANTIC' | 'HYBRID' | 'KNOWLEDGE';
export type GenerationMode = 'OLLAMA' | 'TEMPLATE';
export type ConfidenceLevel = 'HIGH' | 'MEDIUM' | 'LOW';

export interface GraphRagStatus {
  ready: boolean;
  neo4j_available: boolean;
  ollama_available: boolean;
  ollama_model: string;
  semantic_search_available: boolean;
}

export interface GraphRagSource {
  source_id: string;
  source_type: 'DOCUMENT' | 'DOSSIER' | 'POLICY' | 'GRAPH' | 'KNOWLEDGE';
  label: string;
  document_id: number | null;
  dossier_id: number | null;
  employee_name: string | null;
  matricule: string | null;
  excerpt: string | null;
  url: string | null;
}

export interface GraphRagResponse {
  question: string;
  answer: string;
  intent: GraphRagIntent;
  retrieval_mode: RetrievalMode;
  generation_mode: GenerationMode;
  confidence: ConfidenceLevel;
  sources: GraphRagSource[];
  suggestions: string[];
  needs_clarification: boolean;
  clarification_question: string | null;
  warning: string | null;
}

export interface GraphRagMessage {
  role: 'user' | 'assistant';
  text: string;
  response?: GraphRagResponse;
}

export interface GraphRagHistoryMessage {
  role: 'user' | 'assistant';
  content: string;
}
