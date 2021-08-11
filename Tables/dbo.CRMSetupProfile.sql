CREATE TABLE [dbo].[CRMSetupProfile] (
  [ProfileID] [int] IDENTITY,
  [SectionToReplicate] [int] NULL,
  [ProfileName] [varchar](100) NULL,
  [isDefault] [bit] NULL,
  CONSTRAINT [PK_CRMSetupProfile] PRIMARY KEY CLUSTERED ([ProfileID])
)
ON [PRIMARY]
GO