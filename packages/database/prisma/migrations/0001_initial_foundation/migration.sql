-- CreateSchema
CREATE SCHEMA IF NOT EXISTS "public";

-- CreateExtension
CREATE EXTENSION IF NOT EXISTS "btree_gist";

-- CreateExtension
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- CreateExtension
CREATE EXTENSION IF NOT EXISTS "postgis";

-- CreateEnum
CREATE TYPE "UserCategory" AS ENUM ('CITIZEN', 'BANK_USER', 'VALUER_USER', 'GOVERNMENT_USER', 'PLATFORM_ADMIN');

-- CreateEnum
CREATE TYPE "OrganisationType" AS ENUM ('RVIP_OPERATOR', 'BANK', 'VALUATION_FIRM', 'IRPV', 'NATIONAL_LAND_AUTHORITY', 'GOVERNMENT_INSTITUTION');

-- CreateEnum
CREATE TYPE "VerificationStatus" AS ENUM ('PENDING', 'VERIFIED', 'REJECTED', 'SUSPENDED', 'EXPIRED');

-- CreateEnum
CREATE TYPE "RequestStatus" AS ENUM ('DRAFT', 'SUBMITTED', 'AWAITING_DOCUMENTS', 'AWAITING_CONSENT', 'READY_FOR_ASSIGNMENT', 'VALUER_ASSIGNED', 'ACCEPTED_BY_VALUER', 'INSPECTION_SCHEDULED', 'VALUATION_IN_PROGRESS', 'UNDER_REVIEW', 'COMPLETED', 'CLARIFICATION_REQUESTED', 'AMENDED', 'CANCELLED', 'REJECTED');

-- CreateEnum
CREATE TYPE "ConsentStatus" AS ENUM ('DRAFT', 'ACTIVE', 'REVOKED', 'EXPIRED');

-- CreateEnum
CREATE TYPE "ReportStatus" AS ENUM ('DRAFT', 'SUBMITTED_FOR_REVIEW', 'RETURNED_FOR_CORRECTION', 'APPROVED', 'SIGNED', 'ISSUED', 'SUPERSEDED', 'WITHDRAWN');

-- CreateEnum
CREATE TYPE "DataClassification" AS ENUM ('PUBLIC', 'INTERNAL', 'CONFIDENTIAL', 'RESTRICTED');

-- CreateEnum
CREATE TYPE "VerificationDecision" AS ENUM ('APPROVED', 'REJECTED', 'RETURNED');

-- CreateEnum
CREATE TYPE "UploadStatus" AS ENUM ('INITIATED', 'UPLOADED', 'FAILED', 'CANCELLED');

-- CreateEnum
CREATE TYPE "ScanStatus" AS ENUM ('PENDING', 'CLEAN', 'INFECTED', 'FAILED');

-- CreateTable
CREATE TABLE "users" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "email" TEXT NOT NULL,
    "displayName" TEXT NOT NULL,
    "category" "UserCategory" NOT NULL,
    "phoneNumber" TEXT,
    "status" TEXT NOT NULL DEFAULT 'ACTIVE',
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMPTZ(6) NOT NULL,
    "deletedAt" TIMESTAMPTZ(6),

    CONSTRAINT "users_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "user_credentials" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "userId" UUID NOT NULL,
    "passwordHash" TEXT NOT NULL,
    "mfaEnabled" BOOLEAN NOT NULL DEFAULT false,
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMPTZ(6) NOT NULL,

    CONSTRAINT "user_credentials_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "user_sessions" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "userId" UUID NOT NULL,
    "sessionHash" TEXT NOT NULL,
    "ipMetadata" JSONB,
    "userAgent" TEXT,
    "expiresAt" TIMESTAMPTZ(6) NOT NULL,
    "revokedAt" TIMESTAMPTZ(6),
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "user_sessions_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "password_reset_tokens" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "userId" UUID NOT NULL,
    "tokenHash" TEXT NOT NULL,
    "expiresAt" TIMESTAMPTZ(6) NOT NULL,
    "usedAt" TIMESTAMPTZ(6),
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "password_reset_tokens_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "email_verification_tokens" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "userId" UUID NOT NULL,
    "tokenHash" TEXT NOT NULL,
    "expiresAt" TIMESTAMPTZ(6) NOT NULL,
    "usedAt" TIMESTAMPTZ(6),
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "email_verification_tokens_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "organisations" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "type" "OrganisationType" NOT NULL,
    "name" TEXT NOT NULL,
    "registrationRef" TEXT,
    "status" TEXT NOT NULL DEFAULT 'PENDING',
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMPTZ(6) NOT NULL,

    CONSTRAINT "organisations_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "organisation_memberships" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "userId" UUID NOT NULL,
    "organisationId" UUID NOT NULL,
    "branchId" UUID,
    "status" TEXT NOT NULL DEFAULT 'ACTIVE',
    "allowMultiOrg" BOOLEAN NOT NULL DEFAULT false,
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMPTZ(6) NOT NULL,

    CONSTRAINT "organisation_memberships_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "organisation_invitations" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "organisationId" UUID NOT NULL,
    "email" TEXT NOT NULL,
    "tokenHash" TEXT NOT NULL,
    "status" TEXT NOT NULL DEFAULT 'PENDING',
    "expiresAt" TIMESTAMPTZ(6) NOT NULL,
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "organisation_invitations_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "organisation_branches" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "organisationId" UUID NOT NULL,
    "name" TEXT NOT NULL,
    "code" TEXT,
    "address" TEXT,
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "organisation_branches_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "roles" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "organisationId" UUID,
    "name" TEXT NOT NULL,
    "portal" TEXT NOT NULL,
    "description" TEXT,
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "roles_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "permissions" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "key" TEXT NOT NULL,
    "description" TEXT NOT NULL,
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "permissions_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "role_permissions" (
    "roleId" UUID NOT NULL,
    "permissionId" UUID NOT NULL,

    CONSTRAINT "role_permissions_pkey" PRIMARY KEY ("roleId","permissionId")
);

-- CreateTable
CREATE TABLE "membership_roles" (
    "membershipId" UUID NOT NULL,
    "roleId" UUID NOT NULL,

    CONSTRAINT "membership_roles_pkey" PRIMARY KEY ("membershipId","roleId")
);

