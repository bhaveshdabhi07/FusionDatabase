CREATE TABLE [dbo].[SBF_CLAIM_MASTER] (
  [ClaimID] [bigint] IDENTITY,
  [MemberID] [int] NULL,
  [PractitionerID] [int] NULL,
  [Reference] [varchar](5000) NULL,
  [Comments] [nvarchar](max) NULL,
  [ProcessDate] [datetime] NULL,
  [ProcessedBy] [int] NULL,
  [ClaimAmount] [float] NULL,
  [MemberContribution] [float] NULL,
  [Status] [varchar](1000) NULL,
  [ClaimDate] [datetime] NULL,
  [AttachmentURL] [nvarchar](max) NULL,
  [ClaimedThroughHospitalPlan] [bit] NULL,
  [DeclineComments] [nvarchar](max) NULL,
  CONSTRAINT [PK_SBF_CLAIM_MASTER] PRIMARY KEY CLUSTERED ([ClaimID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO