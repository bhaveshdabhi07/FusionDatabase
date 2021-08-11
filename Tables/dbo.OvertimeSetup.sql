CREATE TABLE [dbo].[OvertimeSetup] (
  [OvertimeSetupID] [int] IDENTITY,
  [Duration] [float] NULL,
  [Unit] [int] NULL,
  [oneunit] [bit] NULL,
  [Days] [float] NULL,
  CONSTRAINT [PK_OvertimeSetup] PRIMARY KEY CLUSTERED ([OvertimeSetupID])
)
ON [PRIMARY]
GO