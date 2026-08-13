package com.adwya.adwya_backend.dto;

import lombok.AllArgsConstructor;
import lombok.Getter;

import java.util.List;

@Getter
@AllArgsConstructor
public class MonthlyDocumentsDTO {
    private List<Integer> documents;
}