-- CreateTable
CREATE TABLE "citizen_profiles" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "userId" UUID NOT NULL,
    "identityStatus" TEXT NOT NULL DEFAULT 'UNVERIFIED',
    "preferredLocale" TEXT DEFAULT 'en',
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "citizen_profiles_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "bank_user_profiles" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "userId" UUID NOT NULL,
    "jobTitle" TEXT,
    "employeeRef" TEXT,
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "bank_user_profiles_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "valuer_profiles" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "userId" UUID NOT NULL,
    "registrationNumber" TEXT,
    "professionalSummary" TEXT,
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "valuer_profiles_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "government_user_profiles" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "userId" UUID NOT NULL,
    "department" TEXT,
    "title" TEXT,
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "government_user_profiles_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "platform_admin_profiles" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "userId" UUID NOT NULL,
    "supportTier" TEXT NOT NULL DEFAULT 'RESTRICTED',
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "platform_admin_profiles_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "valuation_firms" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "organisationId" UUID NOT NULL,
    "licenceRef" TEXT,
    "verificationStatus" "VerificationStatus" NOT NULL DEFAULT 'PENDING',
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "valuation_firms_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "professional_valuers" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "userId" UUID NOT NULL,
    "irpvRegistrationRef" TEXT,
    "status" "VerificationStatus" NOT NULL DEFAULT 'PENDING',
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "professional_valuers_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "valuer_firm_memberships" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "professionalValuerId" UUID NOT NULL,
    "valuationFirmId" UUID NOT NULL,
    "role" TEXT NOT NULL,
    "status" TEXT NOT NULL DEFAULT 'ACTIVE',
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "valuer_firm_memberships_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "valuer_licences" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "professionalValuerId" UUID NOT NULL,
    "licenceNumber" TEXT NOT NULL,
    "status" "VerificationStatus" NOT NULL DEFAULT 'PENDING',
    "issuedAt" TIMESTAMPTZ(6),
    "expiresAt" TIMESTAMPTZ(6),
    "suspensionReason" TEXT,
    "authorityOrganisationId" UUID,
    "evidenceDocumentId" UUID,

    CONSTRAINT "valuer_licences_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "professional_verifications" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "subjectType" TEXT NOT NULL,
    "subjectId" UUID NOT NULL,
    "status" "VerificationStatus" NOT NULL,
    "source" TEXT NOT NULL,
    "verifiedAt" TIMESTAMPTZ(6),
    "expiresAt" TIMESTAMPTZ(6),
    "decisionReference" TEXT,
    "evidenceDocumentId" UUID,
    "verifyingAuthorityId" UUID,
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "professional_verifications_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "professional_specialisations" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "professionalValuerId" UUID NOT NULL,
    "name" TEXT NOT NULL,
    "evidenceReference" TEXT,
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "professional_specialisations_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "government_institutions" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "organisationId" UUID NOT NULL,
    "mandate" TEXT,
    "verificationStatus" "VerificationStatus" NOT NULL DEFAULT 'PENDING',

    CONSTRAINT "government_institutions_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "bank_institutions" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "organisationId" UUID NOT NULL,
    "regulatorRef" TEXT,
    "verificationStatus" "VerificationStatus" NOT NULL DEFAULT 'PENDING',

    CONSTRAINT "bank_institutions_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "bank_branches" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "bankInstitutionId" UUID NOT NULL,
    "name" TEXT NOT NULL,
    "code" TEXT,
    "address" TEXT,

    CONSTRAINT "bank_branches_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "institution_verifications" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "organisationId" UUID NOT NULL,
    "status" "VerificationStatus" NOT NULL,
    "source" TEXT NOT NULL,
    "verifiedAt" TIMESTAMPTZ(6),
    "expiresAt" TIMESTAMPTZ(6),
    "verifyingAuthorityId" UUID,
    "evidenceDocumentId" UUID,

    CONSTRAINT "institution_verifications_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "properties" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "primaryIdentifier" TEXT,
    "status" TEXT NOT NULL DEFAULT 'ACTIVE',
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMPTZ(6) NOT NULL,

    CONSTRAINT "properties_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "upi_validation_rules" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "scheme" TEXT NOT NULL,
    "version" TEXT NOT NULL,
    "pattern" TEXT,
    "normalisationStrategy" TEXT NOT NULL,
    "status" TEXT NOT NULL DEFAULT 'DRAFT',
    "effectiveFrom" TIMESTAMPTZ(6),
    "effectiveTo" TIMESTAMPTZ(6),
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "upi_validation_rules_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "property_identifiers" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "propertyId" UUID NOT NULL,
    "scheme" TEXT NOT NULL,
    "value" TEXT NOT NULL,
    "normalizedValue" TEXT,
    "status" TEXT NOT NULL DEFAULT 'ACTIVE',
    "validFrom" TIMESTAMPTZ(6),
    "validTo" TIMESTAMPTZ(6),

    CONSTRAINT "property_identifiers_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "parcel_geometries" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "propertyId" UUID NOT NULL,
    "sourceId" UUID,
    "srid" INTEGER NOT NULL DEFAULT 4326,
    "geometryHash" TEXT,
    "effectiveDate" TIMESTAMPTZ(6),
    "retrievedAt" TIMESTAMPTZ(6),

    CONSTRAINT "parcel_geometries_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "property_addresses" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "propertyId" UUID NOT NULL,
    "addressLine" TEXT NOT NULL,
    "administrativeAreaId" UUID,
    "sourceId" UUID,

    CONSTRAINT "property_addresses_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "administrative_areas" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "parentId" UUID,
    "name" TEXT NOT NULL,
    "code" TEXT,
    "level" TEXT NOT NULL,
    "srid" INTEGER NOT NULL DEFAULT 4326,

    CONSTRAINT "administrative_areas_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "property_relationships" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "fromPropertyId" UUID NOT NULL,
    "toPropertyId" UUID NOT NULL,
    "relationshipType" TEXT NOT NULL,
    "sourceId" UUID,
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "property_relationships_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "data_sources" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "name" TEXT NOT NULL,
    "ownerOrganisationId" UUID,
    "classification" "DataClassification" NOT NULL DEFAULT 'INTERNAL',
    "reliabilityScore" DECIMAL(3,2),
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "data_sources_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "source_connectors" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "dataSourceId" UUID NOT NULL,
    "name" TEXT NOT NULL,
    "connectorType" TEXT NOT NULL,
    "status" TEXT NOT NULL DEFAULT 'MOCK',
    "secretReference" TEXT,
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "source_connectors_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "connector_runs" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "connectorId" UUID NOT NULL,
    "status" TEXT NOT NULL,
    "startedAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "completedAt" TIMESTAMPTZ(6),
    "requestMetadata" JSONB,

    CONSTRAINT "connector_runs_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "connector_run_items" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "connectorRunId" UUID NOT NULL,
    "sourceRecordRef" TEXT NOT NULL,
    "status" TEXT NOT NULL,
    "payloadHash" TEXT,
    "errorCode" TEXT,

    CONSTRAINT "connector_run_items_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "property_observations" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "propertyId" UUID NOT NULL,
    "fieldPath" TEXT NOT NULL,
    "valueType" TEXT NOT NULL,
    "stringValue" TEXT,
    "numericValue" DECIMAL(18,6),
    "booleanValue" BOOLEAN,
    "jsonValue" JSONB,
    "unit" TEXT,
    "sourceId" UUID NOT NULL,
    "sourceRecordRef" TEXT,
    "effectiveDate" TIMESTAMPTZ(6),
    "observedAt" TIMESTAMPTZ(6) NOT NULL,
    "retrievedAt" TIMESTAMPTZ(6) NOT NULL,
    "confidenceScore" DECIMAL(3,2),
    "verificationStatus" "VerificationStatus" NOT NULL DEFAULT 'PENDING',
    "classification" "DataClassification" NOT NULL DEFAULT 'INTERNAL',
    "rawPayloadHash" TEXT,
    "connectorRunId" UUID,
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "property_observations_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "observation_evidence" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "observationId" UUID NOT NULL,
    "documentId" UUID,
    "url" TEXT,
    "description" TEXT,

    CONSTRAINT "observation_evidence_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "data_conflicts" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "propertyId" UUID NOT NULL,
    "fieldPath" TEXT NOT NULL,
    "status" TEXT NOT NULL DEFAULT 'OPEN',
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "data_conflicts_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "conflict_observations" (
    "conflictId" UUID NOT NULL,
    "observationId" UUID NOT NULL,

    CONSTRAINT "conflict_observations_pkey" PRIMARY KEY ("conflictId","observationId")
);

