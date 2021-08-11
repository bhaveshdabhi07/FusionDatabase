CREATE TABLE [dbo].[ActionTask] (
  [ActionTaskID] [int] IDENTITY,
  [EntityID] [int] NULL,
  [EntityContactID] [int] NULL,
  [DivID] [int] NULL,
  [ActivityID] [int] NULL,
  [TaskTypeID] [int] NULL,
  [DueDate] [datetime] NULL,
  [Status] [int] NULL,
  [Description] [varchar](5000) NULL,
  [createbyid] [int] NULL,
  [ModifiedByID] [int] NULL,
  [DateAdded] [datetime] NULL,
  [DateModified] [datetime] NULL,
  [AssignedTo] [int] NULL,
  CONSTRAINT [PK_ActionTask] PRIMARY KEY CLUSTERED ([ActionTaskID])
)
ON [PRIMARY]
GO