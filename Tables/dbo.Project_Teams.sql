CREATE TABLE [dbo].[Project_Teams] (
  [ID] [int] IDENTITY,
  [TeamID] [int] NULL,
  [ProjectID] [int] NULL,
  [StaffID] [int] NULL,
  CONSTRAINT [PK_Project_Teams] PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
GO