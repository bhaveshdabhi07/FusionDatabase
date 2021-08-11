CREATE TABLE [dbo].[Shift_Planner_Details] (
  [ShiftID] [int] IDENTITY,
  [ShiftName] [varchar](100) NULL,
  [StartDate] [datetime] NULL,
  [EndDate] [datetime] NULL,
  [ShiftDescription] [varchar](1000) NULL,
  [ShiftType] [int] NULL,
  [ShiftNotes] [varchar](5000) NULL,
  [CreatedBy] [int] NULL,
  [CreatedDate] [datetime] NULL,
  [ModifiedBy] [int] NULL,
  [ModifiedDate] [datetime] NULL,
  [color] [varchar](10) NULL,
  CONSTRAINT [PK_Shift_Planner_Details] PRIMARY KEY CLUSTERED ([ShiftID])
)
ON [PRIMARY]
GO