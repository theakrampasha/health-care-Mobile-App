INSERT INTO roles (name) VALUES
('ROLE_PATIENT'),
('ROLE_DOCTOR'),
('ROLE_RECEPTIONIST'),
('ROLE_HOSPITAL_ADMIN'),
('ROLE_SUPER_ADMIN');

INSERT INTO hospitals (code, name, city, phone, email) VALUES
('MC-BLR-01', 'MediConnect Super Specialty Hospital', 'Bengaluru', '+91 80 4000 1122', 'care@mediconnect-demo.local'),
('MC-BLR-02', 'MediConnect Heart & Ortho Clinic', 'Bengaluru', '+91 80 4000 3344', 'jayanagar@mediconnect-demo.local');

INSERT INTO hospital_branches (hospital_id, name, address, phone) VALUES
(1, 'Indiranagar Main Campus', '100 Feet Road, Indiranagar, Bengaluru 560038', '+91 80 4000 1122'),
(2, 'Jayanagar Branch', '4th Block, Jayanagar, Bengaluru 560011', '+91 80 4000 3344');

INSERT INTO departments (hospital_id, name, description) VALUES
(1, 'Cardiology', 'Heart and vascular care'),
(1, 'General Medicine', 'Internal medicine and primary care'),
(1, 'Orthopedics', 'Bone, joint, and spine care'),
(2, 'Pediatrics', 'Child and adolescent healthcare');

INSERT INTO doctors (hospital_id, branch_id, department_id, full_name, qualification, experience_years, consultation_fee, languages, bio, available_today) VALUES
(1, 1, 1, 'Dr. Ananya Rao', 'MBBS, MD, DM (Cardiology)', 14, 800.00, 'English,Kannada,Hindi', 'Senior Interventional Cardiologist.', TRUE),
(1, 1, 2, 'Dr. Vikram Mehta', 'MBBS, MD (Internal Medicine)', 11, 500.00, 'English,Hindi', 'Internal medicine and diabetes specialist.', TRUE),
(1, 1, 3, 'Dr. Karthik Shetty', 'MBBS, MS (Ortho)', 9, 700.00, 'English,Kannada', 'Orthopedic and sports injury surgeon.', TRUE),
(2, 2, 4, 'Dr. Priya Nair', 'MBBS, MD (Pediatrics)', 12, 600.00, 'English,Hindi,Kannada', 'Consultant pediatrician.', FALSE);

INSERT INTO appointment_slots (hospital_id, doctor_id, slot_date, start_time, end_time, status) VALUES
(1, 1, CURRENT_DATE, '10:30:00', '10:45:00', 'AVAILABLE'),
(1, 1, CURRENT_DATE, '11:00:00', '11:15:00', 'AVAILABLE'),
(1, 1, CURRENT_DATE, '16:00:00', '16:15:00', 'AVAILABLE'),
(1, 2, CURRENT_DATE, '11:15:00', '11:30:00', 'AVAILABLE'),
(1, 2, CURRENT_DATE, '15:30:00', '15:45:00', 'AVAILABLE'),
(1, 3, CURRENT_DATE, '14:30:00', '14:45:00', 'AVAILABLE');
