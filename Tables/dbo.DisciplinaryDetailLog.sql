CREATE TABLE [dbo].[DisciplinaryDetailLog] (
  [ID] [int] IDENTITY,
  [StaffDisciplinaryID] [int] NOT NULL,
  [Type] [nvarchar](50) NOT NULL,
  [OldValue] [nvarchar](max) NULL,
  [NewValue] [nvarchar](max) NULL,
  [Date] [datetime] NOT NULL,
  [UserID] [int] NOT NULL,
  CONSTRAINT [PK_DisciplinaryDetailLog] PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO