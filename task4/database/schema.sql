IF DB_ID(N'PracticeHelpDesk') IS NULL
BEGIN
    CREATE DATABASE PracticeHelpDesk;
END;
GO

USE PracticeHelpDesk;
GO

IF OBJECT_ID(N'dbo.ServiceRequest', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.ServiceRequest
    (
        RequestId      int IDENTITY(1, 1) NOT NULL,
        RequesterName  nvarchar(120) NOT NULL,
        Department     nvarchar(120) NOT NULL,
        Subject        nvarchar(200) NOT NULL,
        Description    nvarchar(2000) NOT NULL,
        Priority       varchar(10) NOT NULL
            CONSTRAINT DF_ServiceRequest_Priority DEFAULT ('normal'),
        Status         varchar(20) NOT NULL
            CONSTRAINT DF_ServiceRequest_Status DEFAULT ('new'),
        CreatedAt      datetime2(0) NOT NULL
            CONSTRAINT DF_ServiceRequest_CreatedAt DEFAULT (sysdatetime()),
        UpdatedAt      datetime2(0) NOT NULL
            CONSTRAINT DF_ServiceRequest_UpdatedAt DEFAULT (sysdatetime()),

        CONSTRAINT PK_ServiceRequest PRIMARY KEY CLUSTERED (RequestId),
        CONSTRAINT CK_ServiceRequest_Priority
            CHECK (Priority IN ('low', 'normal', 'high', 'critical')),
        CONSTRAINT CK_ServiceRequest_Status
            CHECK (Status IN ('new', 'in_progress', 'resolved', 'closed'))
    );

    CREATE INDEX IX_ServiceRequest_Status_CreatedAt
        ON dbo.ServiceRequest (Status, CreatedAt DESC);

    CREATE INDEX IX_ServiceRequest_CreatedAt
        ON dbo.ServiceRequest (CreatedAt DESC);
END;
GO

IF NOT EXISTS (SELECT 1 FROM sys.database_principals WHERE name = N'helpdesk_app')
BEGIN
    CREATE ROLE helpdesk_app AUTHORIZATION dbo;
END;
GO

GRANT SELECT, INSERT, UPDATE ON dbo.ServiceRequest TO helpdesk_app;
GO

-- После создания доменного логина его можно добавить в роль приложения:
-- CREATE USER [DOMAIN\svc_helpdesk] FOR LOGIN [DOMAIN\svc_helpdesk];
-- ALTER ROLE helpdesk_app ADD MEMBER [DOMAIN\svc_helpdesk];

