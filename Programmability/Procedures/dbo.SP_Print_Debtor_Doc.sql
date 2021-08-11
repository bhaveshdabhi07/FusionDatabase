SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE procedure [dbo].[SP_Print_Debtor_Doc] (@DocID INT, @Verb VARCHAR(1000), @Emails VARCHAR(1000))
AS
/***************************************************************************
Created by        :     Dylan Auton
Created date      :     2018/10/31
Last modified by  :     Dylan Auton
Last modified     :     2018/10/31

***************************************************************************/

--TEST VARS
--DECLARE @DocID INT
--DECLARE @Verb VARCHAR(1000)
--DECLARE @Emails VARCHAR(1000)


--SET @DocID = 10934
--SET @Verb = 'print'
--SET @Emails = ''



INSERT INTO BulkStatement(Params, docID, Doctype)
SELECT

'/Doctype ' + DM.DocType +
' /DocID ' + CONVERT(VARCHAR,DM.DocID) +
' /Verb ' + @Verb +
' /DivID ' + CONVERT(VARCHAR,DM.DivisionID) +
' /filename ' +
Replace(Replace(E.Company, ' ', '_'), '/', '\') + '_' +
CONVERT(VARCHAR,DM.DocType) + '_' +
(SELECT Top 1 ISNULL(Prefix,'') from AccDocumentSetup where divisionid = Dm.divisionID) + CONVERT(VARCHAR,Dm.DocNO) + '_' +
CONVERT(VARCHAR,ISNULL(DM.DateCompleted, GETDATE()),112) + '_' +
'.doc' +
' /Email ' + ISNULL(@Emails,'')
,
DM.DocID,
'D'
FROM Debtor_Master DM
LEFT JOIN Entity E
On E.EntityID = DM.EntityID
WHERE Dm.DocID = @DocID
GO