-- CreateTable
CREATE TABLE "conflict_resolutions" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "conflictId" UUID NOT NULL,
    "resolution" TEXT NOT NULL,
    "decidedObservationId" UUID,
    "resolvedByUserId" UUID,
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "conflict_resolutions_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "planning_zones" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "name" TEXT NOT NULL,
    "sourceId" UUID,
    "srid" INTEGER NOT NULL DEFAULT 4326,

    CONSTRAINT "planning_zones_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "road_segments" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "name" TEXT,
    "class" TEXT,
    "sourceId" UUID,
    "srid" INTEGER NOT NULL DEFAULT 4326,

    CONSTRAINT "road_segments_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "environmental_layers" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "name" TEXT NOT NULL,
    "riskType" TEXT NOT NULL,
    "sourceId" UUID,
    "srid" INTEGER NOT NULL DEFAULT 4326,

    CONSTRAINT "environmental_layers_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "flood_risk_layers" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "name" TEXT NOT NULL,
    "riskLevel" TEXT NOT NULL,
    "sourceId" UUID,
    "srid" INTEGER NOT NULL DEFAULT 4326,

    CONSTRAINT "flood_risk_layers_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "points_of_interest" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "name" TEXT NOT NULL,
    "category" TEXT NOT NULL,
    "sourceId" UUID,
    "srid" INTEGER NOT NULL DEFAULT 4326,

    CONSTRAINT "points_of_interest_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "valuation_purposes" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "code" TEXT NOT NULL,
    "label" TEXT NOT NULL,
    "active" BOOLEAN NOT NULL DEFAULT true,

    CONSTRAINT "valuation_purposes_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "valuation_request_status_transitions" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "fromStatus" "RequestStatus",
    "toStatus" "RequestStatus" NOT NULL,
    "requiredPermission" TEXT,
    "active" BOOLEAN NOT NULL DEFAULT true,
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "valuation_request_status_transitions_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "valuation_requests" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "requestNumber" TEXT NOT NULL,
    "createdByUserId" UUID NOT NULL,
    "organisationId" UUID,
    "purposeId" UUID NOT NULL,
    "status" "RequestStatus" NOT NULL DEFAULT 'DRAFT',
    "loanReference" TEXT,
    "submittedAt" TIMESTAMPTZ(6),
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMPTZ(6) NOT NULL,

    CONSTRAINT "valuation_requests_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "valuation_request_parties" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "requestId" UUID NOT NULL,
    "userId" UUID,
    "organisationId" UUID,
    "partyType" TEXT NOT NULL,

    CONSTRAINT "valuation_request_parties_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "valuation_request_status_history" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "requestId" UUID NOT NULL,
    "fromStatus" "RequestStatus",
    "toStatus" "RequestStatus" NOT NULL,
    "changedByUserId" UUID,
    "reason" TEXT,
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "valuation_request_status_history_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "request_property_links" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "requestId" UUID NOT NULL,
    "propertyId" UUID NOT NULL,
    "linkType" TEXT NOT NULL,

    CONSTRAINT "request_property_links_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "request_bank_links" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "requestId" UUID NOT NULL,
    "bankOrganisationId" UUID NOT NULL,
    "loanApplicationId" UUID,
    "status" TEXT NOT NULL DEFAULT 'REQUESTED',

    CONSTRAINT "request_bank_links_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "request_assignments" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "requestId" UUID NOT NULL,
    "assignedOrganisationId" UUID,
    "assignedValuerUserId" UUID,
    "status" TEXT NOT NULL DEFAULT 'PENDING',
    "assignedAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "request_assignments_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "assignment_responses" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "assignmentId" UUID NOT NULL,
    "responderUserId" UUID NOT NULL,
    "response" TEXT NOT NULL,
    "reason" TEXT,
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "assignment_responses_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "conflict_of_interest_declarations" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "assignmentId" UUID NOT NULL,
    "declaredByUserId" UUID NOT NULL,
    "hasConflict" BOOLEAN NOT NULL,
    "details" TEXT,
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "conflict_of_interest_declarations_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "service_level_deadlines" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "requestId" UUID NOT NULL,
    "milestone" TEXT NOT NULL,
    "dueAt" TIMESTAMPTZ(6) NOT NULL,
    "metAt" TIMESTAMPTZ(6),

    CONSTRAINT "service_level_deadlines_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "request_notes" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "requestId" UUID NOT NULL,
    "authorUserId" UUID NOT NULL,
    "body" TEXT NOT NULL,
    "classification" "DataClassification" NOT NULL DEFAULT 'INTERNAL',
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "request_notes_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "consents" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "requestId" UUID,
    "propertyId" UUID,
    "giverUserId" UUID NOT NULL,
    "recipientOrganisationId" UUID,
    "purpose" TEXT NOT NULL,
    "method" TEXT NOT NULL,
    "status" "ConsentStatus" NOT NULL DEFAULT 'DRAFT',
    "startsAt" TIMESTAMPTZ(6) NOT NULL,
    "expiresAt" TIMESTAMPTZ(6),
    "revokedAt" TIMESTAMPTZ(6),
    "evidenceDocumentId" UUID,
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "consents_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "consent_parties" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "consentId" UUID NOT NULL,
    "userId" UUID,
    "organisationId" UUID,
    "partyRole" TEXT NOT NULL,

    CONSTRAINT "consent_parties_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "consent_scopes" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "consentId" UUID NOT NULL,
    "scopeKey" TEXT NOT NULL,
    "description" TEXT,

    CONSTRAINT "consent_scopes_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "consent_events" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "consentId" UUID NOT NULL,
    "eventType" TEXT NOT NULL,
    "actorUserId" UUID,
    "evidenceDocumentId" UUID,
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "consent_events_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "property_authority_claims" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "propertyId" UUID NOT NULL,
    "claimantUserId" UUID NOT NULL,
    "claimType" TEXT NOT NULL,
    "status" TEXT NOT NULL DEFAULT 'PENDING',
    "evidenceDocumentId" UUID,
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "property_authority_claims_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "property_authority_verifications" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "claimId" UUID NOT NULL,
    "status" "VerificationStatus" NOT NULL,
    "source" TEXT NOT NULL,
    "verifiedByUserId" UUID,
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "property_authority_verifications_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "data_access_grants" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "subjectUserId" UUID,
    "organisationId" UUID,
    "entityType" TEXT NOT NULL,
    "entityId" UUID NOT NULL,
    "purpose" TEXT NOT NULL,
    "startsAt" TIMESTAMPTZ(6) NOT NULL,
    "expiresAt" TIMESTAMPTZ(6),
    "revokedAt" TIMESTAMPTZ(6),

    CONSTRAINT "data_access_grants_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "inspections" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "requestId" UUID NOT NULL,
    "propertyId" UUID NOT NULL,
    "status" TEXT NOT NULL DEFAULT 'DRAFT',
    "scheduledAt" TIMESTAMPTZ(6),
    "submittedAt" TIMESTAMPTZ(6),
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "inspections_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "inspection_assignments" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "inspectionId" UUID NOT NULL,
    "userId" UUID NOT NULL,
    "role" TEXT NOT NULL,

    CONSTRAINT "inspection_assignments_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "inspection_appointments" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "inspectionId" UUID NOT NULL,
    "startsAt" TIMESTAMPTZ(6) NOT NULL,
    "endsAt" TIMESTAMPTZ(6),
    "status" TEXT NOT NULL DEFAULT 'SCHEDULED',

    CONSTRAINT "inspection_appointments_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "inspection_checklists" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "name" TEXT NOT NULL,
    "version" TEXT NOT NULL,
    "active" BOOLEAN NOT NULL DEFAULT true,

    CONSTRAINT "inspection_checklists_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "inspection_responses" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "inspectionId" UUID NOT NULL,
    "checklistId" UUID,
    "questionKey" TEXT NOT NULL,
    "value" JSONB NOT NULL,
    "capturedAt" TIMESTAMPTZ(6) NOT NULL,
    "uploadedAt" TIMESTAMPTZ(6),

    CONSTRAINT "inspection_responses_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "inspection_observations" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "inspectionId" UUID NOT NULL,
    "fieldPath" TEXT NOT NULL,
    "value" JSONB NOT NULL,
    "capturedAt" TIMESTAMPTZ(6) NOT NULL,
    "uploadedAt" TIMESTAMPTZ(6),

    CONSTRAINT "inspection_observations_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "inspection_locations" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "inspectionId" UUID NOT NULL,
    "latitude" DECIMAL(10,7) NOT NULL,
    "longitude" DECIMAL(10,7) NOT NULL,
    "gpsAccuracyMeters" DECIMAL(8,2),
    "capturedAt" TIMESTAMPTZ(6) NOT NULL,
    "uploadedAt" TIMESTAMPTZ(6),

    CONSTRAINT "inspection_locations_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "inspection_photos" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "inspectionId" UUID NOT NULL,
    "documentId" UUID NOT NULL,
    "caption" TEXT,
    "capturedAt" TIMESTAMPTZ(6) NOT NULL,
    "uploadedAt" TIMESTAMPTZ(6),

    CONSTRAINT "inspection_photos_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "inspection_documents" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "inspectionId" UUID NOT NULL,
    "documentId" UUID NOT NULL,
    "documentType" TEXT NOT NULL,

    CONSTRAINT "inspection_documents_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "inspection_status_history" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "inspectionId" UUID NOT NULL,
    "fromStatus" TEXT,
    "toStatus" TEXT NOT NULL,
    "changedByUserId" UUID,
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "inspection_status_history_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "valuation_cases" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "requestId" UUID NOT NULL,
    "leadValuerUserId" UUID,
    "status" TEXT NOT NULL DEFAULT 'OPEN',
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "valuation_cases_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "valuation_case_status_history" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "caseId" UUID NOT NULL,
    "fromStatus" TEXT,
    "toStatus" TEXT NOT NULL,
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "valuation_case_status_history_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "valuation_methods" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "code" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "description" TEXT,

    CONSTRAINT "valuation_methods_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "case_valuation_methods" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "caseId" UUID NOT NULL,
    "methodId" UUID NOT NULL,
    "status" TEXT NOT NULL DEFAULT 'DRAFT',

    CONSTRAINT "case_valuation_methods_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "valuation_assumptions" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "caseId" UUID NOT NULL,
    "text" TEXT NOT NULL,
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "valuation_assumptions_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "valuation_limitations" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "caseId" UUID NOT NULL,
    "text" TEXT NOT NULL,
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "valuation_limitations_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "valuation_inputs" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "caseId" UUID NOT NULL,
    "inputKey" TEXT NOT NULL,
    "value" JSONB NOT NULL,
    "sourceObservationId" UUID,

    CONSTRAINT "valuation_inputs_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "valuation_calculations" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "caseId" UUID NOT NULL,
    "name" TEXT NOT NULL,
    "currentVersionId" UUID,
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "valuation_calculations_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "calculation_versions" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "calculationId" UUID NOT NULL,
    "versionNumber" INTEGER NOT NULL,
    "inputs" JSONB NOT NULL,
    "outputs" JSONB NOT NULL,
    "notes" TEXT,
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "calculation_versions_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "comparable_properties" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "caseId" UUID NOT NULL,
    "propertyId" UUID,
    "sourceDescription" TEXT NOT NULL,
    "transactionValue" DECIMAL(18,2),
    "transactionDate" TIMESTAMPTZ(6),
    "srid" INTEGER NOT NULL DEFAULT 4326,

    CONSTRAINT "comparable_properties_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "comparable_adjustments" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "comparablePropertyId" UUID NOT NULL,
    "factor" TEXT NOT NULL,
    "amount" DECIMAL(18,2),
    "rationale" TEXT NOT NULL,

    CONSTRAINT "comparable_adjustments_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "comparable_evidence" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "comparablePropertyId" UUID NOT NULL,
    "documentId" UUID,
    "description" TEXT,

    CONSTRAINT "comparable_evidence_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "valuation_conclusions" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "caseId" UUID NOT NULL,
    "concludedValue" DECIMAL(18,2) NOT NULL,
    "currency" TEXT NOT NULL DEFAULT 'RWF',
    "conclusionDate" TIMESTAMPTZ(6) NOT NULL,
    "preparedByUserId" UUID NOT NULL,
    "rationale" TEXT NOT NULL,

    CONSTRAINT "valuation_conclusions_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "review_assignments" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "caseId" UUID NOT NULL,
    "reviewerUserId" UUID NOT NULL,
    "status" TEXT NOT NULL DEFAULT 'PENDING',
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "review_assignments_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "review_findings" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "reviewAssignmentId" UUID NOT NULL,
    "severity" TEXT NOT NULL,
    "finding" TEXT NOT NULL,
    "resolvedAt" TIMESTAMPTZ(6),

    CONSTRAINT "review_findings_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "review_decisions" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "reviewAssignmentId" UUID NOT NULL,
    "decision" "VerificationDecision" NOT NULL,
    "notes" TEXT,
    "decidedAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "review_decisions_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "reports" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "caseId" UUID NOT NULL,
    "status" "ReportStatus" NOT NULL DEFAULT 'DRAFT',
    "currentVersionId" UUID,
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "reports_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "report_versions" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "reportId" UUID NOT NULL,
    "versionNumber" INTEGER NOT NULL,
    "status" "ReportStatus" NOT NULL DEFAULT 'DRAFT',
    "contentHash" TEXT,
    "createdByUserId" UUID NOT NULL,
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "report_versions_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "report_sections" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "reportVersionId" UUID NOT NULL,
    "sectionKey" TEXT NOT NULL,
    "title" TEXT NOT NULL,
    "content" JSONB NOT NULL,

    CONSTRAINT "report_sections_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "report_documents" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "reportVersionId" UUID NOT NULL,
    "documentId" UUID NOT NULL,
    "documentRole" TEXT NOT NULL,

    CONSTRAINT "report_documents_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "report_signatures" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "reportVersionId" UUID NOT NULL,
    "signerUserId" UUID NOT NULL,
    "signatureProvider" TEXT NOT NULL,
    "signatureReference" TEXT NOT NULL,
    "signedAt" TIMESTAMPTZ(6) NOT NULL,

    CONSTRAINT "report_signatures_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "report_recipients" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "reportId" UUID NOT NULL,
    "userId" UUID,
    "organisationId" UUID,
    "recipientRole" TEXT NOT NULL,

    CONSTRAINT "report_recipients_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "report_access_grants" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "reportId" UUID NOT NULL,
    "userId" UUID,
    "organisationId" UUID,
    "startsAt" TIMESTAMPTZ(6) NOT NULL,
    "expiresAt" TIMESTAMPTZ(6),
    "revokedAt" TIMESTAMPTZ(6),

    CONSTRAINT "report_access_grants_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "report_verification_tokens" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "reportId" UUID NOT NULL,
    "tokenHash" TEXT NOT NULL,
    "expiresAt" TIMESTAMPTZ(6),
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "report_verification_tokens_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "report_status_history" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "reportId" UUID NOT NULL,
    "fromStatus" "ReportStatus",
    "toStatus" "ReportStatus" NOT NULL,
    "changedByUserId" UUID,
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "report_status_history_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "report_amendments" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "reportId" UUID NOT NULL,
    "supersededVersionId" UUID NOT NULL,
    "amendmentVersionId" UUID NOT NULL,
    "reason" TEXT NOT NULL,
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "report_amendments_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "storage_objects" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "bucket" TEXT NOT NULL,
    "storageKey" TEXT NOT NULL,
    "sizeBytes" BIGINT NOT NULL,
    "mimeType" TEXT NOT NULL,
    "sha256Hash" TEXT NOT NULL,
    "classification" "DataClassification" NOT NULL,
    "retentionCategory" TEXT NOT NULL,
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "storage_objects_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "documents" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "ownerUserId" UUID,
    "organisationId" UUID,
    "title" TEXT NOT NULL,
    "documentType" TEXT NOT NULL,
    "classification" "DataClassification" NOT NULL,
    "uploadStatus" "UploadStatus" NOT NULL DEFAULT 'INITIATED',
    "scanStatus" "ScanStatus" NOT NULL DEFAULT 'PENDING',
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "documents_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "document_versions" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "documentId" UUID NOT NULL,
    "storageObjectId" UUID NOT NULL,
    "versionNumber" INTEGER NOT NULL,
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "document_versions_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "document_links" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "documentId" UUID NOT NULL,
    "entityType" TEXT NOT NULL,
    "entityId" UUID NOT NULL,

    CONSTRAINT "document_links_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "upload_sessions" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "documentId" UUID NOT NULL,
    "status" "UploadStatus" NOT NULL DEFAULT 'INITIATED',
    "expiresAt" TIMESTAMPTZ(6) NOT NULL,
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "upload_sessions_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "malware_scan_results" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "documentVersionId" UUID NOT NULL,
    "status" "ScanStatus" NOT NULL,
    "scanner" TEXT NOT NULL,
    "scannedAt" TIMESTAMPTZ(6),
    "details" JSONB,

    CONSTRAINT "malware_scan_results_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "document_access_events" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "documentId" UUID NOT NULL,
    "actorUserId" UUID,
    "action" TEXT NOT NULL,
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "document_access_events_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "loan_applications" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "bankOrganisationId" UUID NOT NULL,
    "reference" TEXT NOT NULL,
    "customerUserId" UUID,
    "status" TEXT NOT NULL,
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "loan_applications_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "loan_property_collateral" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "loanApplicationId" UUID NOT NULL,
    "propertyId" UUID NOT NULL,
    "collateralNotes" TEXT,

    CONSTRAINT "loan_property_collateral_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "bank_valuation_requests" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "bankOrganisationId" UUID NOT NULL,
    "valuationRequestId" UUID NOT NULL,
    "loanApplicationId" UUID,
    "status" TEXT NOT NULL DEFAULT 'OPEN',

    CONSTRAINT "bank_valuation_requests_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "bank_report_reviews" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "reportId" UUID NOT NULL,
    "bankOrganisationId" UUID NOT NULL,
    "reviewerUserId" UUID NOT NULL,
    "status" TEXT NOT NULL,
    "notes" TEXT,
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "bank_report_reviews_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "bank_report_acceptances" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "reportId" UUID NOT NULL,
    "bankOrganisationId" UUID NOT NULL,
    "acceptedByUserId" UUID NOT NULL,
    "acceptedAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "bank_report_acceptances_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "revaluation_requests" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "originalRequestId" UUID NOT NULL,
    "requestedByUserId" UUID NOT NULL,
    "reason" TEXT NOT NULL,
    "status" TEXT NOT NULL DEFAULT 'REQUESTED',
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "revaluation_requests_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "bank_case_references" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "bankOrganisationId" UUID NOT NULL,
    "entityType" TEXT NOT NULL,
    "entityId" UUID NOT NULL,
    "reference" TEXT NOT NULL,

    CONSTRAINT "bank_case_references_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "professional_standards" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "code" TEXT NOT NULL,
    "title" TEXT NOT NULL,
    "version" TEXT NOT NULL,
    "effectiveFrom" TIMESTAMPTZ(6) NOT NULL,
    "documentId" UUID,

    CONSTRAINT "professional_standards_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "report_templates" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "name" TEXT NOT NULL,
    "version" TEXT NOT NULL,
    "status" TEXT NOT NULL,
    "documentId" UUID,

    CONSTRAINT "report_templates_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "fee_schedules" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "name" TEXT NOT NULL,
    "version" TEXT NOT NULL,
    "status" TEXT NOT NULL,
    "effectiveFrom" TIMESTAMPTZ(6) NOT NULL,
    "rules" JSONB NOT NULL,

    CONSTRAINT "fee_schedules_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "quality_assurance_reviews" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "reportId" UUID NOT NULL,
    "reviewerOrganisationId" UUID NOT NULL,
    "status" TEXT NOT NULL,
    "findings" JSONB,
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "quality_assurance_reviews_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "professional_complaints" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "complainantUserId" UUID,
    "professionalValuerId" UUID,
    "valuationFirmId" UUID,
    "status" TEXT NOT NULL,
    "summary" TEXT NOT NULL,
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "professional_complaints_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "complaint_events" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "complaintId" UUID NOT NULL,
    "eventType" TEXT NOT NULL,
    "actorUserId" UUID,
    "notes" TEXT,
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "complaint_events_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "disciplinary_references" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "professionalValuerId" UUID,
    "authorityOrganisationId" UUID NOT NULL,
    "decisionReference" TEXT NOT NULL,
    "decisionDate" TIMESTAMPTZ(6) NOT NULL,
    "summary" TEXT NOT NULL,

    CONSTRAINT "disciplinary_references_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "professional_audit_cases" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "subjectType" TEXT NOT NULL,
    "subjectId" UUID NOT NULL,
    "openedByOrganisationId" UUID NOT NULL,
    "status" TEXT NOT NULL,
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "professional_audit_cases_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "integration_partners" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "name" TEXT NOT NULL,
    "organisationId" UUID,
    "status" TEXT NOT NULL DEFAULT 'MOCK',

    CONSTRAINT "integration_partners_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "integrations" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "partnerId" UUID NOT NULL,
    "name" TEXT NOT NULL,
    "integrationType" TEXT NOT NULL,
    "status" TEXT NOT NULL DEFAULT 'MOCK',

    CONSTRAINT "integrations_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "integration_credentials_metadata" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "integrationId" UUID NOT NULL,
    "secretReference" TEXT NOT NULL,
    "credentialType" TEXT NOT NULL,
    "rotatedAt" TIMESTAMPTZ(6),

    CONSTRAINT "integration_credentials_metadata_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "integration_endpoints" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "integrationId" UUID NOT NULL,
    "name" TEXT NOT NULL,
    "method" TEXT NOT NULL,
    "pathTemplate" TEXT NOT NULL,

    CONSTRAINT "integration_endpoints_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "integration_permissions" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "integrationId" UUID NOT NULL,
    "permissionKey" TEXT NOT NULL,
    "scopeDescription" TEXT NOT NULL,

    CONSTRAINT "integration_permissions_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "synchronisation_jobs" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "integrationId" UUID NOT NULL,
    "jobType" TEXT NOT NULL,
    "status" TEXT NOT NULL DEFAULT 'PENDING',
    "startedAt" TIMESTAMPTZ(6),
    "completedAt" TIMESTAMPTZ(6),

    CONSTRAINT "synchronisation_jobs_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "synchronisation_events" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "jobId" UUID NOT NULL,
    "eventType" TEXT NOT NULL,
    "payload" JSONB,
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "synchronisation_events_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "source_dataset_versions" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "dataSourceId" UUID NOT NULL,
    "versionRef" TEXT NOT NULL,
    "retrievedAt" TIMESTAMPTZ(6) NOT NULL,
    "checksum" TEXT,

    CONSTRAINT "source_dataset_versions_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "integration_incidents" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "integrationId" UUID NOT NULL,
    "severity" TEXT NOT NULL,
    "status" TEXT NOT NULL,
    "summary" TEXT NOT NULL,
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "integration_incidents_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "notifications" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "recipientUserId" UUID,
    "organisationId" UUID,
    "type" TEXT NOT NULL,
    "title" TEXT NOT NULL,
    "body" TEXT NOT NULL,
    "entityType" TEXT,
    "entityId" UUID,
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "notifications_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "notification_preferences" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "userId" UUID NOT NULL,
    "channel" TEXT NOT NULL,
    "notificationType" TEXT NOT NULL,
    "enabled" BOOLEAN NOT NULL DEFAULT true,

    CONSTRAINT "notification_preferences_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "notification_deliveries" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "notificationId" UUID NOT NULL,
    "channel" TEXT NOT NULL,
    "status" TEXT NOT NULL,
    "providerReference" TEXT,
    "sentAt" TIMESTAMPTZ(6),

    CONSTRAINT "notification_deliveries_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "case_threads" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "entityType" TEXT NOT NULL,
    "entityId" UUID NOT NULL,
    "visibility" TEXT NOT NULL,
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "case_threads_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "case_messages" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "threadId" UUID NOT NULL,
    "authorUserId" UUID NOT NULL,
    "body" TEXT NOT NULL,
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "case_messages_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "clarification_requests" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "requestId" UUID,
    "reportId" UUID,
    "raisedByUserId" UUID NOT NULL,
    "assignedToUserId" UUID,
    "status" TEXT NOT NULL DEFAULT 'OPEN',
    "question" TEXT NOT NULL,
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "clarification_requests_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "clarification_responses" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "clarificationRequestId" UUID NOT NULL,
    "responderUserId" UUID NOT NULL,
    "body" TEXT NOT NULL,
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "clarification_responses_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "support_requests" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "requesterUserId" UUID,
    "organisationId" UUID,
    "status" TEXT NOT NULL DEFAULT 'OPEN',
    "subject" TEXT NOT NULL,
    "body" TEXT NOT NULL,
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "support_requests_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "fee_quotes" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "requestId" UUID,
    "amount" DECIMAL(18,2) NOT NULL,
    "currency" TEXT NOT NULL DEFAULT 'RWF',
    "status" TEXT NOT NULL DEFAULT 'DRAFT',
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "fee_quotes_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "invoices" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "invoiceNumber" TEXT NOT NULL,
    "billedToUserId" UUID,
    "billedToOrganisationId" UUID,
    "status" TEXT NOT NULL DEFAULT 'DRAFT',
    "totalAmount" DECIMAL(18,2) NOT NULL,
    "currency" TEXT NOT NULL DEFAULT 'RWF',
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "invoices_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "invoice_items" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "invoiceId" UUID NOT NULL,
    "description" TEXT NOT NULL,
    "quantity" DECIMAL(10,2) NOT NULL,
    "unitAmount" DECIMAL(18,2) NOT NULL,

    CONSTRAINT "invoice_items_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "payments" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "invoiceId" UUID,
    "amount" DECIMAL(18,2) NOT NULL,
    "currency" TEXT NOT NULL DEFAULT 'RWF',
    "provider" TEXT,
    "status" TEXT NOT NULL DEFAULT 'PENDING',
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "payments_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "payment_attempts" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "paymentId" UUID NOT NULL,
    "providerReference" TEXT,
    "status" TEXT NOT NULL,
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "payment_attempts_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "refunds" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "paymentId" UUID NOT NULL,
    "amount" DECIMAL(18,2) NOT NULL,
    "status" TEXT NOT NULL,
    "reason" TEXT,
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "refunds_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "payment_allocations" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "paymentId" UUID NOT NULL,
    "entityType" TEXT NOT NULL,
    "entityId" UUID NOT NULL,
    "amount" DECIMAL(18,2) NOT NULL,

    CONSTRAINT "payment_allocations_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "audit_events" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "actorUserId" UUID,
    "actingOrganisationId" UUID,
    "action" TEXT NOT NULL,
    "entityType" TEXT NOT NULL,
    "entityId" UUID,
    "requestId" UUID,
    "ipMetadata" JSONB,
    "userAgent" TEXT,
    "previousState" JSONB,
    "newState" JSONB,
    "safeMetadata" JSONB,
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "audit_events_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "data_access_events" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "subjectUserId" UUID,
    "actorUserId" UUID,
    "actingOrganisationId" UUID,
    "entityType" TEXT NOT NULL,
    "entityId" UUID NOT NULL,
    "action" TEXT NOT NULL,
    "purpose" TEXT NOT NULL,
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "data_access_events_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "report_access_events" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "reportId" UUID NOT NULL,
    "actorUserId" UUID,
    "action" TEXT NOT NULL,
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "report_access_events_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "permission_change_events" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "changedByUserId" UUID NOT NULL,
    "membershipId" UUID,
    "roleId" UUID,
    "permissionKey" TEXT,
    "action" TEXT NOT NULL,
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "permission_change_events_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "retention_policies" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "name" TEXT NOT NULL,
    "entityType" TEXT NOT NULL,
    "retentionPeriodDays" INTEGER NOT NULL,
    "legalBasis" TEXT NOT NULL,
    "active" BOOLEAN NOT NULL DEFAULT true,

    CONSTRAINT "retention_policies_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "retention_actions" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "policyId" UUID NOT NULL,
    "entityType" TEXT NOT NULL,
    "entityId" UUID NOT NULL,
    "action" TEXT NOT NULL,
    "status" TEXT NOT NULL,
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "retention_actions_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "security_incidents" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "severity" TEXT NOT NULL,
    "status" TEXT NOT NULL,
    "summary" TEXT NOT NULL,
    "detectedAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "resolvedAt" TIMESTAMPTZ(6),

    CONSTRAINT "security_incidents_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "user_security_events" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "userId" UUID NOT NULL,
    "eventType" TEXT NOT NULL,
    "ipMetadata" JSONB,
    "userAgent" TEXT,
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "user_security_events_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "login_attempts" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "email" TEXT NOT NULL,
    "ipMetadata" JSONB,
    "userAgent" TEXT,
    "success" BOOLEAN NOT NULL,
    "failureReason" TEXT,
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "login_attempts_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "users_email_key" ON "users"("email");

