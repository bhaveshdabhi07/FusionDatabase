CREATE TABLE [dbo].[Modules] (
  [ModuleID] [int] IDENTITY,
  [ProjectID] [int] NOT NULL,
  [ModuleName] [varchar](300) NULL,
  [EstHours] [decimal] NULL,
  [ActHours] [decimal](18, 2) NULL,
  [EntityContactID] [int] NULL,
  [ModuleNotes] [nvarchar](4000) NULL,
  [EntityID] [int] NULL,
  [ProjectName] [varchar](50) NULL,
  [TimesheetID] [int] NULL,
  [Devappti] [char](10) NULL,
  [StartDate] [datetime] NULL,
  [EndDate] [datetime] NULL,
  [CurrentRate] [money] NULL,
  [DiscountRate] [money] NULL,
  [Progress] [int] NULL,
  [Status] [int] NULL,
  [CopiedFromModuleID] [int] NULL,
  [CalculatedHours] [decimal](18, 2) NULL,
  [StockID] [int] NULL,
  [IsActive] [bit] NULL,
  [PriceCategoryID] [int] NULL,
  [TempID] [varchar](5000) NULL,
  [isOpen] [bit] NULL,
  [UseDates] [bit] NULL,
  [TimesheetReportCatID] [int] NULL,
  [GLCodeDebit] [int] NULL,
  [GLCodeCredit] [int] NULL,
  [TMcomRequired] [bit] NULL,
  [TMrefRequired] [bit] NULL,
  [DueDate] [datetime] NULL,
  [SkillGroup] [int] NULL,
  [DisableBillingStatus] [bit] NULL,
  [PayrollItemID] [int] NULL,
  [BillingStatusID] [int] NULL,
  CONSTRAINT [PK_Modules] PRIMARY KEY CLUSTERED ([ModuleID])
)
ON [PRIMARY]
GO

CREATE INDEX [IX_Modules_EntityID]
  ON [dbo].[Modules] ([EntityID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_Modules_ProjectID]
  ON [dbo].[Modules] ([ProjectID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_Modules_StockID]
  ON [dbo].[Modules] ([StockID])
  ON [PRIMARY]
GO