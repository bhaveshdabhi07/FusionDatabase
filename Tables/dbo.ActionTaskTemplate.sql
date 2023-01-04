CREATE TABLE [dbo].[ActionTaskTemplate] (
  [ActionTaskTemplateID] [int] IDENTITY,
  [ActionBoardID] [int] NULL,
  [ActionTypeID] [int] NULL,
  [TaskTypeID] [int] NULL,
  [DueDate] [datetime] NULL,
  [ActionTaskStatusID] [int] NULL,
  [Description] [nvarchar](max) NULL,
  CONSTRAINT [PK_ActionTaskTemplate] PRIMARY KEY CLUSTERED ([ActionTaskTemplateID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO