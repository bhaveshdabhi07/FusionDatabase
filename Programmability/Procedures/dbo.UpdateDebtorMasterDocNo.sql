SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[UpdateDebtorMasterDocNo]
AS 

declare mycur cursor for select DocID from DEBTOR_MASTER WHERE ISNULL(DocNo,0) = 0
declare @iid int

open mycur  
fetch next from mycur into @iid 
while @@fetch_status = 0 
begin     
UPDATE DEBTOR_MASTER SET DocNo = (SELECT MAX(ISNULL(DocNo,0)) FROM DEBTOR_MASTER) + 1
FROM DEBTOR_MASTER
WHERE DocID = @iid
fetch next from mycur into @iid  
continue end
close mycur 
deallocate mycur
GO