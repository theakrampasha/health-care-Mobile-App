package com.akram.mediconnect;

import com.akram.mediconnect.entity.Appointment;
import com.akram.mediconnect.entity.AppointmentSlot;
import com.akram.mediconnect.entity.Patient;
import com.akram.mediconnect.repository.AppointmentSlotRepository;
import com.akram.mediconnect.repository.PatientRepository;
import com.akram.mediconnect.service.AppointmentService;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.context.ActiveProfiles;

import static org.junit.jupiter.api.Assertions.*;

@SpringBootTest
@ActiveProfiles("test")
class AppointmentServiceTest {

    @Autowired
    private AppointmentService appointmentService;

    @Autowired
    private PatientRepository patientRepository;

    @Autowired
    private AppointmentSlotRepository slotRepository;

    @Test
    void bookingPreventsDoubleBookingAndCancelReleasesSlot() {
        Patient p1 = new Patient();
        p1.setHospitalId(1L);
        p1.setFullName("Test Patient One");
        p1.setPhone("+919000000001");
        p1 = patientRepository.save(p1);

        Patient p2 = new Patient();
        p2.setHospitalId(1L);
        p2.setFullName("Test Patient Two");
        p2.setPhone("+919000000002");
        p2 = patientRepository.save(p2);

        Appointment booked = appointmentService.bookAppointment(
                1L, 1L, p1.getId(), 1L, 1L, "AI_CHAT", "idem-1", "Test booking");
        assertNotNull(booked.getBookingCode());
        assertEquals("CONFIRMED", booked.getStatus());

        // Idempotent retry returns same appointment
        Appointment retry = appointmentService.bookAppointment(
                1L, 1L, p1.getId(), 1L, 1L, "AI_CHAT", "idem-1", "Test booking");
        assertEquals(booked.getId(), retry.getId());

        // Second patient attempting same slot must fail
        final Long p2Id = p2.getId();
        assertThrows(IllegalStateException.class, () ->
                appointmentService.bookAppointment(
                        1L, 2L, p2Id, 1L, 1L, "MANUAL", "idem-2", "Duplicate"));

        // Cancel releases slot
        Appointment cancelled = appointmentService.cancelAppointment(1L, 1L, booked.getId());
        assertEquals("CANCELLED", cancelled.getStatus());

        AppointmentSlot released = slotRepository.findById(1L).orElseThrow();
        assertEquals("AVAILABLE", released.getStatus());
    }
}
