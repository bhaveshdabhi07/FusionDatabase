CREATE TABLE [dbo].[PerformanceMgmtContractNav] (
  [ID] [int] IDENTITY,
  [Name] [varchar](500) NULL,
  [Active] [bit] NULL CONSTRAINT [DF_PerformanceMgmtContractNav_Active] DEFAULT (1),
  [PageHeading] [varchar](max) NULL,
  [PageSubHeading] [varchar](max) NULL,
  [UserLevels] [varchar](max) NULL,
  [ControlType] [varchar](10) NULL,
  [Rating] [bit] NOT NULL CONSTRAINT [DF_PerformanceMgmtContractNav_Rating] DEFAULT (1),
  [DisplayInBonus] [bit] NULL CONSTRAINT [DF_PerformanceMgmtContractNav_UseInBonus] DEFAULT (0),
  [OccCat] [int] NULL,
  [OccLevel] [int] NULL,
  [Benchmark] [varchar](max) NULL,
  [ShowComments] [bit] NULL,
  [ShowApproverComments] [bit] NULL,
  [ContractType] [int] NULL,
  [Position] [int] NULL,
  [HideSectionInDetailOverall] [bit] NULL,
  [RequireComments] [bit] NOT NULL DEFAULT (0),
  [RequireApproverComments] [bit] NOT NULL DEFAULT (0),
  CONSTRAINT [PK_PerformanceMgmtContractNav] PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO

DECLARE @value SQL_VARIANT = CAST(N'Seperate by comma' COLLATE SQL_Latin1_General_CP1_CI_AS AS nvarchar(17))
EXEC sys.sp_addextendedproperty N'MS_Description', @value, 'SCHEMA', N'dbo', 'TABLE', N'PerformanceMgmtContractNav', 'COLUMN', N'UserLevels'
GO

DECLARE @value SQL_VARIANT = CAST(N'Seperate by comma' COLLATE SQL_Latin1_General_CP1_CI_AS AS nvarchar(17))


DECLARE @value SQL_VARIANT = CAST(N'Seperate by comma' COLLATE SQL_Latin1_General_CP1_CI_AS AS nvarchar(17))