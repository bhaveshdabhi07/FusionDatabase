CREATE TABLE [dbo].[AccGLCodeDetail] (
  [GLCodeDetailID] [int] IDENTITY,
  [GLCodeID] [int] NULL,
  [StartDate] [datetime] NULL,
  [EndDate] [datetime] NULL,
  [Value] [money] NULL,
  [PeriodType] [varchar](50) NULL,
  [MonthInt] [int] NULL
)
ON [PRIMARY]
GO