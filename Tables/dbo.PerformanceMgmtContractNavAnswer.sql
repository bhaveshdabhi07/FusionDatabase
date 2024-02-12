CREATE TABLE [dbo].[PerformanceMgmtContractNavAnswer] (
  [ID] [int] IDENTITY,
  [NavQuestionID] [int] NOT NULL,
  [Answer] [varchar](max) NULL,
  [UserID] [int] NOT NULL,
  [Comment] [varchar](max) NULL,
  [RatingId] [int] NULL,
  [CreateDate] [datetime] NULL,
  [ContractYear] [int] NULL,
  [ExtraComments] [varchar](max) NULL,
  [EmployeeRatingID] [int] NULL,
  [PerformanceManagerRatingID] [int] NULL,
  [ManagerAnswer] [varchar](max) NULL,
  [ManagerComment] [varchar](max) NULL,
  CONSTRAINT [PK_PerformanceMgmtContractNavAnswer] PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO

ALTER TABLE [dbo].[PerformanceMgmtContractNavAnswer]
  ADD CONSTRAINT [FK_PerformanceMgmtContractNavAnswer_Lookup] FOREIGN KEY ([RatingId]) REFERENCES [dbo].[Lookup] ([LookupID]) ON DELETE CASCADE ON UPDATE CASCADE
GO

ALTER TABLE [dbo].[PerformanceMgmtContractNavAnswer]
  ADD CONSTRAINT [FK_PerformanceMgmtContractNavAnswer_PerformanceMgmtContractNavAnswer] FOREIGN KEY ([NavQuestionID]) REFERENCES [dbo].[PerformanceMgmtContractNavQuestion] ([ID]) ON DELETE CASCADE
GO

ALTER TABLE [dbo].[PerformanceMgmtContractNavAnswer]
  ADD CONSTRAINT [FK_PerformanceMgmtContractNavAnswer_Users] FOREIGN KEY ([UserID]) REFERENCES [dbo].[Users] ([UserID]) ON DELETE CASCADE ON UPDATE CASCADE
GO