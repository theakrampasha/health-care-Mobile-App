package com.akram.mediconnect;

import com.akram.mediconnect.controller.BillingController;
import com.akram.mediconnect.entity.Appointment;
import com.akram.mediconnect.entity.Invoice;
import com.akram.mediconnect.entity.Patient;
import com.akram.mediconnect.entity.Payment;
import com.akram.mediconnect.repository.InvoiceRepository;
import com.akram.mediconnect.repository.PatientRepository;
import com.akram.mediconnect.service.AppointmentService;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.context.ActiveProfiles;

import javax.crypto.Mac;
import javax.crypto.spec.SecretKeySpec;
import java.math.BigDecimal;
import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.HexFormat;
import java.util.List;
import java.util.concurrent.*;

import static org.junit.jupiter.api.Assertions.*;

@SpringBootTest
@ActiveProfiles("test")
class SecurityAndIsolationTest {

    @Autowired
    private AppointmentService appointmentService;

    @Autowired
    private PatientRepository patientRepository;

    @Autowired
    private InvoiceRepository invoiceRepository;

    @Autowired
    private BillingController billingController;

    @Test
    void crossHospitalIsolationBlocksForeignCancellation() {
        Patient p = new Patient();
        p.setHospitalId(1L);
        p.setFullName("Tenant 1 Patient");
        p.setPhone("+919222222201");
        p = patientRepository.save(p);

        Appointment booked = appointmentService.bookAppointment(
                1L, 1L, p.getId(), 1L, 3L, "MANUAL", "iso-1", "Tenant 1");

        // Hospital 2 actor must not be able to access or cancel Hospital 1 appointment
        assertThrows(IllegalArgumentException.class, () ->
                appointmentService.cancelAppointment(2L, 99L, booked.getId()));
    }

    @Test
    void concurrentBookingAllowsOnlySingleWinner() throws Exception {
        Patient p = new Patient();
        p.setHospitalId(1L);
        p.setFullName("Concurrency Patient");
        p.setPhone("+919222222202");
        final Long patientId = patientRepository.save(p).getId();

        int threads = 5;
        ExecutorService pool = Executors.newFixedThreadPool(threads);
        CountDownLatch startGate = new CountDownLatch(1);
        List<Future<Boolean>> results = new ArrayList<>();

        for (int i = 0; i < threads; i++) {
            final String key = "race-" + i;
            results.add(pool.submit(() -> {
                startGate.await();
                try {
                    appointmentService.bookAppointment(
                            1L, 1L, patientId, 2L, 4L, "MANUAL", key, "Race test");
                    return true;
                } catch (Exception e) {
                    return false;
                }
            }));
        }
        startGate.countDown();

        int successCount = 0;
        for (Future<Boolean> f : results) {
            if (f.get(10, TimeUnit.SECONDS)) successCount++;
        }
        pool.shutdown();
        assertEquals(1, successCount, "Exactly one concurrent thread should win the slot");
    }

    @Test
    void razorpaySignatureVerificationRejectsTamperedAndAcceptsValid() throws Exception {
        Invoice inv = new Invoice();
        inv.setInvoiceNumber("INV-TEST-001");
        inv.setHospitalId(1L);
        inv.setAppointmentId(1L);
        inv.setPatientId(1L);
        inv.setAmount(new BigDecimal("800.00"));
        inv = invoiceRepository.save(inv);

        final Long invId = inv.getId();
        assertThrows(IllegalArgumentException.class, () ->
                billingController.verifyRazorpaySignature(
                        new BillingController.RazorpayVerifyRequest(1L, invId, "order_1", "pay_1", "bad_sig")));

        Mac mac = Mac.getInstance("HmacSHA256");
        mac.init(new SecretKeySpec("dev-razorpay-secret".getBytes(StandardCharsets.UTF_8), "HmacSHA256"));
        String validSig = HexFormat.of().formatHex(
                mac.doFinal("order_1|pay_1".getBytes(StandardCharsets.UTF_8)));

        Payment verified = billingController.verifyRazorpaySignature(
                new BillingController.RazorpayVerifyRequest(1L, invId, "order_1", "pay_1", validSig));
        assertEquals("VERIFIED", verified.getStatus());
    }
}
