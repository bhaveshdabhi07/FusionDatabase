CREATE TABLE [dbo].[TimesheetTemplate] (
  [TimesheetTemplateID] [int] IDENTITY,
  [EntityID] [int] NULL,
  [ProjectID] [int] NULL,
  [ModuleID] [int] NULL,
  [UserID] [int] NULL,
  [Description] [nvarchar](500) NULL,
  [ReferenceNo] [nvarchar](50) NULL,
  [NeedInvoice] [int] NULL,
  [ClientActivityListItemID] [int] NULL,
  [ClientActivityListID] [int] NULL,
  [IsDefault] [bit] NULL,
  CONSTRAINT [PK__Timeshee__151B0E450B5359A0] PRIMARY KEY CLUSTERED ([TimesheetTemplateID])
)
ON [PRIMARY]
GO