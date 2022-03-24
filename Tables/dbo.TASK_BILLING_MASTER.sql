CREATE TABLE [dbo].[TASK_BILLING_MASTER] (
  [TaskBillingID] [bigint] IDENTITY,
  [CreatedBy] [int] NULL,
  [DateCreated] [datetime] NULL,
  [EntityID] [int] NULL,
  [EntityContactID] [int] NULL,
  [StatusID] [int] NULL,
  [StockID] [bigint] NULL,
  [Qty] [float] NULL,
  [UnitCost] [float] NULL,
  [Description] [nvarchar](max) NULL,
  [TaxTypeID] [int] NULL,
  [Tax] [float] NULL,
  [BusinessUnitID] [int] NULL,
  [DivisionID] [int] NULL,
  [ProjectID] [int] NULL,
  [IsCompleted] [bit] NULL,
  [DateCompleted] [datetime] NULL,
  [Currency] [varchar](50) NULL,
  [ROE] [float] NULL,
  [BillingDate] [datetime] NULL,
  [StartDate] [datetime] NULL,
  [EndDate] [datetime] NULL,
  [BillingPeriodID] [int] NULL,
  [IsRejected] [bit] NULL,
  CONSTRAINT [PK_TASK_BILLING_MASTER] PRIMARY KEY CLUSTERED ([TaskBillingID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO