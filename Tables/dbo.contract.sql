CREATE TABLE [dbo].[contract] (
  [contractid] [int] IDENTITY,
  [PipelineID] [int] NULL,
  [Department] [varchar](200) NULL,
  [cDuration] [varchar](50) NULL,
  [startDate] [datetime] NULL,
  [endDate] [datetime] NULL,
  [renewalDate] [datetime] NULL,
  [natureOfContact] [varchar](8000) NULL,
  [cValue] [varchar](50) NULL,
  [Agreementid] [int] NULL,
  [addByID] [int] NULL,
  [EntityID] [int] NULL,
  [modifiedByID] [int] NULL,
  [review] [int] NULL,
  [reviewDate] [datetime] NULL,
  [MBDocID] [int] NULL,
  [EntityContactID] [int] NULL,
  [CustodianID] [int] NULL,
  [Name] [nvarchar](300) NULL,
  [Path] [nvarchar](500) NULL,
  [DocTypeID] [int] NULL,
  [Keywords] [varchar](200) NULL,
  [ModuleID] [int] NULL
)
ON [PRIMARY]
GO