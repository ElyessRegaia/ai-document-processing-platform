package com.adwya.adwya_backend;

import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;

public class HashGenerator {
    public static void main(String[] args) {
        String rawPassword = "s.admin";
        String hash = new BCryptPasswordEncoder().encode(rawPassword);
        System.out.println("HASH GENERE : " + hash);
    }
}