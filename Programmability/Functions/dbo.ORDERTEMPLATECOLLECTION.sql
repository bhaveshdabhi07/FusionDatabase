SET QUOTED_IDENTIFIER ON

SET ANSI_NULLS OFF
GO
CREATE Function [dbo].[ORDERTEMPLATECOLLECTION](@ID as int) Returns Varchar(8000)
AS
BEGIN
DECLARE 
@templatename VARCHAR(500) ,
@NameCollection VARCHAR(8000)
DECLARE db_cursor CURSOR FOR  

SELECT 
	templatename 
FROM Ordertemplates OT
LEFT JOIN Risk_Template RT ON RT.RiskTemplateID = OT.RiskTemplateID
WHERE OT.orderID = @ID

OPEN db_cursor   
FETCH NEXT FROM db_cursor INTO @templatename   

set @NameCollection = ''

WHILE @@FETCH_STATUS = 0   
BEGIN   

       SET  @NameCollection = @NameCollection + @templatename + char(13)
       FETCH NEXT FROM db_cursor INTO @templatename   
END   

CLOSE db_cursor  

DEALLOCATE db_cursor

return  @NameCollection
END
GO