SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_Generate_Document_Name]
@DocumentID int
AS
/***************************************************************************
Created by        :    Bhavesh Dabhi
Created date      :    10/02/2025
Last modified by  :    Bhavesh Dabhi
Last modified     :    13/02/2025
Comments		  :	   Added '-' to separate the content in document name
***************************************************************************/
BEGIN
	DECLARE @DocumentTypeID int
	DECLARE @DocName varchar(200)
	select @DocumentTypeID = DocTypeID, @DocName = [Name] from EntityDocument where EntityDocumentID = @DocumentID
	DECLARE @DocumentType varchar(200) = (select Value from Lookup where LookupID = @DocumentTypeID)

	DECLARE @DocumentName varchar(200)

	set @DocumentName = Convert(varchar(10),@DocumentID) + '-' + SUBSTRING(REPLACE(@DocumentType,' ',''), 1, 3) + '-' + convert(varchar, getdate(), 112)
	
	IF(ISNULL(@DocumentName,'') != '')
	BEGIN
		DECLARE @ext varchar(5) = (select reverse(left(reverse(@DocName),charindex('.',reverse(@DocName))-1)))
		update EntityDocument
		set Name = @DocumentName + '.' + @ext
		where EntityDocumentID = @DocumentID
	END
END


GO