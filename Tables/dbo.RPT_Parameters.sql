CREATE TABLE [dbo].[RPT_Parameters] (
  [RPTParameterID] [int] IDENTITY,
  [StartDate] [datetime] NULL,
  [EndDate] [datetime] NULL,
  [Division] [varchar](5000) NULL,
  [StaffID] [varchar](5000) NULL,
  [BusinessID] [varchar](5000) NULL,
  [ReportName] [varchar](50) NULL,
  CONSTRAINT [PK__RPT_Para__3CE8DA9F4891720A] PRIMARY KEY CLUSTERED ([RPTParameterID])
)
ON [PRIMARY]
GO