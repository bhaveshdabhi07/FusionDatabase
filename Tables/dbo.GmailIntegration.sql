CREATE TABLE [dbo].[GmailIntegration] (
  [ID] [int] NOT NULL,
  [FosUserID] [int] NULL,
  [Subject] [varchar](250) NULL,
  [Location] [varchar](250) NULL,
  [StartDate] [varchar](250) NULL,
  [EndDate] [varchar](250) NULL,
  [Description] [varchar](3000) NULL,
  [Notes] [varchar](3000) NULL,
  [DateSyncd] [datetime] NULL,
  [Project] [varchar](350) NULL,
  [EntityID] [int] NULL,
  [EntityContactID] [int] NULL,
  [StartTime] [varchar](250) NULL,
  [EndTime] [varchar](250) NULL,
  [ApptID] [int] NULL,
  CONSTRAINT [PK_GmailIntegration] PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
GO