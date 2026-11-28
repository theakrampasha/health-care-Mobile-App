package com.akram.mediconnect;

import com.akram.mediconnect.entity.Appointment;
import com.akram.mediconnect.entity.Patient;
import com.akram.mediconnect.entity.WaitingListEntry;
import com.akram.mediconnect.repository.AutomationExecutionRepository;
import com.akram.mediconnect.repository.NotificationRepository;
import com.akram.mediconnect.repository.PatientRepository;
import com.akram.mediconnect.repository.WaitingListRepository;
import com.akram.mediconnect.service.AppointmentService;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.context.ActiveProfiles;

import java.time.LocalDate;

import static org.junit.jupiter.api.Assertions.*;

@SpringBootTest
@ActiveProfiles("test")
class AutomationEngineTest {

    @Autowired
    private AppointmentService appointmentService;

    @Autowired
    private PatientRepository patientRepository;

    @Autowired
    private WaitingListRepository waitingListRepository;

    @Autowired
    private AutomationExecutionRepository executionRepository;

    @Autowired
    private NotificationRepository notificationRepository;

    @Test
    void bookingAndCancellationTriggerAutomationAndWaitingListOffer() {
        Patient p1 = new Patient();
        p1.setHospitalId(1L);
        p1.setFullName("Auto Patient 1");
        p1.setPhone("+919111111101");
        p1 = patientRepository.save(p1);

        Patient p2 = new Patient();
        p2.setHospitalId(1L);
        p2.setFullName("Auto Patient 2");
        p2.setPhone("+919111111102");
        p2 = patientRepository.save(p2);

        WaitingListEntry wl = new WaitingListEntry();
        wl.setHospitalId(1L);
        wl.setPatientId(p2.getId());
        wl.setDoctorId(1L);
        wl.setPreferredDate(LocalDate.now());
        wl = waitingListRepository.save(wl);

        Appointment booked = appointmentService.bookAppointment(
                1L, 1L, p1.getId(), 1L, 2L, "MANUAL", "auto-idem-1", "Check automation");

        assertFalse(notificationRepository
                .findByHospitalIdAndPatientIdOrderByCreatedAtDesc(1L, p1.getId()).isEmpty());

        appointmentService.cancelAppointment(1L, 1L, booked.getId());

        WaitingListEntry updatedWl = waitingListRepository.findById(wl.getId()).orElseThrow();
        assertEquals("OFFERED", updatedWl.getStatus());
        assertFalse(notificationRepository
                .findByHospitalIdAndPatientIdOrderByCreatedAtDesc(1L, p2.getId()).isEmpty());
        assertTrue(executionRepository.findByHospitalIdOrderByExecutedAtDesc(1L).size() >= 2);
    }
}
