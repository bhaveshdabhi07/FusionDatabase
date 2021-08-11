CREATE TABLE [dbo].[MemberBenefits] (
  [MemberBenefitID] [int] IDENTITY,
  [MemberID] [int] NULL,
  [Period] [int] NULL,
  [MemberTypeID] [int] NULL,
  [MedicalTypeID] [int] NULL,
  [StartDate] [datetime] NULL,
  [EndDate] [datetime] NULL,
  [Allocated] [float] NULL,
  [ClaimToDate] [float] NULL,
  [NoOfDependents] [int] NULL,
  CONSTRAINT [PK_MemberBenefits] PRIMARY KEY CLUSTERED ([MemberBenefitID])
)
ON [PRIMARY]
GO