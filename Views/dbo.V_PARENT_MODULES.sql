SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE VIEW [dbo].[V_PARENT_MODULES]
AS
select * from moduleslist
where parentmoduleid =0
GO