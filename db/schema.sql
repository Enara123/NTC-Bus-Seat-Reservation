-- NTC Bus Seat Reservation: database schema
-- Matches the Sequelize models in auth-service, schedule-management-service
-- and booking-service. All three services share this one database.
--
-- Usage:
--   mysql -u root -p -e "CREATE DATABASE ntc_bus"
--   mysql -u root -p ntc_bus < db/schema.sql
--   mysql -u root -p ntc_bus < db/seed.sql

SET NAMES utf8mb4;

-- ---------------------------------------------------------------------------
-- Auth service: users, roles and role-based permissions
-- ---------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `Users` (
  `userId`    INT NOT NULL AUTO_INCREMENT,
  `firstName` VARCHAR(255) NOT NULL,
  `lastName`  VARCHAR(255) NOT NULL,
  `email`     VARCHAR(255) NOT NULL UNIQUE,
  `telephone` INT NOT NULL,
  `password`  VARCHAR(255) NOT NULL COMMENT 'bcrypt hash',
  `username`  VARCHAR(255) NOT NULL UNIQUE,
  `status`    TINYINT DEFAULT 1,
  `createdAt` DATETIME NOT NULL,
  `updatedAt` DATETIME NOT NULL,
  PRIMARY KEY (`userId`)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS `Roles` (
  `roleId`    INT NOT NULL AUTO_INCREMENT,
  `name`      VARCHAR(255) NOT NULL UNIQUE,
  `status`    TINYINT DEFAULT 1,
  `createdAt` DATETIME NOT NULL,
  `updatedAt` DATETIME NOT NULL,
  PRIMARY KEY (`roleId`)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS `user_roles` (
  `userRoleId` INT NOT NULL AUTO_INCREMENT,
  `userId`     INT NOT NULL,
  `roleId`     INT NOT NULL,
  PRIMARY KEY (`userRoleId`),
  FOREIGN KEY (`userId`) REFERENCES `Users` (`userId`) ON DELETE CASCADE ON UPDATE CASCADE,
  FOREIGN KEY (`roleId`) REFERENCES `Roles` (`roleId`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

-- `resource` is the first path segment of an API route (e.g. "bus" for /bus/:id).
-- `accessType` is a comma-separated list of read, write, update, delete.
CREATE TABLE IF NOT EXISTS `role_access` (
  `accessId`   INT NOT NULL AUTO_INCREMENT,
  `resource`   VARCHAR(20) NOT NULL,
  `accessType` TEXT NOT NULL,
  `name`       VARCHAR(255) NOT NULL,
  `createdAt`  DATETIME NOT NULL,
  `updatedAt`  DATETIME NOT NULL,
  PRIMARY KEY (`accessId`)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS `role_access_mapping` (
  `id`       INT NOT NULL AUTO_INCREMENT,
  `roleId`   INT NOT NULL,
  `accessId` INT NOT NULL,
  PRIMARY KEY (`id`),
  FOREIGN KEY (`roleId`)   REFERENCES `Roles` (`roleId`)         ON DELETE CASCADE ON UPDATE CASCADE,
  FOREIGN KEY (`accessId`) REFERENCES `role_access` (`accessId`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------------
-- Schedule management service: routes, cities, buses and schedules
-- ---------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `route` (
  `routeId`       INT NOT NULL AUTO_INCREMENT,
  `routeName`     VARCHAR(255) NOT NULL UNIQUE,
  `estimatedTime` VARCHAR(255),
  `distance`      DECIMAL(10,2),
  `createdAt`     DATETIME NOT NULL,
  `updatedAt`     DATETIME NOT NULL,
  PRIMARY KEY (`routeId`)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS `city` (
  `cityId` INT NOT NULL AUTO_INCREMENT,
  `name`   VARCHAR(255) NOT NULL UNIQUE,
  PRIMARY KEY (`cityId`)
) ENGINE=InnoDB;

-- Ordered list of cities a route passes through.
CREATE TABLE IF NOT EXISTS `route_city` (
  `routeCityId`   INT NOT NULL AUTO_INCREMENT,
  `routeId`       INT NOT NULL,
  `cityId`        INT NOT NULL,
  `sequenceOrder` INT NOT NULL,
  PRIMARY KEY (`routeCityId`),
  FOREIGN KEY (`routeId`) REFERENCES `route` (`routeId`),
  FOREIGN KEY (`cityId`)  REFERENCES `city` (`cityId`)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS `buses` (
  `busId`        INT NOT NULL AUTO_INCREMENT,
  `operatorId`   INT NOT NULL,
  `permitId`     VARCHAR(255) NOT NULL UNIQUE,
  `vehicleRegNo` VARCHAR(255) NOT NULL UNIQUE,
  `status`       TINYINT DEFAULT 1,
  `type`         ENUM('luxury', 'normal') NOT NULL,
  `seatCount`    INT NOT NULL,
  `routeId`      INT NULL,
  `createdAt`    DATETIME NOT NULL,
  `updatedAt`    DATETIME NOT NULL,
  PRIMARY KEY (`busId`),
  FOREIGN KEY (`routeId`) REFERENCES `route` (`routeId`) ON DELETE SET NULL
) ENGINE=InnoDB;

-- A recurring timetable for a route, e.g. daily departures in one direction.
CREATE TABLE IF NOT EXISTS `schedule_template` (
  `templateId`        INT NOT NULL AUTO_INCREMENT,
  `routeId`           INT NOT NULL,
  `direction`         VARCHAR(255) NOT NULL,
  `startTime`         TIME NOT NULL,
  `endTime`           TIME NOT NULL,
  `recurrencePattern` VARCHAR(255) NOT NULL,
  `status`            TINYINT DEFAULT 1,
  `createdAt`         DATETIME NOT NULL,
  `updatedAt`         DATETIME NOT NULL,
  PRIMARY KEY (`templateId`),
  FOREIGN KEY (`routeId`) REFERENCES `route` (`routeId`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

-- The bus and time slot for each departure in a template.
CREATE TABLE IF NOT EXISTS `schedule_template_details` (
  `detailsId`  INT NOT NULL AUTO_INCREMENT,
  `busId`      INT NOT NULL,
  `startTime`  TIME NOT NULL,
  `endTime`    TIME NOT NULL,
  `templateId` INT NOT NULL,
  `status`     TINYINT DEFAULT 1,
  PRIMARY KEY (`detailsId`),
  FOREIGN KEY (`busId`)      REFERENCES `buses` (`busId`)                  ON DELETE CASCADE ON UPDATE CASCADE,
  FOREIGN KEY (`templateId`) REFERENCES `schedule_template` (`templateId`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

-- Concrete trips generated from a template for a date range.
CREATE TABLE IF NOT EXISTS `Schedules` (
  `scheduleId`      INT NOT NULL AUTO_INCREMENT,
  `routeId`         INT NOT NULL,
  `templateId`      INT NOT NULL,
  `busId`           INT NOT NULL,
  `startTime`       DATETIME NOT NULL,
  `endTime`         DATETIME NOT NULL,
  `status`          ENUM('active', 'replaced', 'inactive') NOT NULL,
  `replacedBusId`   INT NULL,
  `reasonForChange` VARCHAR(255),
  `remarks`         VARCHAR(255),
  `createdAt`       DATETIME NOT NULL,
  `updatedAt`       DATETIME NOT NULL,
  PRIMARY KEY (`scheduleId`),
  FOREIGN KEY (`routeId`)       REFERENCES `route` (`routeId`),
  FOREIGN KEY (`templateId`)    REFERENCES `schedule_template` (`templateId`),
  FOREIGN KEY (`busId`)         REFERENCES `buses` (`busId`),
  FOREIGN KEY (`replacedBusId`) REFERENCES `buses` (`busId`)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------------
-- Booking service
-- ---------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `Bookings` (
  `bookingId`   INT NOT NULL AUTO_INCREMENT,
  `name`        VARCHAR(255) NOT NULL,
  `contact`     VARCHAR(255) NOT NULL,
  `NIC`         VARCHAR(255) NOT NULL UNIQUE,
  `scheduleId`  INT NOT NULL,
  `seatsBooked` INT NOT NULL,
  `dateBooked`  DATETIME NOT NULL,
  `createdAt`   DATETIME NOT NULL,
  `updatedAt`   DATETIME NOT NULL,
  PRIMARY KEY (`bookingId`),
  FOREIGN KEY (`scheduleId`) REFERENCES `Schedules` (`scheduleId`)
) ENGINE=InnoDB;
