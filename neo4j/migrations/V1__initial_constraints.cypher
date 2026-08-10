CREATE CONSTRAINT employee_postgres_id IF NOT EXISTS
FOR (employee:Employee)
REQUIRE employee.postgresId IS UNIQUE;

CREATE CONSTRAINT employee_matricule IF NOT EXISTS
FOR (employee:Employee)
REQUIRE employee.matricule IS UNIQUE;

CREATE CONSTRAINT dossier_postgres_id IF NOT EXISTS
FOR (dossier:Dossier)
REQUIRE dossier.postgresId IS UNIQUE;

CREATE CONSTRAINT dossier_matricule IF NOT EXISTS
FOR (dossier:Dossier)
REQUIRE dossier.matricule IS UNIQUE;

CREATE CONSTRAINT document_postgres_id IF NOT EXISTS
FOR (document:Document)
REQUIRE document.postgresId IS UNIQUE;

CREATE CONSTRAINT document_type_postgres_id IF NOT EXISTS
FOR (documentType:DocumentType)
REQUIRE documentType.postgresId IS UNIQUE;

CREATE CONSTRAINT document_type_code IF NOT EXISTS
FOR (documentType:DocumentType)
REQUIRE documentType.code IS UNIQUE;

CREATE CONSTRAINT chunk_postgres_id IF NOT EXISTS
FOR (chunk:Chunk)
REQUIRE chunk.postgresId IS UNIQUE;

CREATE INDEX document_validation_status IF NOT EXISTS
FOR (document:Document)
ON (document.validationStatus);

CREATE INDEX document_file_name IF NOT EXISTS
FOR (document:Document)
ON (document.fileName);