-- CreateIndex
CREATE UNIQUE INDEX "user_credentials_userId_key" ON "user_credentials"("userId");

-- CreateIndex
CREATE UNIQUE INDEX "user_sessions_sessionHash_key" ON "user_sessions"("sessionHash");

-- CreateIndex
CREATE INDEX "user_sessions_userId_expiresAt_idx" ON "user_sessions"("userId", "expiresAt");

-- CreateIndex
CREATE UNIQUE INDEX "password_reset_tokens_tokenHash_key" ON "password_reset_tokens"("tokenHash");

-- CreateIndex
CREATE INDEX "password_reset_tokens_userId_expiresAt_idx" ON "password_reset_tokens"("userId", "expiresAt");

-- CreateIndex
CREATE UNIQUE INDEX "email_verification_tokens_tokenHash_key" ON "email_verification_tokens"("tokenHash");

-- CreateIndex
CREATE INDEX "email_verification_tokens_userId_expiresAt_idx" ON "email_verification_tokens"("userId", "expiresAt");

-- CreateIndex
CREATE UNIQUE INDEX "organisations_type_name_key" ON "organisations"("type", "name");

-- CreateIndex
CREATE INDEX "organisation_memberships_organisationId_status_idx" ON "organisation_memberships"("organisationId", "status");

