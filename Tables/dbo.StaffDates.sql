CREATE TABLE [dbo].[StaffDates] (
  [StaffDateID] [int] IDENTITY,
  [StaffID] [int] NULL,
  [Date] [datetime] NULL,
  [DateTypeID] [int] NULL,
  [DateAdded] [datetime] NULL,
  [AddedBy] [int] NULL,
  CONSTRAINT [PK_StaffDates] PRIMARY KEY CLUSTERED ([StaffDateID])
)
ON [PRIMARY]
GO