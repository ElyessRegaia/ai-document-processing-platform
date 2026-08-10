package com.adwya.adwya_backend.service;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.mail.SimpleMailMessage;
import org.springframework.mail.javamail.JavaMailSender;
import org.springframework.stereotype.Service;

@Service
public class EmailService {

    private final JavaMailSender mailSender;

    @Value("${spring.mail.username}")
    private String fromAddress;

    public EmailService(JavaMailSender mailSender) {
        this.mailSender = mailSender;
    }

    public void sendPasswordResetEmail(String toEmail, String resetLink) {
        SimpleMailMessage message = new SimpleMailMessage();
        message.setFrom(fromAddress);
        message.setTo(toEmail);
        message.setSubject("ADWYA - Réinitialisation de votre mot de passe");
        message.setText(
                "Bonjour,\n\n" +
                "Vous avez demandé la réinitialisation de votre mot de passe.\n" +
                "Cliquez sur le lien suivant (valable 30 minutes) :\n\n" +
                resetLink + "\n\n" +
                "Si vous n'êtes pas à l'origine de cette demande, ignorez cet e-mail.\n\n" +
                "L'équipe ADWYA"
        );
        mailSender.send(message);
    }
}
