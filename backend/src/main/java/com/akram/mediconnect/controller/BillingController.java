package com.akram.mediconnect.controller;

import com.akram.mediconnect.entity.Invoice;
import com.akram.mediconnect.entity.Payment;
import com.akram.mediconnect.repository.InvoiceRepository;
import com.akram.mediconnect.repository.PaymentRepository;
import com.akram.mediconnect.security.UserPrincipal;
import jakarta.validation.Valid;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.bind.annotation.*;

import javax.crypto.Mac;
import javax.crypto.spec.SecretKeySpec;
import java.math.BigDecimal;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.time.Instant;
import java.util.HexFormat;
import java.util.UUID;

@RestController
@RequestMapping("/api/v1/billing")
public class BillingController {

    private final InvoiceRepository invoiceRepository;
    private final PaymentRepository paymentRepository;
    private final String razorpayWebhookSecret;

    public BillingController(
            InvoiceRepository invoiceRepository,
            PaymentRepository paymentRepository,
            @Value("${app.razorpay.webhook-secret:dev-razorpay-secret}") String razorpayWebhookSecret) {
        this.invoiceRepository = invoiceRepository;
        this.paymentRepository = paymentRepository;
        this.razorpayWebhookSecret = razorpayWebhookSecret;
    }

    public record CreateInvoiceRequest(
            @NotNull Long appointmentId,
            @NotNull Long patientId,
            @NotNull BigDecimal amount
    ) {}

    public record OfflinePaymentRequest(
            @NotNull Long invoiceId,
            @NotBlank String method
    ) {}

    public record RazorpayVerifyRequest(
            @NotNull Long hospitalId,
            @NotNull Long invoiceId,
            @NotBlank String orderId,
            @NotBlank String paymentId,
            @NotBlank String signature
    ) {}

    @PostMapping("/invoices")
    public Invoice createInvoice(
            @AuthenticationPrincipal UserPrincipal principal,
            @Valid @RequestBody CreateInvoiceRequest req) {
        Invoice inv = new Invoice();
        inv.setInvoiceNumber("INV-" + UUID.randomUUID().toString().substring(0, 8).toUpperCase());
        inv.setHospitalId(principal.getHospitalId());
        inv.setAppointmentId(req.appointmentId());
        inv.setPatientId(req.patientId());
        inv.setAmount(req.amount());
        return invoiceRepository.save(inv);
    }

    @PostMapping("/payments/offline")
    @Transactional
    public Payment recordOfflinePayment(
            @AuthenticationPrincipal UserPrincipal principal,
            @Valid @RequestBody OfflinePaymentRequest req) {
        Invoice inv = invoiceRepository.findByIdAndHospitalId(req.invoiceId(), principal.getHospitalId())
                .orElseThrow(() -> new IllegalArgumentException("Invoice not found"));
        inv.setStatus("PAID");
        invoiceRepository.save(inv);

        Payment p = new Payment();
        p.setHospitalId(principal.getHospitalId());
        p.setInvoiceId(inv.getId());
        p.setProvider(req.method().toUpperCase());
        p.setAmount(inv.getAmount());
        p.setStatus("VERIFIED");
        p.setVerifiedAt(Instant.now());
        return paymentRepository.save(p);
    }

    @PostMapping("/payments/verify-razorpay")
    @Transactional
    public Payment verifyRazorpaySignature(@Valid @RequestBody RazorpayVerifyRequest req) throws Exception {
        String payload = req.orderId() + "|" + req.paymentId();
        Mac mac = Mac.getInstance("HmacSHA256");
        mac.init(new SecretKeySpec(razorpayWebhookSecret.getBytes(StandardCharsets.UTF_8), "HmacSHA256"));
        String expected = HexFormat.of().formatHex(mac.doFinal(payload.getBytes(StandardCharsets.UTF_8)));

        if (!MessageDigest.isEqual(
                expected.getBytes(StandardCharsets.UTF_8),
                req.signature().getBytes(StandardCharsets.UTF_8))) {
            throw new IllegalArgumentException("Invalid Razorpay payment signature");
        }

        Invoice inv = invoiceRepository.findByIdAndHospitalId(req.invoiceId(), req.hospitalId())
                .orElseThrow(() -> new IllegalArgumentException("Invoice not found"));
        inv.setStatus("PAID");
        invoiceRepository.save(inv);

        Payment p = new Payment();
        p.setHospitalId(req.hospitalId());
        p.setInvoiceId(inv.getId());
        p.setProvider("RAZORPAY");
        p.setExternalPaymentId(req.paymentId());
        p.setAmount(inv.getAmount());
        p.setStatus("VERIFIED");
        p.setVerifiedAt(Instant.now());
        return paymentRepository.save(p);
    }
}
