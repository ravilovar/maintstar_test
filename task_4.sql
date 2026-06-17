WITH
	tDebtAmount as (
		SELECT ProjectID, SUM(Amount) as DebtAmountPaid, STRING_AGG(HumanName, ', ') AS Invoices
		FROM dbo.Receipt 
		WHERE PaidDate is NULL
		GROUP BY ProjectID
	)
SELECT
	tP.HumanName as 'HumanName'
	,tDA.DebtAmountPaid as 'DebtAmount'
	,tDA.Invoices as 'Invoices'
FROM dbo.Project as tP
JOIN tDebtAmount as tDA on tP.id = tDA.ProjectID
