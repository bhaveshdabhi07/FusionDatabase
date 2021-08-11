SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

create view [dbo].[vwPABXCallLog] as
select * from pabxcalllog where (isnumeric(extension) = 1)

GO