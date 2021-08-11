SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE VIEW [dbo].[syssegments] (segment, name, status) AS
SELECT  0, 'system'     , 0  UNION
SELECT 1, 'default'    , 1  UNION
SELECT 2, 'logsegment' , 0

GO