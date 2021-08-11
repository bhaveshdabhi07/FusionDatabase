CREATE TABLE [dbo].[AccPayrollItem] (
  [PayrollItemID] [int] IDENTITY,
  [ItemCode] [varchar](50) NULL,
  [ItemDescription] [varchar](500) NULL,
  [GLCodeID] [int] NULL,
  [ItemTypeID] [int] NULL,
  [JobDepartmentID] [int] NULL,
  [StockID] [int] NULL,
  [DoNotPrint] [bit] NULL,
  [RevenueServiceCode] [varchar](50) NULL,
  CONSTRAINT [PK_AccPayrollItem] PRIMARY KEY CLUSTERED ([PayrollItemID])
)
ON [PRIMARY]
GO