CREATE TABLE [dbo].[OvertimeLeave] (
  [OvertimeID] [int] IDENTITY,
  [AppID] [int] NULL,
  [Granted] [bit] NULL,
  CONSTRAINT [PK_OvertimeLeave] PRIMARY KEY CLUSTERED ([OvertimeID])
)
ON [PRIMARY]
GO