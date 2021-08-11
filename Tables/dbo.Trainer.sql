CREATE TABLE [dbo].[Trainer] (
  [TrainerID] [int] IDENTITY,
  [Firstname] [varchar](50) NULL,
  [Surname] [varchar](50) NULL,
  CONSTRAINT [PK_Trainer] PRIMARY KEY CLUSTERED ([TrainerID])
)
ON [PRIMARY]
GO