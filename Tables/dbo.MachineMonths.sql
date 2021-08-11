CREATE TABLE [dbo].[MachineMonths] (
  [MonthID] [int] IDENTITY,
  [Month] [varchar](50) NULL,
  CONSTRAINT [PK_MachineMonths] PRIMARY KEY CLUSTERED ([MonthID])
)
ON [PRIMARY]
GO