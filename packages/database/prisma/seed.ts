import { PrismaClient } from "@prisma/client";

const prisma = new PrismaClient();

const permissions = [
  "citizen.profile.manage",
  "valuation_request.create",
  "valuation_request.view_own",
  "valuation_request.submit",
  "valuation_request.cancel",
  "valuation_request.assign",
  "valuation_request.track",
  "valuation_request.link_bank",
  "consent.create",
  "consent.revoke",
  "consent.view",
  "document.upload",
  "document.view_own",
  "document.view_authorised",
  "document.delete_draft",
  "bank.organisation.manage",
  "bank.branch.manage",
  "bank.user.manage",
  "bank.request.create",
  "bank.request.view",
  "bank.report.review",
  "bank.report.accept",
  "bank.revaluation.request",
  "valuer.profile.manage",
  "valuer.assignment.view",
  "valuer.assignment.accept",
  "valuer.assignment.decline",
  "valuer.conflict.declare",
  "valuer.inspection.create",
  "valuer.inspection.submit",
  "valuer.observation.create",
  "valuer.comparable.manage",
  "valuer.calculation.manage",
  "valuer.report.create",
  "valuer.report.submit",
  "valuer.report.amend",
  "valuer.report.sign",
  "review.case.view",
  "review.report.review",
  "review.report.approve",
  "review.report.return",
  "irpv.valuer.verify",
  "irpv.firm.verify",
  "irpv.standard.manage",
  "irpv.template.manage",
  "irpv.quality_review",
  "irpv.complaint.review",
  "irpv.audit.view",
  "government.connector.manage",
  "government.source.manage",
  "government.dataset.view",
  "government.analytics.view",
  "property.resolve",
  "property.view_authorised",
  "property.observation.view",
  "property.conflict.resolve",
  "audit.view_organisation",
  "audit.view_platform",
  "platform.organisation.manage",
  "platform.user.support",
  "platform.integration.manage",
  "platform.security.manage",
  "platform.settings.manage"
];

