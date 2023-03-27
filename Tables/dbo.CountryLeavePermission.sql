CREATE TABLE [dbo].[CountryLeavePermission] (
  [CountryLeaveID] [int] IDENTITY,
  [CountryID] [int] NULL,
  [LeaveTypeID] [int] NULL,
  [MaxLeave] [int] NULL,
  [isEnabled] [bit] NULL,
  [SelfCertiFileName] [varchar](5000) NULL,
  [isEnforceAttachment] [bit] NULL,
  [isShowDocument] [bit] NULL,
  CONSTRAINT [PK_CountryLeavePermission] PRIMARY KEY CLUSTERED ([CountryLeaveID])
)
ON [PRIMARY]
GO