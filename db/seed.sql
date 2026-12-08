-- Starter roles and permissions so the services work after a fresh setup.
-- New users from POST /auth/register get role 2 (commuter).
-- Run after schema.sql.

INSERT INTO `Roles` (`roleId`, `name`, `createdAt`, `updatedAt`) VALUES
  (1, 'ntc_admin',    NOW(), NOW()),
  (2, 'commuter',     NOW(), NOW()),
  (3, 'bus_operator', NOW(), NOW());

INSERT INTO `role_access` (`accessId`, `resource`, `accessType`, `name`, `createdAt`, `updatedAt`) VALUES
  (1,  'bus',               'read,write,update,delete', 'Manage buses',              NOW(), NOW()),
  (2,  'cities',            'read,write,update,delete', 'Manage cities',             NOW(), NOW()),
  (3,  'routes',            'read,write,update,delete', 'Manage routes',             NOW(), NOW()),
  (4,  'schedule-template', 'read,write,update,delete', 'Manage schedule templates', NOW(), NOW()),
  (5,  'schedule',          'read,write,update,delete', 'Manage schedules',          NOW(), NOW()),
  (6,  'schedule',          'read',                     'View schedules',            NOW(), NOW()),
  (7,  'routes',            'read',                     'View routes',               NOW(), NOW()),
  (8,  'cities',            'read',                     'View cities',               NOW(), NOW()),
  (9,  'bus',               'read,update',              'View and update own buses', NOW(), NOW()),
  (10, 'schedule',          'read,update',              'View and update schedules', NOW(), NOW());

INSERT INTO `role_access_mapping` (`roleId`, `accessId`) VALUES
  -- NTC admin: full access to everything
  (1, 1), (1, 2), (1, 3), (1, 4), (1, 5),
  -- Commuter: read-only timetable access
  (2, 6), (2, 7), (2, 8),
  -- Bus operator: their buses and schedule changes
  (3, 9), (3, 10), (3, 7), (3, 8);
