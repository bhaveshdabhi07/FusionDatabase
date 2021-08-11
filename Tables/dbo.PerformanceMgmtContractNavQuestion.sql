CREATE TABLE [dbo].[PerformanceMgmtContractNavQuestion] (
  [ID] [int] IDENTITY,
  [Question] [varchar](max) NOT NULL,
  [NavID] [int] NULL,
  [InterimShowComment] [bit] NOT NULL CONSTRAINT [DF_PerformanceMgmtContractNavQuestion_InterimShowComment] DEFAULT (1),
  [InterimDisControl] [bit] NOT NULL CONSTRAINT [DF_PerformanceMgmtContractNavQuestion_InterimDisControl] DEFAULT (1),
  [Help] [varchar](max) NULL,
  CONSTRAINT [PK_PerformanceMgmtContractNavQuestion] PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO

ALTER TABLE [dbo].[PerformanceMgmtContractNavQuestion]
  ADD CONSTRAINT [FK_PerformanceMgmtContractNavQuestion_PerformanceMgmtContractNav] FOREIGN KEY ([NavID]) REFERENCES [dbo].[PerformanceMgmtContractNav] ([ID]) ON DELETE CASCADE ON UPDATE CASCADE
GO