SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
Create Procedure [dbo].[SP_GET_GL_CODES]
as
Begin
Select GL.GLCodeID, GL.GLCode, L.GLName, GL.GLType From AccGLCode GL
Left Join (SELECT LookupID, upper(Value) as GLName
            FROM Lookup
            where class like 'JournalType'
            UNION ALL
            SELECT -1, 'ACCOUNTS RECEIVABLE'
            UNION ALL
            SELECT -2, 'OUTPUT VAT CONTROL'
            UNION ALL
            SELECT -3, 'COST OF SALES'
            UNION ALL
            SELECT -4, 'INVENTORY'
            UNION ALL
            SELECT -5, 'INPUT VAT CONTROL'
            UNION ALL
            SELECT -6, 'BANK'
            UNION ALL
            SELECT -8, 'FOREIGN EXCHANGE'
            UNION ALL
            SELECT -9, 'ACCOUNTS PAYABLE'
            UNION ALL
            SELECT -10, 'UN-RECEIVED INVENTORY'
            UNION ALL
            SELECT -11, 'PREPAID EXPENSE'
            UNION ALL
            SELECT -12, 'CAPITAL'
            UNION ALL
            SELECT -13, 'INVENTORY ADJUSTMENT'
            UNION ALL
            SELECT -14, 'CAPITAL INPUT VAT CONTROL'
            UNION ALL
            SELECT -15, 'CAPITAL OUTPUT VAT CONTROL'
            UNION ALL
            SELECT -16, 'DISCOUNT ALLOWED'
            UNION ALL
            SELECT -17, 'DISCOUNT RECEIVED'
            UNION ALL
            SELECT -18, 'OPENING BALANCE') L
ON GL.GLCategoryID = L.LookupID
End
GO