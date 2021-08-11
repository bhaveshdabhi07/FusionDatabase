CREATE TABLE [dbo].[Job] (
  [JobId] [int] IDENTITY,
  [ContactName] [varchar](50) NULL,
  [JobNo] [int] NULL,
  [JobName] [varchar](50) NULL,
  [JobDesc] [varchar](50) NULL,
  [UseEC] [bit] NULL,
  [StartDate] [datetime] NULL,
  [EndDate] [datetime] NULL,
  [Company] [varchar](50) NULL,
  [Status] [varchar](50) NULL,
  [divid] [int] NULL,
  [jobnum] [varchar](50) NULL,
  [CRM_JobNum] [varchar](50) NULL,
  [EntityID] [int] NULL,
  PRIMARY KEY CLUSTERED ([JobId])
)
ON [PRIMARY]
GO