-- V2: fixed starting data (roles, ML models, model inputs, draft risk policy).

INSERT INTO roles (role_code, scope_type, description) VALUES
 ('COMPANY_OWNER',         'COMPANY',    'Manages one company'),
 ('FACTORY_MANAGER',       'FACTORY',    'Manages one factory'),
 ('DEPARTMENT_SUPERVISOR', 'DEPARTMENT', 'Supervises one department'),
 ('OPERATOR',              'MACHINE',    'Operates an assigned machine'),
 ('PLATFORM_ADMIN',        'PLATFORM',   'Administers the platform'),
 ('OPERATIONS_MANAGER',    'PLATFORM',   'Coordinates service work'),
 ('TECHNICIAN',            'PLATFORM',   'Services client machines');

INSERT INTO model_versions
 (model_name, version, decision_threshold, minimum_recall_policy,
  fp_cost, fn_cost, selected_flag, status, artifact_location, evaluation_metrics)
VALUES
 ('logistic_regression','1.0.0',0.5,0.8,1,5,0,'ACTIVE','ml/models/logistic_regression.joblib',NULL),
 ('decision_tree','1.0.0',0.5,0.8,1,5,0,'ACTIVE','ml/models/decision_tree.joblib',NULL),
 ('random_forest','1.0.0',0.2,0.8,1,5,1,'ACTIVE','ml/models/random_forest.joblib',
  JSON_OBJECT('recall',0.8235,'precision',0.5657,'f1',0.6707,
              'false_alarm_rate',0.0223,'roc_auc',0.9653,'test_rows',2000));

INSERT INTO model_feature_contracts (model_version_id, feature_list, supported_types, schema_version)
SELECT model_version_id,
       JSON_ARRAY('Type','Air temperature [K]','Process temperature [K]',
                  'Rotational speed [rpm]','Torque [Nm]','Tool wear [min]'),
       JSON_ARRAY('L','M','H'),
       '1.0'
FROM model_versions
WHERE version = '1.0.0';

-- Draft policy: placeholder bands, inactive until the real bands are decided.
INSERT INTO risk_policy (policy_name, is_active, effective_from, company_id)
VALUES ('Global draft v1', 0, UTC_TIMESTAMP(3), NULL);

INSERT INTO risk_policy_bands (risk_policy_id, risk_level, min_probability, max_probability)
SELECT risk_policy_id, b.risk_level, b.min_p, b.max_p
FROM risk_policy
JOIN (SELECT 'LOW' AS risk_level, 0.0 AS min_p, 0.2 AS max_p
      UNION ALL SELECT 'MEDIUM', 0.2, 0.5
      UNION ALL SELECT 'HIGH',   0.5, 0.8
      UNION ALL SELECT 'CRITICAL', 0.8, 1.0) AS b
WHERE policy_name = 'Global draft v1';