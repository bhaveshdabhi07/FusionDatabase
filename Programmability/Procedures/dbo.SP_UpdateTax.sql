SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[SP_UpdateTax](@CurrentTax as DECIMAL(18,4), @NewTax as DECIMAL(18,4))
AS
--created by	: freddy
--created		: 11/04/2025
--modified by	: dylan
--modified		: 22/04/2025


DECLARE @OldTaxTypeID int = ISNULL((Select Top 1 TaxTypeID From AccTaxType Where IsDefault = 1 AND TaxPercentage = @CurrentTax),0)

--look for non default tax types
SELECT @OldTaxTypeID = ISNULL((Select Top 1 TaxTypeID From AccTaxType Where TaxPercentage = @CurrentTax),0) 

--take the first tax type 
SELECT @OldTaxTypeID = ISNULL((Select Top 1 TaxTypeID From AccTaxType),0) WHERE @OldTaxTypeID = 0


Insert Into AccTaxType (TaxTypeName, TaxPercentage, IsDefault, InputGLCodeID, OutputGLCodeID, InputTaxReportGroupID, OutputTaxReportGroupID)
Select
    TT.TaxTypeName,
    @NewTax,
    1,
    TT.InputGLCodeID,
    TT.OutputGLCodeID,
    TT.InputTaxReportGroupID,
    TT.OutputTaxReportGroupID
From AccTaxType TT
LEFT JOIN AccTaxType TT2 
    ON TT2.TaxPercentage = @NewTax 
WHERE TT.TaxTypeID = @OldTaxTypeID 
    AND TT2.TaxTypeID IS NULL


DECLARE @NewTaxTypeID int = SCOPE_IDENTITY()

--replace names that have like VAT 15% with new values etc
--includes many decimals
UPDATE AccTaxType SET TaxTypeName = REPLACE(TaxTypeName,CONVERT(VARCHAR,@CurrentTax),CONVERT(VARCHAR,@NewTax))
WHERE TaxTypeID = @NewTaxTypeID

--less zeros
UPDATE AccTaxType SET TaxTypeName = REPLACE(TaxTypeName,CONVERT(VARCHAR,CAST(@CurrentTax AS FLOAT)),CONVERT(VARCHAR,CAST(@NewTax AS FLOAT)))
WHERE TaxTypeID = @NewTaxTypeID



Update AccTaxType
Set IsDefault = 0
Where TaxTypeID = @OldTaxTypeID

Update Entity
Set TaxTypeID = @NewTaxTypeID
Where TaxTypeID = @OldTaxTypeID

Update AccStock
Set TaxTypeID = @NewTaxTypeID
Where TaxTypeID = @OldTaxTypeID

Update BILLING_MASTER
Set TaxTypeID = @NewTaxTypeID
Where TaxTypeID = @OldTaxTypeID

Update BILLING_DETAIL
Set TaxTypeID = @NewTaxTypeID 
Where TaxTypeID = @OldTaxTypeID
