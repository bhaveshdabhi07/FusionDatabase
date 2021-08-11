CREATE TABLE [dbo].[SBFBenefit] (
  [BenefitID] [int] IDENTITY,
  [MemberTypeID] [int] NULL,
  [MedicalTypeID] [int] NULL,
  [MaxBenefit] [float] NULL,
  [Limitations] [nvarchar](max) NULL,
  CONSTRAINT [PK_SBFBenefit] PRIMARY KEY CLUSTERED ([BenefitID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO