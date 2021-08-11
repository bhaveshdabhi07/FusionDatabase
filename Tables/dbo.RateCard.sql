CREATE TABLE [dbo].[RateCard] (
  [RateCardID] [int] IDENTITY,
  [IsSaved] [bit] NULL,
  [EntityID] [int] NOT NULL,
  [ProjectID] [int] NOT NULL,
  [StatusID] [int] NULL,
  [StartDate] [datetime] NULL,
  [EndDate] [datetime] NULL,
  [NeverExpire] [bit] NULL,
  [StaffIDs] [varchar](2000) NULL,
  [ModuleIDs] [varchar](2000) NULL,
  [ModulesID] [varchar](2000) NULL,
  CONSTRAINT [PK_RateCard] PRIMARY KEY CLUSTERED ([RateCardID])
)
ON [PRIMARY]
GO