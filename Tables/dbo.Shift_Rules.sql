CREATE TABLE [dbo].[Shift_Rules] (
  [ID] [int] IDENTITY,
  [NightShiftHours] [decimal](18, 2) NULL,
  [SundayHours] [numeric](18, 2) NULL,
  [SaturdayHours] [numeric](18, 2) NULL,
  [OvertimeHours] [numeric](18, 2) NULL,
  [HolidayHours] [numeric](18, 2) NULL,
  [WH_MondayToFrinday] [numeric](18, 2) NULL,
  [WH_Saturday] [numeric](18, 2) NULL,
  [WH_Sunday] [numeric](18, 2) NULL,
  [DivisionID] [int] NULL,
  [BusinessUnitID] [int] NULL,
  CONSTRAINT [PK_Shift_Rules] PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
GO