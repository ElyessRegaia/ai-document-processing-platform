export interface Employee {
  id: number;
  matricule: string;
  nom: string;
  prenom: string | null;
  fonction: string | null;
  site: string | null;
  service: string | null;
  dateRecrutement: string | null;
  signataire: string | null;
  email: string | null;
  soldeConge: number | null;
  dernierMajSoldeConge: string | null;
  etat: string | null;
  statut: string | null;
  societe: string | null;
  dateSynchronisation: string;
}

export interface EmployeeFacets {
  sites: string[];
  services: string[];
  statuts: string[];
}

export interface EmployeeRequest {
  matricule: string;
  nom: string;
  prenom?: string | null;
  fonction?: string | null;
  site?: string | null;
  service?: string | null;
  dateRecrutement?: string | null;
  signataire?: string | null;
  email?: string | null;
  soldeConge?: number | null;
  dernierMajSoldeConge?: string | null;
  etat?: string | null;
  statut?: string | null;
  societe?: string | null;
}