-- CreateIndex
CREATE UNIQUE INDEX "organisation_memberships_userId_organisationId_key" ON "organisation_memberships"("userId", "organisationId");

-- CreateIndex
CREATE UNIQUE INDEX "organisation_invitations_tokenHash_key" ON "organisation_invitations"("tokenHash");

-- CreateIndex
CREATE UNIQUE INDEX "organisation_invitations_organisationId_email_key" ON "organisation_invitations"("organisationId", "email");

-- CreateIndex
CREATE UNIQUE INDEX "organisation_branches_organisationId_name_key" ON "organisation_branches"("organisationId", "name");

-- CreateIndex
CREATE UNIQUE INDEX "roles_organisationId_name_key" ON "roles"("organisationId", "name");

-- CreateIndex
CREATE UNIQUE INDEX "permissions_key_key" ON "permissions"("key");

-- CreateIndex
CREATE UNIQUE INDEX "citizen_profiles_userId_key" ON "citizen_profiles"("userId");

-- CreateIndex
CREATE UNIQUE INDEX "bank_user_profiles_userId_key" ON "bank_user_profiles"("userId");

-- CreateIndex
CREATE UNIQUE INDEX "valuer_profiles_userId_key" ON "valuer_profiles"("userId");

-- CreateIndex
CREATE UNIQUE INDEX "government_user_profiles_userId_key" ON "government_user_profiles"("userId");

