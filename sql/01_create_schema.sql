/* DRAFT / NON-PRODUCTION. Run only in an approved development database after DBA review.
   Schema, audit and policy structures are a starting point; no approved thresholds assumed. */
USE [Metrics_data];
GO
IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name='meta') EXEC('CREATE SCHEMA meta');
IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name='rules') EXEC('CREATE SCHEMA rules');
IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name='prod') EXEC('CREATE SCHEMA prod');
IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name='publish') EXEC('CREATE SCHEMA publish');
IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name='audit') EXEC('CREATE SCHEMA audit');
GO
IF OBJECT_ID('rules.RuleSet','U') IS NULL
CREATE TABLE rules.RuleSet (
  RuleSetID bigint IDENTITY PRIMARY KEY,
  Name nvarchar(150) NOT NULL, Version nvarchar(30) NOT NULL,
  ApprovalStatus varchar(20) NOT NULL CHECK (ApprovalStatus IN ('DRAFT','APPROVED','RETIRED')),
  ApprovedBy nvarchar(150) NULL, ApprovedAt datetime2 NULL,
  EffectiveFrom date NULL, EffectiveTo date NULL,
  CONSTRAINT UQ_RuleSet UNIQUE(Name,Version),
  CONSTRAINT CK_RuleSetApproval CHECK (ApprovalStatus <> 'APPROVED' OR (ApprovedBy IS NOT NULL AND ApprovedAt IS NOT NULL))
);
IF OBJECT_ID('rules.DisclosureRule','U') IS NULL
CREATE TABLE rules.DisclosureRule (
  RuleID bigint IDENTITY PRIMARY KEY, RuleSetID bigint NOT NULL REFERENCES rules.RuleSet(RuleSetID),
  MeasureType varchar(40) NOT NULL, SourceAgency nvarchar(80) NULL,
  RuleType varchar(50) NOT NULL, ParameterJson nvarchar(max) NOT NULL,
  Priority int NOT NULL DEFAULT 100, Active bit NOT NULL DEFAULT 1,
  CONSTRAINT CK_RuleJson CHECK (ISJSON(ParameterJson)=1)
);
IF OBJECT_ID('prod.MetricRun','U') IS NULL
CREATE TABLE prod.MetricRun (
  MetricRunID uniqueidentifier NOT NULL PRIMARY KEY,
  MetricVersion nvarchar(50) NOT NULL, QAStatus varchar(20) NOT NULL CHECK(QAStatus IN ('PENDING','PASS','FAIL')),
  SourceSnapshotID nvarchar(100) NOT NULL, CreatedAt datetime2 NOT NULL DEFAULT SYSUTCDATETIME()
);
IF OBJECT_ID('prod.MetricCell','U') IS NULL
CREATE TABLE prod.MetricCell (
  CellID bigint IDENTITY PRIMARY KEY, MetricRunID uniqueidentifier NOT NULL REFERENCES prod.MetricRun(MetricRunID),
  MetricID nvarchar(100) NOT NULL, CohortYear smallint NULL, GeoLevel nvarchar(40) NOT NULL,
  GeoID nvarchar(70) NOT NULL, DomainKey nvarchar(100) NULL, DimKey nvarchar(300) NOT NULL,
  MeasureType varchar(40) NOT NULL, Numerator bigint NULL, Denominator bigint NULL,
  CountValue bigint NULL, RateValue decimal(19,10) NULL, DataStatus varchar(30) NOT NULL,
  CHECK (Denominator IS NULL OR Denominator>=0),
  CHECK (DataStatus IN ('VALID','ZERO','MISSING','INAPPLICABLE','SOURCE_SUPPRESSED'))
);
IF OBJECT_ID('meta.CellEquation','U') IS NULL
CREATE TABLE meta.CellEquation (
  EquationID bigint NOT NULL, CellID bigint NOT NULL REFERENCES prod.MetricCell(CellID),
  Coefficient decimal(19,6) NOT NULL, RightHandSide decimal(28,6) NOT NULL DEFAULT 0,
  RelationshipType varchar(40) NOT NULL, PRIMARY KEY(EquationID,CellID)
); -- This starter table supports linear additive equations only; validate partition semantics.
IF OBJECT_ID('publish.Release','U') IS NULL
CREATE TABLE publish.Release (
  ReleaseID uniqueidentifier NOT NULL PRIMARY KEY, MetricRunID uniqueidentifier NOT NULL REFERENCES prod.MetricRun(MetricRunID),
  RuleSetID bigint NOT NULL REFERENCES rules.RuleSet(RuleSetID),
  ReleaseName nvarchar(160) NOT NULL, ScopeJson nvarchar(max) NOT NULL,
  State varchar(25) NOT NULL DEFAULT 'DRAFT' CHECK(State IN ('DRAFT','SELECTED','BLOCKED','SDC_PASSED','REVIEWED','APPROVED','PUBLISHED','RETIRED')),
  ApprovedBy nvarchar(150) NULL, ApprovedAt datetime2 NULL, PublishedAt datetime2 NULL, SnapshotHash varbinary(32) NULL,
  CHECK(ISJSON(ScopeJson)=1),
  CHECK(State NOT IN ('APPROVED','PUBLISHED') OR (ApprovedBy IS NOT NULL AND ApprovedAt IS NOT NULL))
);
IF OBJECT_ID('publish.ReleaseCell','U') IS NULL
CREATE TABLE publish.ReleaseCell (
  ReleaseID uniqueidentifier NOT NULL REFERENCES publish.Release(ReleaseID),
  CellID bigint NOT NULL REFERENCES prod.MetricCell(CellID),
  Selected bit NOT NULL DEFAULT 1, IsSuppressed bit NOT NULL DEFAULT 0,
  PublicValue decimal(28,10) NULL, DisplayText nvarchar(80) NULL,
  PRIMARY KEY(ReleaseID,CellID),
  CHECK (NOT (IsSuppressed=1 AND PublicValue IS NOT NULL))
);
IF OBJECT_ID('publish.SuppressionDecision','U') IS NULL
CREATE TABLE publish.SuppressionDecision (
  DecisionID bigint IDENTITY PRIMARY KEY, ReleaseID uniqueidentifier NOT NULL REFERENCES publish.Release(ReleaseID),
  CellID bigint NOT NULL REFERENCES prod.MetricCell(CellID), RuleID bigint NULL REFERENCES rules.DisclosureRule(RuleID),
  SuppressionType varchar(20) NOT NULL CHECK(SuppressionType IN ('PRIMARY','COMPLEMENTARY')),
  Iteration int NOT NULL CHECK(Iteration>=0), ReasonCode varchar(80) NOT NULL,
  CreatedAt datetime2 NOT NULL DEFAULT SYSUTCDATETIME()
);
IF OBJECT_ID('audit.Validation','U') IS NULL
CREATE TABLE audit.Validation (
  ValidationID bigint IDENTITY PRIMARY KEY, ReleaseID uniqueidentifier NOT NULL REFERENCES publish.Release(ReleaseID),
  TestName nvarchar(120) NOT NULL, TestStatus varchar(10) NOT NULL CHECK(TestStatus IN ('PASS','FAIL','SKIP')),
  EvidenceJson nvarchar(max) NULL, ExecutedAt datetime2 NOT NULL DEFAULT SYSUTCDATETIME(),
  CHECK(EvidenceJson IS NULL OR ISJSON(EvidenceJson)=1)
);
GO
/* SECURITY REQUIRED BEFORE USE: grant writer rights only to service roles; public roles must
   never access prod.MetricCell, meta.CellEquation, private decisions or audit evidence.
   Create public-only views after a release has been fully approved, validated and hashed. */
