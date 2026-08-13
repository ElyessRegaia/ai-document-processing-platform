package com.adwya.adwya_backend.dto;

import lombok.AllArgsConstructor;
import lombok.Getter;

@Getter
@AllArgsConstructor
public class ActivityItemDTO {
    private String actor;
    private String action;
    private String subject;
    private String time;
}
