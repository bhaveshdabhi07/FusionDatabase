CREATE TABLE [dbo].[Canvas] (
  [CanvasID] [int] IDENTITY,
  [LeadID] [int] NULL,
  [AgentID] [int] NULL,
  [DivisionID] [int] NULL,
  [Company] [varchar](100) NULL,
  [Contact] [varchar](200) NULL,
  [ContactNo] [varchar](50) NULL,
  [Email] [varchar](100) NULL,
  [PositionID] [int] NULL,
  [IndustryID] [int] NULL,
  [Status] [int] NULL,
  [NextContactDate] [datetime] NULL,
  [NextActionID] [int] NULL,
  [DateCreated] [datetime] NULL,
  [CreatedBy] [int] NULL,
  [LastModified] [datetime] NULL,
  [ModifiedBy] [int] NULL,
  [isLocked] [bit] NULL CONSTRAINT [DF_Canvas_isLocked] DEFAULT (0),
  [EntityID] [int] NULL,
  CONSTRAINT [PK_Canvas] PRIMARY KEY CLUSTERED ([CanvasID])
)
ON [PRIMARY]
GO