--liquibase formatted sql

--changeset kabinator:015-insert-initial-data
--comment Insert initial data for BatchStatus table

-- Insert initial batch statuses
INSERT INTO dbo.BatchStatus (StatusName)
VALUES 
    ('Active'),
    ('InProgress'),
    ('Completed'),
    ('Error');
