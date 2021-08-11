SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE VIEW [dbo].[V_CHILD_MODULES]
AS
select * from moduleslist
where parentmoduleid <>0
GO