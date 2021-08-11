SET QUOTED_IDENTIFIER OFF

SET ANSI_NULLS ON
GO

CREATE Function [dbo].[entityMOCommList](@ID as int) Returns Varchar(8000)
AS
BEGIN
	DECLARE
	@templatename VARCHAR(500) ,
	@NameCollection VARCHAR(8000)
	DECLARE db_cursor CURSOR FOR
		select DISTINCT
			LD.MOComm [Desc]
		from   entitycontactMocomm EG   WITH(NOLOCK)
		LEFT JOIN (select MOCommID,MOComm From MOComm ) LD ON LD.MOCommID = EG.MOCommID
		where  EG.EntityContactID = @ID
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