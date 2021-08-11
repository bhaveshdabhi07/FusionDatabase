CREATE TABLE [dbo].[CustomSetup] (
  [CustomSetupID] [bigint] IDENTITY NOT FOR REPLICATION,
  [ControlName] [varchar](255) NULL,
  [ControlType] [varchar](50) NULL,
  [ContainerName] [varchar](255) NULL,
  [FormName] [varchar](255) NULL,
  [Caption] [varchar](255) NULL,
  [TabOrderNumber] [int] NULL,
  [IsRequired] [bit] NULL CONSTRAINT [DF_CustomSetup_IsRequired] DEFAULT (0),
  [isActive] [bit] NULL CONSTRAINT [DF_CustomSetup_isActive] DEFAULT (1)
)
ON [PRIMARY]
GO