CREATE TABLE [dbo].[PowerBIReportPermission] (
  [ID] [int] IDENTITY,
  [PowerBIReportDetailID] [int] NOT NULL CONSTRAINT [DF_PowerBIReportPermission_PowerBIReportDetailID] DEFAULT (-1),
  [UserID] [int] NOT NULL CONSTRAINT [DF_PowerBIReportPermission_UserID] DEFAULT (-1),
  [HasAccess] [bit] NOT NULL,
  [LastModified] [datetime2] NOT NULL CONSTRAINT [DF_PowerBIReportPermission_LastModified] DEFAULT (getdate()),
  [UserLevelID] [int] NULL,
  [IsDefault] [bit] NOT NULL DEFAULT (0),
  CONSTRAINT [PK_PowerBIReportPermission] PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
GO