package com.adwya.adwya_backend.dto;

import lombok.AllArgsConstructor;
import lombok.Getter;

import java.util.List;

@Getter
@AllArgsConstructor
public class SeriesDTO {
    private List<Integer> uploads;
    private List<Integer> ocr;
}