async function main() {
  for (const key of permissions) {
    await prisma.permission.upsert({
      where: { key },
      create: { key, description: `Fictional development permission for ${key}.` },
      update: {}
    });
  }

  const orgs = await Promise.all([
    prisma.organisation.upsert({ where: { type_name: { type: "RVIP_OPERATOR", name: "RVIP Mock Operator" } }, create: { type: "RVIP_OPERATOR", name: "RVIP Mock Operator", status: "VERIFIED" }, update: {} }),
    prisma.organisation.upsert({ where: { type_name: { type: "BANK", name: "Umucyo Mock Bank" } }, create: { type: "BANK", name: "Umucyo Mock Bank", status: "VERIFIED" }, update: {} }),
    prisma.organisation.upsert({ where: { type_name: { type: "VALUATION_FIRM", name: "Kigali Fictional Valuers Ltd" } }, create: { type: "VALUATION_FIRM", name: "Kigali Fictional Valuers Ltd", status: "VERIFIED" }, update: {} }),
    prisma.organisation.upsert({ where: { type_name: { type: "IRPV", name: "Mock IRPV Registry" } }, create: { type: "IRPV", name: "Mock IRPV Registry", status: "VERIFIED" }, update: {} }),
    prisma.organisation.upsert({ where: { type_name: { type: "NATIONAL_LAND_AUTHORITY", name: "Mock National Land Authority" } }, create: { type: "NATIONAL_LAND_AUTHORITY", name: "Mock National Land Authority", status: "VERIFIED" }, update: {} }),
    prisma.organisation.upsert({ where: { type_name: { type: "GOVERNMENT_INSTITUTION", name: "Mock Planning Authority" } }, create: { type: "GOVERNMENT_INSTITUTION", name: "Mock Planning Authority", status: "VERIFIED" }, update: {} })
  ]);
  const [operatorOrg, bankOrg, firmOrg, irpvOrg, landOrg, planningOrg] = orgs;

  await prisma.bankInstitution.upsert({ where: { organisationId: bankOrg.id }, create: { organisationId: bankOrg.id, regulatorRef: "MOCK-BNR-001", verificationStatus: "VERIFIED" }, update: {} });
  await prisma.valuationFirm.upsert({ where: { organisationId: firmOrg.id }, create: { organisationId: firmOrg.id, licenceRef: "MOCK-FIRM-001", verificationStatus: "VERIFIED" }, update: {} });
  await prisma.governmentInstitution.upsert({ where: { organisationId: landOrg.id }, create: { organisationId: landOrg.id, mandate: "Fictional LAIS data provider", verificationStatus: "VERIFIED" }, update: {} });
  await prisma.governmentInstitution.upsert({ where: { organisationId: planningOrg.id }, create: { organisationId: planningOrg.id, mandate: "Fictional planning data provider", verificationStatus: "VERIFIED" }, update: {} });

  await prisma.organisationBranch.createMany({
    data: [
      { organisationId: bankOrg.id, name: "Kigali Central Mock Branch", code: "KGL-C" },
      { organisationId: bankOrg.id, name: "Musanze Mock Branch", code: "MSZ" }
    ],
    skipDuplicates: true
  });

  const citizen = await prisma.user.upsert({ where: { email: "citizen.demo@example.test" }, create: { email: "citizen.demo@example.test", displayName: "Fictional Citizen A", category: "CITIZEN" }, update: {} });
  const bankAdmin = await prisma.user.upsert({ where: { email: "bank.admin@example.test" }, create: { email: "bank.admin@example.test", displayName: "Fictional Bank Admin", category: "BANK_USER" }, update: {} });
  const loanOfficer = await prisma.user.upsert({ where: { email: "loan.officer@example.test" }, create: { email: "loan.officer@example.test", displayName: "Fictional Loan Officer", category: "BANK_USER" }, update: {} });
  const valuer = await prisma.user.upsert({ where: { email: "valuer.demo@example.test" }, create: { email: "valuer.demo@example.test", displayName: "Fictional Professional Valuer", category: "VALUER_USER" }, update: {} });
  const reviewer = await prisma.user.upsert({ where: { email: "reviewer.demo@example.test" }, create: { email: "reviewer.demo@example.test", displayName: "Fictional Senior Reviewer", category: "VALUER_USER" }, update: {} });
  const irpvUser = await prisma.user.upsert({ where: { email: "irpv.demo@example.test" }, create: { email: "irpv.demo@example.test", displayName: "Fictional IRPV Officer", category: "GOVERNMENT_USER" }, update: {} });
  const govUser = await prisma.user.upsert({ where: { email: "government.demo@example.test" }, create: { email: "government.demo@example.test", displayName: "Fictional Government Data Officer", category: "GOVERNMENT_USER" }, update: {} });
  const admin = await prisma.user.upsert({ where: { email: "platform.admin@example.test" }, create: { email: "platform.admin@example.test", displayName: "Fictional Platform Administrator", category: "PLATFORM_ADMIN" }, update: {} });

  await prisma.citizenProfile.upsert({ where: { userId: citizen.id }, create: { userId: citizen.id, identityStatus: "MOCK_VERIFIED" }, update: {} });
  await prisma.bankUserProfile.upsert({ where: { userId: bankAdmin.id }, create: { userId: bankAdmin.id, jobTitle: "Mock Bank Administrator" }, update: {} });
  await prisma.bankUserProfile.upsert({ where: { userId: loanOfficer.id }, create: { userId: loanOfficer.id, jobTitle: "Mock Loan Officer" }, update: {} });
  await prisma.valuerProfile.upsert({ where: { userId: valuer.id }, create: { userId: valuer.id, registrationNumber: "MOCK-VAL-001" }, update: {} });
  await prisma.valuerProfile.upsert({ where: { userId: reviewer.id }, create: { userId: reviewer.id, registrationNumber: "MOCK-VAL-002" }, update: {} });
  await prisma.governmentUserProfile.upsert({ where: { userId: irpvUser.id }, create: { userId: irpvUser.id, department: "Mock Professional Oversight" }, update: {} });
  await prisma.governmentUserProfile.upsert({ where: { userId: govUser.id }, create: { userId: govUser.id, department: "Mock Data Services" }, update: {} });
  await prisma.platformAdminProfile.upsert({ where: { userId: admin.id }, create: { userId: admin.id, supportTier: "RESTRICTED" }, update: {} });

  const property = await prisma.property.create({ data: { primaryIdentifier: "MOCK-UPI-KGL-0001" } });
  await prisma.propertyIdentifier.create({ data: { propertyId: property.id, scheme: "MOCK_UPI", value: "mock-upi-kgl-0001", normalizedValue: "MOCK-UPI-KGL-0001" } });
  await prisma.parcelGeometry.create({ data: { propertyId: property.id, srid: 4326, geometryHash: "mock-geometry-hash-001", retrievedAt: new Date() } });

  const laisSource = await prisma.dataSource.upsert({
    where: { name: "LAIS Mock" },
    create: { name: "LAIS Mock", classification: "CONFIDENTIAL", reliabilityScore: "0.90" },
    update: {}
  });
  const planningSource = await prisma.dataSource.upsert({
    where: { name: "Planning Mock" },
    create: { name: "Planning Mock", classification: "INTERNAL", reliabilityScore: "0.75" },
    update: {}
  });
  await prisma.dataSource.upsert({
    where: { name: "Roads Mock" },
    create: { name: "Roads Mock", classification: "INTERNAL", reliabilityScore: "0.70" },
    update: {}
  });
  await prisma.dataSource.upsert({
    where: { name: "Environment Mock" },
    create: { name: "Environment Mock", classification: "INTERNAL", reliabilityScore: "0.70" },
    update: {}
  });

  const now = new Date();
  await prisma.propertyObservation.createMany({
    data: [
      { propertyId: property.id, fieldPath: "parcel.area_sqm", valueType: "NUMBER", numericValue: "500", unit: "sqm", sourceId: laisSource.id, observedAt: now, retrievedAt: now, confidenceScore: "0.92", verificationStatus: "VERIFIED", classification: "CONFIDENTIAL", rawPayloadHash: "hash-a" },
      { propertyId: property.id, fieldPath: "parcel.area_sqm", valueType: "NUMBER", numericValue: "520", unit: "sqm", sourceId: planningSource.id, observedAt: now, retrievedAt: now, confidenceScore: "0.64", verificationStatus: "PENDING", classification: "INTERNAL", rawPayloadHash: "hash-b" }
    ]
  });

  const purpose = await prisma.valuationPurpose.upsert({ where: { code: "MORTGAGE" }, create: { code: "MORTGAGE", label: "Mortgage lending" }, update: {} });
  const request = await prisma.valuationRequest.create({ data: { requestNumber: "RVIP-DEMO-0001", createdByUserId: citizen.id, purposeId: purpose.id, status: "VALUER_ASSIGNED", loanReference: "FICTIONAL-LOAN-001", submittedAt: now } });
  await prisma.requestPropertyLink.create({ data: { requestId: request.id, propertyId: property.id, linkType: "SUBJECT" } });
  await prisma.consent.create({ data: { requestId: request.id, propertyId: property.id, giverUserId: citizen.id, recipientOrganisationId: bankOrg.id, purpose: "Mortgage valuation", method: "DEVELOPMENT_SEED", status: "ACTIVE", startsAt: now } });
  await prisma.requestAssignment.create({ data: { requestId: request.id, assignedOrganisationId: firmOrg.id, assignedValuerUserId: valuer.id, status: "ACCEPTED" } });
  await prisma.inspection.create({ data: { requestId: request.id, propertyId: property.id, status: "SUBMITTED", scheduledAt: now, submittedAt: now } });
  const valuationCase = await prisma.valuationCase.create({ data: { requestId: request.id, leadValuerUserId: valuer.id, status: "UNDER_REVIEW" } });
  const report = await prisma.report.create({ data: { caseId: valuationCase.id, status: "SUBMITTED_FOR_REVIEW" } });
  await prisma.reportVersion.create({ data: { reportId: report.id, versionNumber: 1, status: "SUBMITTED_FOR_REVIEW", createdByUserId: valuer.id, contentHash: "mock-report-hash-001" } });
  await prisma.auditEvent.create({ data: { actorUserId: admin.id, actingOrganisationId: operatorOrg.id, action: "seed.demo_data.created", entityType: "valuation_request", entityId: request.id, safeMetadata: { fictional: true } } });
}

main().finally(async () => prisma.$disconnect());
