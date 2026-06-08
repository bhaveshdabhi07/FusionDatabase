CREATE TABLE [dbo].[User_clockInPause] (
  [User_clockInPauseId] [int] IDENTITY,
  [User_clockInId] [int] NULL,
  [PauseStart] [datetime] NULL,
  [PauseStop] [datetime] NULL,
  [Comment] [nvarchar](max) NULL,
  CONSTRAINT [PK_User_clockInPause] PRIMARY KEY CLUSTERED ([User_clockInPauseId])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO

ALTER TABLE [dbo].[User_clockInPause]
  ADD CONSTRAINT [FK_User_clockInPause_User_clockInPause] FOREIGN KEY ([User_clockInId]) REFERENCES [dbo].[User_clockIn] ([ID])
GO