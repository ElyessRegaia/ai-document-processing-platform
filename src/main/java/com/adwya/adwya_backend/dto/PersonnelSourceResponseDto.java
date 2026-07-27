package com.adwya.adwya_backend.dto;

import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.util.ArrayList;
import java.util.List;

@Getter
@Setter
@NoArgsConstructor
public class PersonnelSourceResponseDto {

    private int count;
    private List<EmployeSourceDto> employees = new ArrayList<>();
}
