CREATE TABLE [dbo].[OverheadJobDepartment] (
  [OverheadJobDepartmentID] [int] IDENTITY,
  [JobDepartmentID] [int] NULL,
  CONSTRAINT [PK_OverheadJobDepartment] PRIMARY KEY CLUSTERED ([OverheadJobDepartmentID])
)
ON [PRIMARY]
GO