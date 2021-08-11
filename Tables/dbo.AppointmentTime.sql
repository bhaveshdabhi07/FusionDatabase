CREATE TABLE [dbo].[AppointmentTime] (
  [AppointmentTimeID] [int] IDENTITY,
  [AppointmentID] [int] NULL,
  [StartTime] [datetime] NULL,
  [EndTime] [datetime] NULL,
  CONSTRAINT [PK_AppointmentTime] PRIMARY KEY CLUSTERED ([AppointmentTimeID])
)
ON [PRIMARY]
GO