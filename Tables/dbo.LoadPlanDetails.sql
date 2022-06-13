CREATE TABLE [dbo].[LoadPlanDetails] (
  [PlanID] [int] IDENTITY,
  [PlanNo] [varchar](50) NULL,
  [PlanDescription] [nvarchar](max) NULL,
  [PlanDate] [datetime] NULL,
  [DivisionID] [int] NULL,
  [TypeID] [int] NULL,
  [StatusID] [int] NULL,
  [ManagerID] [int] NULL,
  [DateCompleted] [datetime] NULL,
  [DateCreated] [datetime] NULL,
  [CreatedBy] [int] NULL,
  [DateModified] [datetime] NULL,
  [ModifiedBy] [int] NULL,
  CONSTRAINT [PK_LoadPlanDetails] PRIMARY KEY CLUSTERED ([PlanID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO