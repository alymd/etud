package com.financeapp.repository;

import com.financeapp.entity.VerificationCode;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;

public interface VerificationCodeRepository extends JpaRepository<VerificationCode, Long> {

    Optional<VerificationCode> findFirstByEmailAndVerifiedFalseOrderByIdDesc(String email);

    List<VerificationCode> findAllByEmail(String email);
}