-- CreateIndex
CREATE UNIQUE INDEX "platform_admin_profiles_userId_key" ON "platform_admin_profiles"("userId");

-- CreateIndex
CREATE UNIQUE INDEX "valuation_firms_organisationId_key" ON "valuation_firms"("organisationId");

-- CreateIndex
CREATE UNIQUE INDEX "professional_valuers_userId_key" ON "professional_valuers"("userId");

-- CreateIndex
CREATE UNIQUE INDEX "valuer_firm_memberships_professionalValuerId_valuationFirmI_key" ON "valuer_firm_memberships"("professionalValuerId", "valuationFirmId");

-- CreateIndex
CREATE UNIQUE INDEX "valuer_licences_licenceNumber_key" ON "valuer_licences"("licenceNumber");

-- CreateIndex
CREATE INDEX "professional_verifications_subjectType_subjectId_idx" ON "professional_verifications"("subjectType", "subjectId");

-- CreateIndex
CREATE UNIQUE INDEX "professional_specialisations_professionalValuerId_name_key" ON "professional_specialisations"("professionalValuerId", "name");

-- CreateIndex
CREATE UNIQUE INDEX "government_institutions_organisationId_key" ON "government_institutions"("organisationId");

-- CreateIndex
CREATE UNIQUE INDEX "bank_institutions_organisationId_key" ON "bank_institutions"("organisationId");

-- CreateIndex
CREATE UNIQUE INDEX "bank_branches_bankInstitutionId_name_key" ON "bank_branches"("bankInstitutionId", "name");

-- CreateIndex
CREATE INDEX "institution_verifications_organisationId_status_idx" ON "institution_verifications"("organisationId", "status");

-- CreateIndex
CREATE UNIQUE INDEX "upi_validation_rules_scheme_version_key" ON "upi_validation_rules"("scheme", "version");

-- CreateIndex
CREATE INDEX "property_identifiers_normalizedValue_idx" ON "property_identifiers"("normalizedValue");

-- CreateIndex
CREATE UNIQUE INDEX "property_identifiers_scheme_value_key" ON "property_identifiers"("scheme", "value");

-- CreateIndex
CREATE INDEX "parcel_geometries_propertyId_effectiveDate_idx" ON "parcel_geometries"("propertyId", "effectiveDate");

-- CreateIndex
CREATE UNIQUE INDEX "administrative_areas_level_name_code_key" ON "administrative_areas"("level", "name", "code");

-- CreateIndex
CREATE UNIQUE INDEX "property_relationships_fromPropertyId_toPropertyId_relation_key" ON "property_relationships"("fromPropertyId", "toPropertyId", "relationshipType");

-- CreateIndex
CREATE UNIQUE INDEX "data_sources_name_key" ON "data_sources"("name");

-- CreateIndex
CREATE UNIQUE INDEX "source_connectors_dataSourceId_name_key" ON "source_connectors"("dataSourceId", "name");

-- CreateIndex
CREATE INDEX "property_observations_propertyId_fieldPath_observedAt_idx" ON "property_observations"("propertyId", "fieldPath", "observedAt");

-- CreateIndex
CREATE INDEX "data_conflicts_propertyId_status_idx" ON "data_conflicts"("propertyId", "status");

-- CreateIndex
CREATE UNIQUE INDEX "valuation_purposes_code_key" ON "valuation_purposes"("code");

-- CreateIndex
CREATE UNIQUE INDEX "valuation_request_status_transitions_fromStatus_toStatus_key" ON "valuation_request_status_transitions"("fromStatus", "toStatus");

-- CreateIndex
CREATE UNIQUE INDEX "valuation_requests_requestNumber_key" ON "valuation_requests"("requestNumber");

-- CreateIndex
CREATE INDEX "valuation_requests_organisationId_status_idx" ON "valuation_requests"("organisationId", "status");

-- CreateIndex
CREATE INDEX "valuation_request_parties_requestId_partyType_idx" ON "valuation_request_parties"("requestId", "partyType");

