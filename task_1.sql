WITH tInspector as (
SELECT id, CASE
        WHEN FName is NULL AND LName is NULL
        THEN CONCAT('Inspector ', id)
        ELSE CONCAT(FName, ' ', LName)
        END AS 'InspectorName'
FROM dbo.Account)
SELECT
    tWFA.HumanName as 'HumanName'
    ,tAST.Name as 'InspectionType'
    ,tWFA.CreatedDate as 'CreatedDate'
    ,CASE
        WHEN tI.id is NULL
        THEN 'Unassigned'
        ELSE tI.InspectorName
        END AS 'Inspector'
    ,CASE
        WHEN tWFA.ClosedDate is NULL
        THEN 'In Progress'
        ELSE 'Done'
        END AS 'Status'
    ,CASE
        WHEN tWFA.ClosedDate is NULL
        THEN 0
        ELSE DATEDIFF(DAY, tWFA.CreatedDate, tWFA.ClosedDate)
        END AS 'Duration'
    ,tP.HumanName as 'Project'
FROM dbo.WFActivity as tWFA
JOIN dbo.ActivitySubType as tAST on tWFA.ActivitySubType = tAST.id
JOIN dbo.Project as tP on tWFA.ProjectID = tP.id
LEFT JOIN tInspector as tI on tWFA.OwnerID = tI.id
