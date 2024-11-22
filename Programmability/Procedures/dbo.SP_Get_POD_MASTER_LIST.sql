SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_Get_POD_MASTER_LIST]  
(  
 @StartDate datetime = NULL,  
 @EndDate datetime = NULL ,
 @CompanyName nvarchar(200) = NULL , 
 @DocNo int = NULL  
)  
  
AS  
  
--Created By : Freddy Schlechter  
--Created Date : 2022-04-14  
--Modified by :  Hemendra Vanpariya
--Modified Date : 22/11/2024  
--Comments : Add Filter CompanyName and Docno
  
IF (@StartDate IS NULL)  
BEGIN  
 Set @StartDate = DATEADD(month, -3, GetDate())  
 Set @EndDate = DateAdd(month, 1, GetDate())  
END  
  
  
Select   
 DM.DocID,  
 E.Company,  
 DM.EntityID,  
 DM.DateCompleted as DocDate,  
 DM.DueDate as [DeliveryDate],  
 DM.DocNo,  
 DD.QTY,  
 MAX(AC.SignaturePath) as PODSignature1,  
 MAX(AC.PrintName) as [PrintName],  
 MAX(AC.SignatureDate) as [SignatureDate]  
  
From DEBTOR_MASTER DM  
Left Join (Select SUM(QTY) as QTY, DocID From DEBTOR_DETAIL Group By DocID) DD  
ON DM.DocID = DD.DocID  
Left Join Entity E  
ON DM.EntityID = E.EntityID  
Left Join AccSignature AC  
ON DM.DocID = AC.DocID  
Where DM.DocType = 'Dispatch Note' ANd DM.DocStatus = 'Completed'  
AND (@StartDate IS NULL OR DM.DateCompleted BETWEEN @StartDate AND @EndDate)  
AND AC.SignatureID IS NULL  
AND (@CompanyName IS NULL OR E.Company like '%'+@CompanyName +'%')  
AND (@DocNo IS NULL OR DM.DocNo = @DocNo )
Group By DM.DocID, E.Company, DM.EntityID, DM.DateCompleted, DM.DueDate, DM.DocNo, DD.QTY
GO