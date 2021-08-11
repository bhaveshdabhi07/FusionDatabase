CREATE TABLE [dbo].[Shift_Staff] (
  [ShiftStaffID] [int] IDENTITY,
  [ShiftID] [int] NULL,
  [StaffID] [int] NULL,
  [TaskID] [int] NULL,
  [StartDate] [datetime] NULL,
  [EndDate] [datetime] NULL,
  [TotalHours] [float] NULL,
  [OverTimeType] [int] NULL,
  [TA_StartDate] [datetime] NULL,
  [TA_EndDate] [datetime] NULL,
  [TA_TotalHours] [numeric](18, 2) NULL,
  CONSTRAINT [PK_Shift_Staff] PRIMARY KEY CLUSTERED ([ShiftStaffID])
)
ON [PRIMARY]
GO

ALTER TABLE [dbo].[Shift_Staff]
  ADD CONSTRAINT [FK_Shift_Staff_Shift_Staff] FOREIGN KEY ([ShiftID]) REFERENCES [dbo].[Shift_Planner_Details] ([ShiftID])
GO