-- CreateIndex
CREATE UNIQUE INDEX "request_property_links_requestId_propertyId_linkType_key" ON "request_property_links"("requestId", "propertyId", "linkType");

-- CreateIndex
CREATE UNIQUE INDEX "request_bank_links_requestId_bankOrganisationId_key" ON "request_bank_links"("requestId", "bankOrganisationId");

-- CreateIndex
CREATE UNIQUE INDEX "service_level_deadlines_requestId_milestone_key" ON "service_level_deadlines"("requestId", "milestone");

-- CreateIndex
CREATE INDEX "consents_giverUserId_status_idx" ON "consents"("giverUserId", "status");

-- CreateIndex
CREATE UNIQUE INDEX "consent_scopes_consentId_scopeKey_key" ON "consent_scopes"("consentId", "scopeKey");

-- CreateIndex
CREATE INDEX "property_authority_claims_propertyId_claimantUserId_idx" ON "property_authority_claims"("propertyId", "claimantUserId");

-- CreateIndex
CREATE INDEX "data_access_grants_entityType_entityId_idx" ON "data_access_grants"("entityType", "entityId");

-- CreateIndex
CREATE INDEX "inspections_requestId_status_idx" ON "inspections"("requestId", "status");

-- CreateIndex
CREATE UNIQUE INDEX "inspection_assignments_inspectionId_userId_role_key" ON "inspection_assignments"("inspectionId", "userId", "role");

-- CreateIndex
CREATE UNIQUE INDEX "inspection_checklists_name_version_key" ON "inspection_checklists"("name", "version");

-- CreateIndex
CREATE INDEX "inspection_responses_inspectionId_questionKey_idx" ON "inspection_responses"("inspectionId", "questionKey");

-- CreateIndex
CREATE UNIQUE INDEX "valuation_cases_requestId_key" ON "valuation_cases"("requestId");

-- CreateIndex
CREATE UNIQUE INDEX "valuation_methods_code_key" ON "valuation_methods"("code");

-- CreateIndex
CREATE UNIQUE INDEX "case_valuation_methods_caseId_methodId_key" ON "case_valuation_methods"("caseId", "methodId");

-- CreateIndex
CREATE UNIQUE INDEX "valuation_inputs_caseId_inputKey_key" ON "valuation_inputs"("caseId", "inputKey");

-- CreateIndex
CREATE UNIQUE INDEX "calculation_versions_calculationId_versionNumber_key" ON "calculation_versions"("calculationId", "versionNumber");

-- CreateIndex
CREATE UNIQUE INDEX "report_versions_reportId_versionNumber_key" ON "report_versions"("reportId", "versionNumber");

-- CreateIndex
CREATE UNIQUE INDEX "report_sections_reportVersionId_sectionKey_key" ON "report_sections"("reportVersionId", "sectionKey");

-- CreateIndex
CREATE UNIQUE INDEX "report_verification_tokens_tokenHash_key" ON "report_verification_tokens"("tokenHash");

-- CreateIndex
CREATE UNIQUE INDEX "storage_objects_storageKey_key" ON "storage_objects"("storageKey");

-- CreateIndex
CREATE INDEX "documents_organisationId_createdAt_idx" ON "documents"("organisationId", "createdAt");

-- CreateIndex
CREATE UNIQUE INDEX "document_versions_documentId_versionNumber_key" ON "document_versions"("documentId", "versionNumber");

-- CreateIndex
CREATE INDEX "document_links_entityType_entityId_idx" ON "document_links"("entityType", "entityId");

-- CreateIndex
CREATE UNIQUE INDEX "loan_applications_bankOrganisationId_reference_key" ON "loan_applications"("bankOrganisationId", "reference");

-- CreateIndex
CREATE UNIQUE INDEX "loan_property_collateral_loanApplicationId_propertyId_key" ON "loan_property_collateral"("loanApplicationId", "propertyId");

-- CreateIndex
CREATE UNIQUE INDEX "bank_valuation_requests_bankOrganisationId_valuationRequest_key" ON "bank_valuation_requests"("bankOrganisationId", "valuationRequestId");

-- CreateIndex
CREATE UNIQUE INDEX "bank_report_acceptances_reportId_bankOrganisationId_key" ON "bank_report_acceptances"("reportId", "bankOrganisationId");

-- CreateIndex
CREATE UNIQUE INDEX "bank_case_references_bankOrganisationId_reference_key" ON "bank_case_references"("bankOrganisationId", "reference");

-- CreateIndex
CREATE UNIQUE INDEX "professional_standards_code_key" ON "professional_standards"("code");

-- CreateIndex
CREATE UNIQUE INDEX "report_templates_name_version_key" ON "report_templates"("name", "version");

-- CreateIndex
CREATE UNIQUE INDEX "fee_schedules_name_version_key" ON "fee_schedules"("name", "version");

-- CreateIndex
CREATE UNIQUE INDEX "integration_partners_name_key" ON "integration_partners"("name");

-- CreateIndex
CREATE UNIQUE INDEX "integrations_partnerId_name_key" ON "integrations"("partnerId", "name");

-- CreateIndex
CREATE UNIQUE INDEX "integration_endpoints_integrationId_name_key" ON "integration_endpoints"("integrationId", "name");

-- CreateIndex
CREATE UNIQUE INDEX "integration_permissions_integrationId_permissionKey_key" ON "integration_permissions"("integrationId", "permissionKey");

-- CreateIndex
CREATE UNIQUE INDEX "source_dataset_versions_dataSourceId_versionRef_key" ON "source_dataset_versions"("dataSourceId", "versionRef");

-- CreateIndex
CREATE INDEX "notifications_recipientUserId_createdAt_idx" ON "notifications"("recipientUserId", "createdAt");

-- CreateIndex
CREATE UNIQUE INDEX "notification_preferences_userId_channel_notificationType_key" ON "notification_preferences"("userId", "channel", "notificationType");

-- CreateIndex
CREATE INDEX "case_threads_entityType_entityId_idx" ON "case_threads"("entityType", "entityId");

-- CreateIndex
CREATE UNIQUE INDEX "invoices_invoiceNumber_key" ON "invoices"("invoiceNumber");

-- CreateIndex
CREATE INDEX "audit_events_entityType_entityId_idx" ON "audit_events"("entityType", "entityId");

-- CreateIndex
CREATE INDEX "audit_events_actingOrganisationId_createdAt_idx" ON "audit_events"("actingOrganisationId", "createdAt");

-- CreateIndex
CREATE INDEX "data_access_events_subjectUserId_createdAt_idx" ON "data_access_events"("subjectUserId", "createdAt");

-- CreateIndex
CREATE UNIQUE INDEX "retention_policies_name_key" ON "retention_policies"("name");

-- CreateIndex
CREATE INDEX "user_security_events_userId_createdAt_idx" ON "user_security_events"("userId", "createdAt");

-- CreateIndex
CREATE INDEX "login_attempts_email_createdAt_idx" ON "login_attempts"("email", "createdAt");

