SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE Function [dbo].[AppContacts](@ID as int) Returns Varchar(8000)
AS
BEGIN
DECLARE 
@ContactName VARCHAR(500) ,
@NameCollection VARCHAR(8000)
DECLARE db_cursor CURSOR FOR  

SELECT 
	ISNULL(Firstname,'') + ' ' + ISNULL(Surname,'') 
FROM EntityContact EC
LEFT JOIN AppointmentContacts AppC ON AppC.EntityContactID = EC.EntityContactID
WHERE AppC.apptID = @ID

OPEN db_cursor   
FETCH NEXT FROM db_cursor INTO @ContactName   

set @NameCollection = ''

WHILE @@FETCH_STATUS = 0   
BEGIN   

       SET  @NameCollection = @NameCollection + @ContactName + char(13)
       FETCH NEXT FROM db_cursor INTO @ContactName   
END   

CLOSE db_cursor  

DEALLOCATE db_cursor

return  @NameCollection
END
GO