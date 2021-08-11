SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
Create Function [dbo].[entityContactTypesList](@ID as int) Returns Varchar(8000)
AS
BEGIN
	DECLARE
	@templatename VARCHAR(500) ,
	@NameCollection VARCHAR(8000)
	DECLARE db_cursor CURSOR FOR
		select DISTINCT
			LD.ContactType [Desc]
		from   EntityContactTypes EG   WITH(NOLOCK)
		LEFT JOIN (select ContactType,ContactTypeID From ContactTypes ) LD ON LD.ContactTypeID = EG.ContactTypeID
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