-- AddForeignKey
ALTER TABLE "user_credentials" ADD CONSTRAINT "user_credentials_userId_fkey" FOREIGN KEY ("userId") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "user_sessions" ADD CONSTRAINT "user_sessions_userId_fkey" FOREIGN KEY ("userId") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "organisation_memberships" ADD CONSTRAINT "organisation_memberships_userId_fkey" FOREIGN KEY ("userId") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "organisation_memberships" ADD CONSTRAINT "organisation_memberships_organisationId_fkey" FOREIGN KEY ("organisationId") REFERENCES "organisations"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "organisation_memberships" ADD CONSTRAINT "organisation_memberships_branchId_fkey" FOREIGN KEY ("branchId") REFERENCES "organisation_branches"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "organisation_invitations" ADD CONSTRAINT "organisation_invitations_organisationId_fkey" FOREIGN KEY ("organisationId") REFERENCES "organisations"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "organisation_branches" ADD CONSTRAINT "organisation_branches_organisationId_fkey" FOREIGN KEY ("organisationId") REFERENCES "organisations"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "roles" ADD CONSTRAINT "roles_organisationId_fkey" FOREIGN KEY ("organisationId") REFERENCES "organisations"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "role_permissions" ADD CONSTRAINT "role_permissions_roleId_fkey" FOREIGN KEY ("roleId") REFERENCES "roles"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "role_permissions" ADD CONSTRAINT "role_permissions_permissionId_fkey" FOREIGN KEY ("permissionId") REFERENCES "permissions"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "membership_roles" ADD CONSTRAINT "membership_roles_membershipId_fkey" FOREIGN KEY ("membershipId") REFERENCES "organisation_memberships"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "membership_roles" ADD CONSTRAINT "membership_roles_roleId_fkey" FOREIGN KEY ("roleId") REFERENCES "roles"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "citizen_profiles" ADD CONSTRAINT "citizen_profiles_userId_fkey" FOREIGN KEY ("userId") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "bank_user_profiles" ADD CONSTRAINT "bank_user_profiles_userId_fkey" FOREIGN KEY ("userId") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "valuer_profiles" ADD CONSTRAINT "valuer_profiles_userId_fkey" FOREIGN KEY ("userId") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "government_user_profiles" ADD CONSTRAINT "government_user_profiles_userId_fkey" FOREIGN KEY ("userId") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "platform_admin_profiles" ADD CONSTRAINT "platform_admin_profiles_userId_fkey" FOREIGN KEY ("userId") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "valuation_firms" ADD CONSTRAINT "valuation_firms_organisationId_fkey" FOREIGN KEY ("organisationId") REFERENCES "organisations"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "government_institutions" ADD CONSTRAINT "government_institutions_organisationId_fkey" FOREIGN KEY ("organisationId") REFERENCES "organisations"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "bank_institutions" ADD CONSTRAINT "bank_institutions_organisationId_fkey" FOREIGN KEY ("organisationId") REFERENCES "organisations"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "bank_branches" ADD CONSTRAINT "bank_branches_bankInstitutionId_fkey" FOREIGN KEY ("bankInstitutionId") REFERENCES "bank_institutions"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "property_identifiers" ADD CONSTRAINT "property_identifiers_propertyId_fkey" FOREIGN KEY ("propertyId") REFERENCES "properties"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "parcel_geometries" ADD CONSTRAINT "parcel_geometries_propertyId_fkey" FOREIGN KEY ("propertyId") REFERENCES "properties"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "property_addresses" ADD CONSTRAINT "property_addresses_propertyId_fkey" FOREIGN KEY ("propertyId") REFERENCES "properties"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "source_connectors" ADD CONSTRAINT "source_connectors_dataSourceId_fkey" FOREIGN KEY ("dataSourceId") REFERENCES "data_sources"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "connector_runs" ADD CONSTRAINT "connector_runs_connectorId_fkey" FOREIGN KEY ("connectorId") REFERENCES "source_connectors"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "connector_run_items" ADD CONSTRAINT "connector_run_items_connectorRunId_fkey" FOREIGN KEY ("connectorRunId") REFERENCES "connector_runs"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "property_observations" ADD CONSTRAINT "property_observations_propertyId_fkey" FOREIGN KEY ("propertyId") REFERENCES "properties"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "property_observations" ADD CONSTRAINT "property_observations_sourceId_fkey" FOREIGN KEY ("sourceId") REFERENCES "data_sources"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "property_observations" ADD CONSTRAINT "property_observations_connectorRunId_fkey" FOREIGN KEY ("connectorRunId") REFERENCES "connector_runs"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "observation_evidence" ADD CONSTRAINT "observation_evidence_observationId_fkey" FOREIGN KEY ("observationId") REFERENCES "property_observations"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "valuation_requests" ADD CONSTRAINT "valuation_requests_purposeId_fkey" FOREIGN KEY ("purposeId") REFERENCES "valuation_purposes"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "valuation_request_parties" ADD CONSTRAINT "valuation_request_parties_requestId_fkey" FOREIGN KEY ("requestId") REFERENCES "valuation_requests"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "valuation_request_status_history" ADD CONSTRAINT "valuation_request_status_history_requestId_fkey" FOREIGN KEY ("requestId") REFERENCES "valuation_requests"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "request_property_links" ADD CONSTRAINT "request_property_links_requestId_fkey" FOREIGN KEY ("requestId") REFERENCES "valuation_requests"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "request_property_links" ADD CONSTRAINT "request_property_links_propertyId_fkey" FOREIGN KEY ("propertyId") REFERENCES "properties"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "request_assignments" ADD CONSTRAINT "request_assignments_requestId_fkey" FOREIGN KEY ("requestId") REFERENCES "valuation_requests"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "assignment_responses" ADD CONSTRAINT "assignment_responses_assignmentId_fkey" FOREIGN KEY ("assignmentId") REFERENCES "request_assignments"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "request_notes" ADD CONSTRAINT "request_notes_requestId_fkey" FOREIGN KEY ("requestId") REFERENCES "valuation_requests"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "consents" ADD CONSTRAINT "consents_requestId_fkey" FOREIGN KEY ("requestId") REFERENCES "valuation_requests"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "consent_parties" ADD CONSTRAINT "consent_parties_consentId_fkey" FOREIGN KEY ("consentId") REFERENCES "consents"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "consent_scopes" ADD CONSTRAINT "consent_scopes_consentId_fkey" FOREIGN KEY ("consentId") REFERENCES "consents"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "consent_events" ADD CONSTRAINT "consent_events_consentId_fkey" FOREIGN KEY ("consentId") REFERENCES "consents"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "inspection_assignments" ADD CONSTRAINT "inspection_assignments_inspectionId_fkey" FOREIGN KEY ("inspectionId") REFERENCES "inspections"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "inspection_locations" ADD CONSTRAINT "inspection_locations_inspectionId_fkey" FOREIGN KEY ("inspectionId") REFERENCES "inspections"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "inspection_photos" ADD CONSTRAINT "inspection_photos_inspectionId_fkey" FOREIGN KEY ("inspectionId") REFERENCES "inspections"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "inspection_documents" ADD CONSTRAINT "inspection_documents_inspectionId_fkey" FOREIGN KEY ("inspectionId") REFERENCES "inspections"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "case_valuation_methods" ADD CONSTRAINT "case_valuation_methods_caseId_fkey" FOREIGN KEY ("caseId") REFERENCES "valuation_cases"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "case_valuation_methods" ADD CONSTRAINT "case_valuation_methods_methodId_fkey" FOREIGN KEY ("methodId") REFERENCES "valuation_methods"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "calculation_versions" ADD CONSTRAINT "calculation_versions_calculationId_fkey" FOREIGN KEY ("calculationId") REFERENCES "valuation_calculations"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "comparable_adjustments" ADD CONSTRAINT "comparable_adjustments_comparablePropertyId_fkey" FOREIGN KEY ("comparablePropertyId") REFERENCES "comparable_properties"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "reports" ADD CONSTRAINT "reports_caseId_fkey" FOREIGN KEY ("caseId") REFERENCES "valuation_cases"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "report_versions" ADD CONSTRAINT "report_versions_reportId_fkey" FOREIGN KEY ("reportId") REFERENCES "reports"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "report_sections" ADD CONSTRAINT "report_sections_reportVersionId_fkey" FOREIGN KEY ("reportVersionId") REFERENCES "report_versions"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "report_documents" ADD CONSTRAINT "report_documents_reportVersionId_fkey" FOREIGN KEY ("reportVersionId") REFERENCES "report_versions"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "documents" ADD CONSTRAINT "documents_ownerUserId_fkey" FOREIGN KEY ("ownerUserId") REFERENCES "users"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "document_versions" ADD CONSTRAINT "document_versions_documentId_fkey" FOREIGN KEY ("documentId") REFERENCES "documents"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "document_versions" ADD CONSTRAINT "document_versions_storageObjectId_fkey" FOREIGN KEY ("storageObjectId") REFERENCES "storage_objects"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "document_links" ADD CONSTRAINT "document_links_documentId_fkey" FOREIGN KEY ("documentId") REFERENCES "documents"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "integrations" ADD CONSTRAINT "integrations_partnerId_fkey" FOREIGN KEY ("partnerId") REFERENCES "integration_partners"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "integration_endpoints" ADD CONSTRAINT "integration_endpoints_integrationId_fkey" FOREIGN KEY ("integrationId") REFERENCES "integrations"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "case_messages" ADD CONSTRAINT "case_messages_threadId_fkey" FOREIGN KEY ("threadId") REFERENCES "case_threads"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "invoice_items" ADD CONSTRAINT "invoice_items_invoiceId_fkey" FOREIGN KEY ("invoiceId") REFERENCES "invoices"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "audit_events" ADD CONSTRAINT "audit_events_actorUserId_fkey" FOREIGN KEY ("actorUserId") REFERENCES "users"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "user_security_events" ADD CONSTRAINT "user_security_events_userId_fkey" FOREIGN KEY ("userId") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

