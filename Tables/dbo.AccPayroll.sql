CREATE TABLE [dbo].[AccPayroll] (
  [DocID] [bigint] IDENTITY NOT FOR REPLICATION,
  [DocStatus] [varchar](50) NULL,
  [DivisionID] [int] NULL,
  [DateCreated] [datetime] NULL,
  [DatePaid] [datetime] NULL,
  [FromAccount] [int] NULL,
  [StaffID] [int] NULL,
  [Leave] [float] NULL,
  [PeriodType] [varchar](50) NULL,
  [FromDate] [datetime] NULL,
  [ToDate] [datetime] NULL,
  [CreatedBy] [int] NULL,
  [Comments] [varchar](500) NULL,
  [BusinessUnitID] [int] NULL,
  [SickLeave] [float] NULL,
  [StudyLeave] [float] NULL,
  [FamilyLeave] [float] NULL,
  [Exported] [bit] NULL,
  [ExportedDoc] [varchar](100) NULL,
  [Currency] [varchar](20) NULL,
  [ROE] [float] NULL,
  [CashTransactionDocID] [bigint] NULL,
  CONSTRAINT [PK__AccPayro__3EF1888D3C4C620D] PRIMARY KEY CLUSTERED ([DocID])
)
ON [PRIMARY]
GO