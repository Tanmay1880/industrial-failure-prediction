-- V1: PMSP database structure (23 tables, MySQL 8).
-- Tables are listed parents-first so every foreign key points at a table that already exists.

-- companies
CREATE TABLE `companies` (
  `company_id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `company_name` varchar(160) NOT NULL,
  `legal_name` varchar(200) DEFAULT NULL,
  `status` varchar(20) NOT NULL DEFAULT 'ACTIVE',
  `created_at` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `updated_at` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
  PRIMARY KEY (`company_id`),
  CONSTRAINT `chk_companies_status` CHECK ((`status` in (_utf8mb4'ACTIVE',_utf8mb4'INACTIVE',_utf8mb4'SUSPENDED')))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- factories
CREATE TABLE `factories` (
  `factory_id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `company_id` bigint unsigned NOT NULL,
  `factory_name` varchar(160) NOT NULL,
  `address` varchar(255) DEFAULT NULL,
  `status` varchar(20) NOT NULL DEFAULT 'ACTIVE',
  `created_at` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `updated_at` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
  PRIMARY KEY (`factory_id`),
  UNIQUE KEY `uq_factory_name` (`company_id`,`factory_name`),
  UNIQUE KEY `uq_factory_tenant` (`company_id`,`factory_id`),
  CONSTRAINT `fk_factory_company` FOREIGN KEY (`company_id`) REFERENCES `companies` (`company_id`),
  CONSTRAINT `chk_factory_status` CHECK ((`status` in (_utf8mb4'ACTIVE',_utf8mb4'INACTIVE')))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- departments
CREATE TABLE `departments` (
  `department_id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `company_id` bigint unsigned NOT NULL,
  `factory_id` bigint unsigned NOT NULL,
  `department_name` varchar(160) NOT NULL,
  `status` varchar(20) NOT NULL DEFAULT 'ACTIVE',
  `created_at` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `updated_at` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
  PRIMARY KEY (`department_id`),
  UNIQUE KEY `uq_factory_department` (`factory_id`,`department_name`),
  UNIQUE KEY `uq_factory_department_id` (`factory_id`,`department_id`),
  UNIQUE KEY `uq_company_department_id` (`company_id`,`department_id`),
  KEY `fk_department_factory` (`company_id`,`factory_id`),
  CONSTRAINT `fk_department_factory` FOREIGN KEY (`company_id`, `factory_id`) REFERENCES `factories` (`company_id`, `factory_id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `chk_department_status` CHECK ((`status` in (_utf8mb4'ACTIVE',_utf8mb4'INACTIVE')))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- users
CREATE TABLE `users` (
  `user_id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `company_id` bigint unsigned DEFAULT NULL,
  `email` varchar(254) NOT NULL,
  `password_hash` varchar(255) NOT NULL,
  `full_name` varchar(160) NOT NULL,
  `account_status` varchar(20) NOT NULL DEFAULT 'ACTIVE',
  `created_at` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `updated_at` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
  PRIMARY KEY (`user_id`),
  UNIQUE KEY `uq_users_email` (`email`),
  KEY `fk_users_company` (`company_id`),
  CONSTRAINT `fk_users_company` FOREIGN KEY (`company_id`) REFERENCES `companies` (`company_id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `chk_users_account_status` CHECK ((`account_status` in (_utf8mb4'ACTIVE',_utf8mb4'INACTIVE',_utf8mb4'LOCKED')))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- roles
CREATE TABLE `roles` (
  `role_id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `role_code` varchar(50) NOT NULL,
  `scope_type` varchar(20) NOT NULL,
  `description` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`role_id`),
  UNIQUE KEY `uq_roles_role_code` (`role_code`),
  UNIQUE KEY `uq_role_id_scope` (`role_id`,`scope_type`),
  CONSTRAINT `chk_roles_scope_type` CHECK ((`scope_type` in (_utf8mb4'PLATFORM',_utf8mb4'COMPANY',_utf8mb4'FACTORY',_utf8mb4'DEPARTMENT',_utf8mb4'MACHINE')))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- machines
CREATE TABLE `machines` (
  `machine_id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `company_id` bigint unsigned NOT NULL,
  `factory_id` bigint unsigned NOT NULL,
  `department_id` bigint unsigned NOT NULL,
  `machine_code` varchar(80) NOT NULL,
  `machine_name` varchar(160) NOT NULL,
  `machine_type` char(1) NOT NULL,
  `operating_status` varchar(30) NOT NULL DEFAULT 'IDLE',
  `commissioned_at` datetime(3) DEFAULT NULL,
  `decommissioned_at` datetime(3) DEFAULT NULL,
  `created_at` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `updated_at` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
  PRIMARY KEY (`machine_id`),
  UNIQUE KEY `uq_factory_machine_code` (`factory_id`,`machine_code`),
  UNIQUE KEY `uq_company_factory_machine` (`company_id`,`factory_id`,`machine_id`),
  KEY `fk_machine_company_department` (`company_id`,`department_id`),
  KEY `fk_machine_factory_department` (`factory_id`,`department_id`),
  CONSTRAINT `fk_machine_company_department` FOREIGN KEY (`company_id`, `department_id`) REFERENCES `departments` (`company_id`, `department_id`),
  CONSTRAINT `fk_machine_factory_department` FOREIGN KEY (`factory_id`, `department_id`) REFERENCES `departments` (`factory_id`, `department_id`),
  CONSTRAINT `chk_machine_operating_status` CHECK ((`operating_status` in (_utf8mb4'RUNNING',_utf8mb4'IDLE',_utf8mb4'UNDER_MAINTENANCE',_utf8mb4'STOPPED',_utf8mb4'DECOMMISSIONED'))),
  CONSTRAINT `chk_machine_type` CHECK ((`machine_type` in (_utf8mb4'L',_utf8mb4'M',_utf8mb4'H')))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- role_memberships
CREATE TABLE `role_memberships` (
  `membership_id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `user_id` bigint unsigned NOT NULL,
  `role_id` bigint unsigned NOT NULL,
  `company_id` bigint unsigned DEFAULT NULL,
  `factory_id` bigint unsigned DEFAULT NULL,
  `department_id` bigint unsigned DEFAULT NULL,
  `machine_id` bigint unsigned DEFAULT NULL,
  `membership_status` varchar(20) NOT NULL DEFAULT 'ACTIVE',
  `scope_type` varchar(20) NOT NULL,
  `created_at` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `updated_at` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
  PRIMARY KEY (`membership_id`),
  UNIQUE KEY `uq_active_membership` (`user_id`,`role_id`,`scope_type`,((case when (`membership_status` = _utf8mb4'ACTIVE') then coalesce(`company_id`,`factory_id`,`department_id`,`machine_id`,0) end))),
  KEY `fk_membership_company` (`company_id`),
  KEY `fk_membership_factory` (`factory_id`),
  KEY `fk_membership_department` (`department_id`),
  KEY `fk_membership_machine` (`machine_id`),
  KEY `fk_membership_role_scope` (`role_id`,`scope_type`),
  CONSTRAINT `fk_membership_company` FOREIGN KEY (`company_id`) REFERENCES `companies` (`company_id`),
  CONSTRAINT `fk_membership_department` FOREIGN KEY (`department_id`) REFERENCES `departments` (`department_id`),
  CONSTRAINT `fk_membership_factory` FOREIGN KEY (`factory_id`) REFERENCES `factories` (`factory_id`),
  CONSTRAINT `fk_membership_machine` FOREIGN KEY (`machine_id`) REFERENCES `machines` (`machine_id`),
  CONSTRAINT `fk_membership_role_scope` FOREIGN KEY (`role_id`, `scope_type`) REFERENCES `roles` (`role_id`, `scope_type`),
  CONSTRAINT `fk_membership_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`),
  CONSTRAINT `chk_membership_scope` CHECK ((((`scope_type` = _utf8mb4'PLATFORM') and (`company_id` is null) and (`factory_id` is null) and (`department_id` is null) and (`machine_id` is null)) or ((`scope_type` = _utf8mb4'COMPANY') and (`company_id` is not null) and (`factory_id` is null) and (`department_id` is null) and (`machine_id` is null)) or ((`scope_type` = _utf8mb4'FACTORY') and (`company_id` is null) and (`factory_id` is not null) and (`department_id` is null) and (`machine_id` is null)) or ((`scope_type` = _utf8mb4'DEPARTMENT') and (`company_id` is null) and (`factory_id` is null) and (`department_id` is not null) and (`machine_id` is null)) or ((`scope_type` = _utf8mb4'MACHINE') and (`company_id` is null) and (`factory_id` is null) and (`department_id` is null) and (`machine_id` is not null)))),
  CONSTRAINT `chk_membership_status` CHECK ((`membership_status` in (_utf8mb4'ACTIVE',_utf8mb4'INACTIVE')))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- refresh_tokens
CREATE TABLE `refresh_tokens` (
  `refresh_token_id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `user_id` bigint unsigned NOT NULL,
  `token_hash` char(64) NOT NULL,
  `issued_at` datetime(3) NOT NULL,
  `expires_at` datetime(3) NOT NULL,
  `revoked_at` datetime(3) DEFAULT NULL,
  `replaced_by_token_id` bigint unsigned DEFAULT NULL,
  `created_at` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  PRIMARY KEY (`refresh_token_id`),
  UNIQUE KEY `uq_refresh_token_hash` (`token_hash`),
  KEY `fk_replaced_by_token` (`replaced_by_token_id`),
  KEY `idx_refresh_user_expiry` (`user_id`,`expires_at`),
  CONSTRAINT `fk_refresh_token_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`) ON DELETE RESTRICT,
  CONSTRAINT `fk_replaced_by_token` FOREIGN KEY (`replaced_by_token_id`) REFERENCES `refresh_tokens` (`refresh_token_id`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- machine_readings
CREATE TABLE `machine_readings` (
  `reading_id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `company_id` bigint unsigned NOT NULL,
  `factory_id` bigint unsigned NOT NULL,
  `machine_id` bigint unsigned NOT NULL,
  `submitted_by` bigint unsigned DEFAULT NULL,
  `source` varchar(20) NOT NULL,
  `machine_type_snapshot` char(1) NOT NULL,
  `air_temperature` decimal(8,3) NOT NULL,
  `process_temperature` decimal(8,3) NOT NULL,
  `rotational_speed` decimal(8,3) NOT NULL,
  `torque` decimal(8,3) NOT NULL,
  `tool_wear` decimal(8,3) NOT NULL,
  `recorded_at` datetime(3) NOT NULL,
  `created_at` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  PRIMARY KEY (`reading_id`),
  UNIQUE KEY `uq_reading_owner` (`company_id`,`factory_id`,`machine_id`,`reading_id`),
  KEY `fk_reading_submitter` (`submitted_by`),
  KEY `idx_machine_recorded_at` (`machine_id`,`recorded_at`),
  CONSTRAINT `fk_reading_machine` FOREIGN KEY (`company_id`, `factory_id`, `machine_id`) REFERENCES `machines` (`company_id`, `factory_id`, `machine_id`),
  CONSTRAINT `fk_reading_submitter` FOREIGN KEY (`submitted_by`) REFERENCES `users` (`user_id`),
  CONSTRAINT `chk_reading_machine_type` CHECK ((`machine_type_snapshot` in (_utf8mb4'L',_utf8mb4'M',_utf8mb4'H'))),
  CONSTRAINT `chk_reading_source` CHECK ((`source` in (_utf8mb4'MANUAL',_utf8mb4'SIMULATOR'))),
  CONSTRAINT `chk_reading_submitter` CHECK (((`source` <> _utf8mb4'MANUAL') or (`submitted_by` is not null))),
  CONSTRAINT `chk_reading_values` CHECK (((`air_temperature` >= 0) and (`process_temperature` >= 0) and (`rotational_speed` >= 0) and (`torque` >= 0) and (`tool_wear` >= 0)))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- model_versions
CREATE TABLE `model_versions` (
  `model_version_id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `model_name` varchar(80) NOT NULL,
  `version` varchar(40) NOT NULL,
  `decision_threshold` decimal(5,4) NOT NULL,
  `minimum_recall_policy` decimal(5,4) NOT NULL,
  `fp_cost` decimal(8,3) NOT NULL,
  `fn_cost` decimal(8,3) NOT NULL,
  `selected_flag` tinyint(1) NOT NULL DEFAULT '0',
  `status` varchar(20) NOT NULL DEFAULT 'DRAFT',
  `created_at` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `evaluation_metrics` json DEFAULT NULL,
  `artifact_location` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`model_version_id`),
  UNIQUE KEY `uq_model_name_version` (`model_name`,`version`),
  UNIQUE KEY `uq_one_selected_model` (((case when (`selected_flag` = 1) then 1 end))),
  CONSTRAINT `chk_model_costs` CHECK (((`fp_cost` >= 0) and (`fn_cost` >= 0))),
  CONSTRAINT `chk_model_recall` CHECK ((`minimum_recall_policy` between 0 and 1)),
  CONSTRAINT `chk_model_status` CHECK ((`status` in (_utf8mb4'DRAFT',_utf8mb4'ACTIVE',_utf8mb4'RETIRED'))),
  CONSTRAINT `chk_model_threshold` CHECK ((`decision_threshold` between 0 and 1)),
  CONSTRAINT `chk_selected_is_active` CHECK (((`selected_flag` = 0) or (`status` = _utf8mb4'ACTIVE')))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- model_feature_contracts
CREATE TABLE `model_feature_contracts` (
  `model_feature_contract_id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `model_version_id` bigint unsigned NOT NULL,
  `feature_list` json NOT NULL,
  `supported_types` json NOT NULL,
  `schema_version` varchar(40) NOT NULL,
  `created_at` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  PRIMARY KEY (`model_feature_contract_id`),
  UNIQUE KEY `uq_contract_model_version` (`model_version_id`),
  CONSTRAINT `fk_contract_model_version` FOREIGN KEY (`model_version_id`) REFERENCES `model_versions` (`model_version_id`) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- risk_policy
CREATE TABLE `risk_policy` (
  `risk_policy_id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `policy_name` varchar(100) NOT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT '0',
  `effective_from` datetime(3) NOT NULL,
  `effective_to` datetime(3) DEFAULT NULL,
  `created_at` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `company_id` bigint unsigned DEFAULT NULL,
  PRIMARY KEY (`risk_policy_id`),
  UNIQUE KEY `uq_one_active_policy` (((case when (`is_active` = 1) then coalesce(`company_id`,0) end))),
  KEY `fk_risk_policy_company` (`company_id`),
  CONSTRAINT `fk_risk_policy_company` FOREIGN KEY (`company_id`) REFERENCES `companies` (`company_id`) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- risk_policy_bands
CREATE TABLE `risk_policy_bands` (
  `risk_policy_id` bigint unsigned NOT NULL,
  `risk_level` varchar(20) NOT NULL,
  `min_probability` decimal(7,6) NOT NULL,
  `max_probability` decimal(7,6) NOT NULL,
  PRIMARY KEY (`risk_policy_id`,`risk_level`),
  CONSTRAINT `fk_band_policy` FOREIGN KEY (`risk_policy_id`) REFERENCES `risk_policy` (`risk_policy_id`),
  CONSTRAINT `chk_band_level` CHECK ((`risk_level` in (_utf8mb4'LOW',_utf8mb4'MEDIUM',_utf8mb4'HIGH',_utf8mb4'CRITICAL'))),
  CONSTRAINT `chk_band_range` CHECK (((`min_probability` >= 0) and (`max_probability` <= 1) and (`min_probability` < `max_probability`)))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- prediction_jobs
CREATE TABLE `prediction_jobs` (
  `prediction_job_id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `company_id` bigint unsigned NOT NULL,
  `factory_id` bigint unsigned NOT NULL,
  `machine_id` bigint unsigned NOT NULL,
  `reading_id` bigint unsigned NOT NULL,
  `status` varchar(20) NOT NULL DEFAULT 'QUEUED',
  `attempt_count` int unsigned NOT NULL DEFAULT '0',
  `idempotency_key` varchar(100) NOT NULL,
  `request_payload_hash` char(64) NOT NULL,
  `requested_at` datetime(3) NOT NULL,
  `started_at` datetime(3) DEFAULT NULL,
  `completed_at` datetime(3) DEFAULT NULL,
  `error_code` varchar(80) DEFAULT NULL,
  `error_message` text,
  PRIMARY KEY (`prediction_job_id`),
  UNIQUE KEY `uq_prediction_job_idempotency` (`company_id`,`idempotency_key`),
  UNIQUE KEY `uq_job_owner` (`company_id`,`factory_id`,`machine_id`,`reading_id`,`prediction_job_id`),
  KEY `fk_job_reading` (`reading_id`),
  KEY `idx_job_status_requested` (`status`,`requested_at`),
  KEY `idx_job_company_machine_requested` (`company_id`,`machine_id`,`requested_at`),
  CONSTRAINT `fk_job_machine` FOREIGN KEY (`company_id`, `factory_id`, `machine_id`) REFERENCES `machines` (`company_id`, `factory_id`, `machine_id`),
  CONSTRAINT `fk_job_reading_owner` FOREIGN KEY (`company_id`, `factory_id`, `machine_id`, `reading_id`) REFERENCES `machine_readings` (`company_id`, `factory_id`, `machine_id`, `reading_id`),
  CONSTRAINT `chk_prediction_job_status` CHECK ((`status` in (_utf8mb4'QUEUED',_utf8mb4'RUNNING',_utf8mb4'SUCCEEDED',_utf8mb4'FAILED',_utf8mb4'CANCELLED')))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- predictions
CREATE TABLE `predictions` (
  `prediction_id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `company_id` bigint unsigned NOT NULL,
  `factory_id` bigint unsigned NOT NULL,
  `prediction_job_id` bigint unsigned NOT NULL,
  `machine_id` bigint unsigned NOT NULL,
  `reading_id` bigint unsigned NOT NULL,
  `model_version_id` bigint unsigned NOT NULL,
  `failure_probability` decimal(7,6) NOT NULL,
  `threshold_used` decimal(5,4) NOT NULL,
  `failure_predicted` tinyint(1) NOT NULL,
  `risk_level` varchar(20) NOT NULL,
  `predicted_at` datetime(3) NOT NULL,
  `risk_policy_id` bigint unsigned NOT NULL,
  PRIMARY KEY (`prediction_id`),
  UNIQUE KEY `uq_prediction_job` (`prediction_job_id`),
  UNIQUE KEY `uq_company_factory_prediction` (`company_id`,`factory_id`,`prediction_id`),
  UNIQUE KEY `uq_prediction_owner` (`company_id`,`factory_id`,`machine_id`,`prediction_id`),
  KEY `fk_prediction_reading` (`reading_id`),
  KEY `fk_prediction_model` (`model_version_id`),
  KEY `fk_prediction_risk_policy` (`risk_policy_id`),
  KEY `idx_prediction_company_machine_time` (`company_id`,`machine_id`,`predicted_at`),
  KEY `fk_prediction_job_owner` (`company_id`,`factory_id`,`machine_id`,`reading_id`,`prediction_job_id`),
  CONSTRAINT `fk_prediction_job_owner` FOREIGN KEY (`company_id`, `factory_id`, `machine_id`, `reading_id`, `prediction_job_id`) REFERENCES `prediction_jobs` (`company_id`, `factory_id`, `machine_id`, `reading_id`, `prediction_job_id`),
  CONSTRAINT `fk_prediction_machine` FOREIGN KEY (`company_id`, `factory_id`, `machine_id`) REFERENCES `machines` (`company_id`, `factory_id`, `machine_id`),
  CONSTRAINT `fk_prediction_model` FOREIGN KEY (`model_version_id`) REFERENCES `model_versions` (`model_version_id`),
  CONSTRAINT `fk_prediction_risk_policy` FOREIGN KEY (`risk_policy_id`) REFERENCES `risk_policy` (`risk_policy_id`),
  CONSTRAINT `chk_failure_probability` CHECK ((`failure_probability` between 0 and 1)),
  CONSTRAINT `chk_prediction_risk_level` CHECK ((`risk_level` in (_utf8mb4'LOW',_utf8mb4'MEDIUM',_utf8mb4'HIGH',_utf8mb4'CRITICAL'))),
  CONSTRAINT `chk_threshold_used` CHECK ((`threshold_used` between 0 and 1))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- prediction_model_results
CREATE TABLE `prediction_model_results` (
  `prediction_model_result_id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `prediction_job_id` bigint unsigned NOT NULL,
  `model_version_id` bigint unsigned NOT NULL,
  `probability` decimal(7,6) NOT NULL,
  `predicted_label` varchar(20) NOT NULL,
  `created_at` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  PRIMARY KEY (`prediction_model_result_id`),
  UNIQUE KEY `uq_job_model_result` (`prediction_job_id`,`model_version_id`),
  KEY `fk_model_result_version` (`model_version_id`),
  CONSTRAINT `fk_model_result_job` FOREIGN KEY (`prediction_job_id`) REFERENCES `prediction_jobs` (`prediction_job_id`),
  CONSTRAINT `fk_model_result_version` FOREIGN KEY (`model_version_id`) REFERENCES `model_versions` (`model_version_id`),
  CONSTRAINT `chk_model_result_label` CHECK ((`predicted_label` in (_utf8mb4'NORMAL',_utf8mb4'FAILURE'))),
  CONSTRAINT `chk_model_result_probability` CHECK ((`probability` between 0 and 1))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- alerts
CREATE TABLE `alerts` (
  `alert_id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `company_id` bigint unsigned NOT NULL,
  `factory_id` bigint unsigned NOT NULL,
  `prediction_id` bigint unsigned DEFAULT NULL,
  `machine_id` bigint unsigned NOT NULL,
  `alert_type` varchar(40) NOT NULL,
  `severity` varchar(20) NOT NULL,
  `status` varchar(20) NOT NULL DEFAULT 'OPEN',
  `message` text NOT NULL,
  `created_at` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `updated_at` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
  PRIMARY KEY (`alert_id`),
  UNIQUE KEY `uq_alert_owner` (`company_id`,`factory_id`,`machine_id`,`alert_id`),
  KEY `fk_alert_prediction` (`company_id`,`factory_id`,`prediction_id`),
  KEY `idx_alert_company_status_time` (`company_id`,`status`,`created_at`),
  KEY `idx_alert_severity_status_time` (`severity`,`status`,`created_at`),
  KEY `fk_alert_prediction_owner` (`company_id`,`factory_id`,`machine_id`,`prediction_id`),
  CONSTRAINT `fk_alert_machine` FOREIGN KEY (`company_id`, `factory_id`, `machine_id`) REFERENCES `machines` (`company_id`, `factory_id`, `machine_id`),
  CONSTRAINT `fk_alert_prediction_owner` FOREIGN KEY (`company_id`, `factory_id`, `machine_id`, `prediction_id`) REFERENCES `predictions` (`company_id`, `factory_id`, `machine_id`, `prediction_id`),
  CONSTRAINT `chk_alert_has_prediction` CHECK (((`alert_type` <> _utf8mb4'FAILURE_RISK') or (`prediction_id` is not null))),
  CONSTRAINT `chk_alert_severity` CHECK ((`severity` in (_utf8mb4'LOW',_utf8mb4'MEDIUM',_utf8mb4'HIGH',_utf8mb4'CRITICAL'))),
  CONSTRAINT `chk_alert_status` CHECK ((`status` in (_utf8mb4'OPEN',_utf8mb4'ACKNOWLEDGED',_utf8mb4'RESOLVED',_utf8mb4'DISMISSED'))),
  CONSTRAINT `chk_alert_type` CHECK ((`alert_type` in (_utf8mb4'FAILURE_RISK',_utf8mb4'MODEL_FAILURE',_utf8mb4'SYSTEM')))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- maintenance_requests
CREATE TABLE `maintenance_requests` (
  `request_id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `company_id` bigint unsigned NOT NULL,
  `factory_id` bigint unsigned NOT NULL,
  `machine_id` bigint unsigned NOT NULL,
  `alert_id` bigint unsigned DEFAULT NULL,
  `requested_by` bigint unsigned NOT NULL,
  `description` text NOT NULL,
  `priority` varchar(20) NOT NULL DEFAULT 'MEDIUM',
  `status` varchar(30) NOT NULL DEFAULT 'DRAFT',
  `preferred_date` date DEFAULT NULL,
  `created_at` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `updated_at` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
  PRIMARY KEY (`request_id`),
  UNIQUE KEY `uq_company_factory_request` (`company_id`,`factory_id`,`request_id`),
  KEY `fk_maintenance_alert` (`alert_id`),
  KEY `fk_maintenance_requester` (`requested_by`),
  KEY `idx_maintenance_company_status_priority` (`company_id`,`status`,`priority`,`created_at`),
  KEY `fk_request_alert_owner` (`company_id`,`factory_id`,`machine_id`,`alert_id`),
  CONSTRAINT `fk_maintenance_machine` FOREIGN KEY (`company_id`, `factory_id`, `machine_id`) REFERENCES `machines` (`company_id`, `factory_id`, `machine_id`),
  CONSTRAINT `fk_maintenance_requester` FOREIGN KEY (`requested_by`) REFERENCES `users` (`user_id`),
  CONSTRAINT `fk_request_alert_owner` FOREIGN KEY (`company_id`, `factory_id`, `machine_id`, `alert_id`) REFERENCES `alerts` (`company_id`, `factory_id`, `machine_id`, `alert_id`),
  CONSTRAINT `chk_maintenance_priority` CHECK ((`priority` in (_utf8mb4'LOW',_utf8mb4'MEDIUM',_utf8mb4'HIGH',_utf8mb4'CRITICAL'))),
  CONSTRAINT `chk_maintenance_status` CHECK ((`status` in (_utf8mb4'DRAFT',_utf8mb4'PENDING_APPROVAL',_utf8mb4'REJECTED',_utf8mb4'APPROVED',_utf8mb4'SCHEDULED',_utf8mb4'IN_PROGRESS',_utf8mb4'COMPLETED',_utf8mb4'VERIFIED',_utf8mb4'CANCELLED')))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- maintenance_approvals
CREATE TABLE `maintenance_approvals` (
  `approval_id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `company_id` bigint unsigned NOT NULL,
  `factory_id` bigint unsigned NOT NULL,
  `request_id` bigint unsigned NOT NULL,
  `approved_by` bigint unsigned NOT NULL,
  `decision` varchar(20) NOT NULL,
  `comments` text,
  `decision_at` datetime(3) NOT NULL,
  PRIMARY KEY (`approval_id`),
  KEY `fk_approval_request` (`company_id`,`factory_id`,`request_id`),
  KEY `fk_approval_user` (`approved_by`),
  CONSTRAINT `fk_approval_request` FOREIGN KEY (`company_id`, `factory_id`, `request_id`) REFERENCES `maintenance_requests` (`company_id`, `factory_id`, `request_id`),
  CONSTRAINT `fk_approval_user` FOREIGN KEY (`approved_by`) REFERENCES `users` (`user_id`),
  CONSTRAINT `chk_approval_decision` CHECK ((`decision` in (_utf8mb4'APPROVED',_utf8mb4'REJECTED')))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- technician_assignments
CREATE TABLE `technician_assignments` (
  `assignment_id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `company_id` bigint unsigned NOT NULL,
  `factory_id` bigint unsigned NOT NULL,
  `request_id` bigint unsigned NOT NULL,
  `technician_id` bigint unsigned NOT NULL,
  `assigned_by` bigint unsigned NOT NULL,
  `scheduled_at` datetime(3) NOT NULL,
  `assignment_status` varchar(30) NOT NULL DEFAULT 'ASSIGNED',
  `assigned_at` datetime(3) NOT NULL,
  `accepted_at` datetime(3) DEFAULT NULL,
  `started_at` datetime(3) DEFAULT NULL,
  `completed_at` datetime(3) DEFAULT NULL,
  `cancelled_at` datetime(3) DEFAULT NULL,
  PRIMARY KEY (`assignment_id`),
  KEY `fk_assignment_request` (`company_id`,`factory_id`,`request_id`),
  KEY `fk_assignment_assigned_by` (`assigned_by`),
  KEY `idx_technician_assignment_schedule` (`technician_id`,`assignment_status`,`scheduled_at`),
  CONSTRAINT `fk_assignment_assigned_by` FOREIGN KEY (`assigned_by`) REFERENCES `users` (`user_id`),
  CONSTRAINT `fk_assignment_request` FOREIGN KEY (`company_id`, `factory_id`, `request_id`) REFERENCES `maintenance_requests` (`company_id`, `factory_id`, `request_id`),
  CONSTRAINT `fk_assignment_technician` FOREIGN KEY (`technician_id`) REFERENCES `users` (`user_id`),
  CONSTRAINT `chk_assignment_status` CHECK ((`assignment_status` in (_utf8mb4'ASSIGNED',_utf8mb4'ACCEPTED',_utf8mb4'IN_PROGRESS',_utf8mb4'COMPLETED',_utf8mb4'CANCELLED',_utf8mb4'REASSIGNED')))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- service_reports
CREATE TABLE `service_reports` (
  `report_id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `company_id` bigint unsigned NOT NULL,
  `factory_id` bigint unsigned NOT NULL,
  `request_id` bigint unsigned NOT NULL,
  `technician_id` bigint unsigned NOT NULL,
  `work_description` text NOT NULL,
  `parts_used` text,
  `work_status` varchar(30) NOT NULL,
  `started_at` datetime(3) DEFAULT NULL,
  `completed_at` datetime(3) DEFAULT NULL,
  `verified_by` bigint unsigned DEFAULT NULL,
  `verified_at` datetime(3) DEFAULT NULL,
  `created_at` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `updated_at` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
  PRIMARY KEY (`report_id`),
  KEY `fk_service_report_request` (`company_id`,`factory_id`,`request_id`),
  KEY `fk_service_report_technician` (`technician_id`),
  KEY `fk_service_report_verifier` (`verified_by`),
  CONSTRAINT `fk_service_report_request` FOREIGN KEY (`company_id`, `factory_id`, `request_id`) REFERENCES `maintenance_requests` (`company_id`, `factory_id`, `request_id`),
  CONSTRAINT `fk_service_report_technician` FOREIGN KEY (`technician_id`) REFERENCES `users` (`user_id`),
  CONSTRAINT `fk_service_report_verifier` FOREIGN KEY (`verified_by`) REFERENCES `users` (`user_id`),
  CONSTRAINT `chk_service_report_status` CHECK ((`work_status` in (_utf8mb4'IN_PROGRESS',_utf8mb4'COMPLETED',_utf8mb4'NEEDS_FOLLOW_UP')))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- notifications
CREATE TABLE `notifications` (
  `notification_id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `user_id` bigint unsigned NOT NULL,
  `notification_type` varchar(50) NOT NULL,
  `title` varchar(180) NOT NULL,
  `message` text NOT NULL,
  `related_entity_type` varchar(50) DEFAULT NULL,
  `related_entity_id` bigint unsigned DEFAULT NULL,
  `read_at` datetime(3) DEFAULT NULL,
  `created_at` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  PRIMARY KEY (`notification_id`),
  KEY `idx_notification_user_read_created` (`user_id`,`read_at`,`created_at`),
  CONSTRAINT `fk_notification_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- audit_logs
CREATE TABLE `audit_logs` (
  `audit_log_id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `actor_user_id` bigint unsigned DEFAULT NULL,
  `company_id` bigint unsigned DEFAULT NULL,
  `action` varchar(100) NOT NULL,
  `entity_type` varchar(80) NOT NULL,
  `entity_id` varchar(80) NOT NULL,
  `details` json DEFAULT NULL,
  `ip_address` varchar(45) DEFAULT NULL,
  `created_at` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  PRIMARY KEY (`audit_log_id`),
  KEY `fk_audit_actor` (`actor_user_id`),
  KEY `idx_audit_company_created` (`company_id`,`created_at`),
  CONSTRAINT `fk_audit_actor` FOREIGN KEY (`actor_user_id`) REFERENCES `users` (`user_id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `fk_audit_company` FOREIGN KEY (`company_id`) REFERENCES `companies` (`company_id`) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- True/false columns are TINYINT in MySQL, so restrict them to 0 or 1.
ALTER TABLE risk_policy   ADD CONSTRAINT chk_policy_is_active       CHECK (is_active IN (0,1));
ALTER TABLE model_versions ADD CONSTRAINT chk_model_selected_flag    CHECK (selected_flag IN (0,1));
ALTER TABLE predictions   ADD CONSTRAINT chk_prediction_failure_flag CHECK (failure_predicted IN (0,1));