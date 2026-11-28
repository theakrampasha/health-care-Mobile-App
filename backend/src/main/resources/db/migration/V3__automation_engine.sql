CREATE TABLE automation_rules (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    hospital_id BIGINT NOT NULL,
    name VARCHAR(150) NOT NULL,
    trigger_event VARCHAR(80) NOT NULL,
    conditions_json VARCHAR(1000) NOT NULL DEFAULT '{}',
    actions_json VARCHAR(1000) NOT NULL DEFAULT '[]',
    responsible_agent VARCHAR(80) NOT NULL,
    enabled BOOLEAN NOT NULL DEFAULT TRUE,
    requires_human_approval BOOLEAN NOT NULL DEFAULT FALSE,
    retry_max_attempts INT NOT NULL DEFAULT 3,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_ar_hospital FOREIGN KEY (hospital_id) REFERENCES hospitals(id)
);
CREATE INDEX idx_ar_hospital_trigger ON automation_rules(hospital_id, trigger_event, enabled);

CREATE TABLE automation_executions (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    hospital_id BIGINT NOT NULL,
    rule_id BIGINT NOT NULL,
    trigger_event VARCHAR(80) NOT NULL,
    payload_json VARCHAR(2000) NOT NULL DEFAULT '{}',
    status VARCHAR(30) NOT NULL,
    attempts INT NOT NULL DEFAULT 1,
    last_error VARCHAR(500),
    executed_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_ae_hospital FOREIGN KEY (hospital_id) REFERENCES hospitals(id),
    CONSTRAINT fk_ae_rule FOREIGN KEY (rule_id) REFERENCES automation_rules(id)
);
CREATE INDEX idx_ae_hospital ON automation_executions(hospital_id, executed_at);

CREATE TABLE automation_failures (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    hospital_id BIGINT NOT NULL,
    execution_id BIGINT NOT NULL,
    error_message VARCHAR(500) NOT NULL,
    resolved BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_af_hospital FOREIGN KEY (hospital_id) REFERENCES hospitals(id),
    CONSTRAINT fk_af_exec FOREIGN KEY (execution_id) REFERENCES automation_executions(id)
);

CREATE TABLE notifications (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    hospital_id BIGINT NOT NULL,
    patient_id BIGINT,
    appointment_id BIGINT,
    channel VARCHAR(30) NOT NULL DEFAULT 'PUSH',
    title VARCHAR(200) NOT NULL,
    body VARCHAR(1000) NOT NULL,
    status VARCHAR(30) NOT NULL DEFAULT 'SENT',
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_notif_hospital FOREIGN KEY (hospital_id) REFERENCES hospitals(id)
);
CREATE INDEX idx_notif_hospital_patient ON notifications(hospital_id, patient_id);

INSERT INTO automation_rules (hospital_id, name, trigger_event, conditions_json, actions_json, responsible_agent, enabled, requires_human_approval) VALUES
(1, 'Appointment Confirmation Alert', 'APPOINTMENT_CREATED', '{}', '["SEND_CONFIRMATION_NOTIFICATION"]', 'NotificationAgent', TRUE, FALSE),
(1, 'Waiting List Slot Backfill', 'APPOINTMENT_SLOT_RELEASED', '{}', '["OFFER_SLOT_TO_WAITING_LIST"]', 'WaitingListAgent', TRUE, FALSE),
(1, '24h Appointment Reminder', 'APPOINTMENT_REMINDER_DUE', '{"hoursBefore":24}', '["SEND_REMINDER_NOTIFICATION"]', 'NotificationAgent', TRUE, FALSE),
(1, 'Doctor Leave Rescheduling', 'DOCTOR_LEAVE_CREATED', '{}', '["IDENTIFY_AFFECTED_AND_OFFER_ALTERNATIVES"]', 'AppointmentAgent', TRUE, TRUE),
(1, 'Digital Queue Turn Alert', 'QUEUE_POSITION_CHANGED', '{"maxAhead":2}', '["SEND_QUEUE_ALERT"]', 'QueueManagementAgent', TRUE, FALSE),
(1, 'Daily Closing Operational Report', 'DAILY_HOSPITAL_CLOSING', '{}', '["GENERATE_DAILY_SUMMARY"]', 'AnalyticsAgent', TRUE, FALSE);
