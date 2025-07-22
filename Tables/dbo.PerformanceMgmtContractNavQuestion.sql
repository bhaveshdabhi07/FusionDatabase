CREATE TABLE [dbo].[PerformanceMgmtContractNavQuestion] (
  [ID] [int] IDENTITY,
  [Question] [varchar](max) NULL,
  [NavID] [int] NULL,
  [InterimShowComment] [bit] NOT NULL CONSTRAINT [DF_PerformanceMgmtContractNavQuestion_InterimShowComment] DEFAULT (1),
  [InterimDisControl] [bit] NOT NULL CONSTRAINT [DF_PerformanceMgmtContractNavQuestion_InterimDisControl] DEFAULT (1),
  [Help] [varchar](max) NULL,
  [IsExtraComments] [bit] NULL,
  [ExtraCommentsHeading] [varchar](250) NULL,
  [IsRequired] [bit] NULL,
  [IsEmployeeRating] [bit] NULL,
  [EmployeeRatingHeading] [varchar](100) NULL,
  [IsPerformanceManagerRating] [bit] NULL,
  [PerformanceManagerRatingHeading] [varchar](100) NULL,
  [Position] [int] NULL,
  CONSTRAINT [PK_PerformanceMgmtContractNavQuestion] PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO

ALTER TABLE [dbo].[PerformanceMgmtContractNavQuestion]
  ADD CONSTRAINT [FK_PerformanceMgmtContractNavQuestion_PerformanceMgmtContractNav] FOREIGN KEY ([NavID]) REFERENCES [dbo].[PerformanceMgmtContractNav] ([ID]) ON DELETE CASCADE ON UPDATE CASCADE
GO