package com.financeapp.service;

import com.financeapp.entity.VerificationCode;
import com.financeapp.repository.VerificationCodeRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

import java.security.SecureRandom;
import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;

@Service
public class OtpService {

    @Autowired
    private VerificationCodeRepository verificationCodeRepository;

    @Autowired
    private EmailService emailService;

    @Value("${app.otp.expiration-minutes:5}")
    private long otpExpirationMinutes;

    private static final SecureRandom RANDOM = new SecureRandom();

    public void generateAndSendOtp(String email, String nom) {
        // Invalider/supprimer les anciens codes non vérifiés pour cet email
        List<VerificationCode> anciens = verificationCodeRepository.findAllByEmail(email);
        verificationCodeRepository.deleteAll(anciens);

        String otp = generateSixDigitOtp();

        VerificationCode code = new VerificationCode();
        code.setEmail(email);
        code.setOtp(otp);
        code.setExpirationTime(LocalDateTime.now().plusMinutes(otpExpirationMinutes));
        code.setVerified(false);
        verificationCodeRepository.save(code);

        emailService.sendOtpEmail(email, nom, otp);
    }

    private String generateSixDigitOtp() {
        int number = RANDOM.nextInt(1_000_000); // 0 à 999999
        return String.format("%06d", number);
    }

    public enum OtpResult {
        VALID,
        INVALID,
        EXPIRED,
        NOT_FOUND
    }

    public OtpResult verifyOtp(String email, String otp) {
        Optional<VerificationCode> optionalCode =
                verificationCodeRepository.findFirstByEmailAndVerifiedFalseOrderByIdDesc(email);

        if (optionalCode.isEmpty()) {
            return OtpResult.NOT_FOUND;
        }

        VerificationCode code = optionalCode.get();

        if (code.getExpirationTime().isBefore(LocalDateTime.now())) {
            return OtpResult.EXPIRED;
        }

        if (!code.getOtp().equals(otp)) {
            return OtpResult.INVALID;
        }

        code.setVerified(true);
        verificationCodeRepository.save(code);

        return OtpResult.VALID;
    }
}