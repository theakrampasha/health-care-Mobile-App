package com.akram.mediconnect.controller;

import com.akram.mediconnect.entity.Department;
import com.akram.mediconnect.entity.Hospital;
import com.akram.mediconnect.repository.DepartmentRepository;
import com.akram.mediconnect.repository.HospitalRepository;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/v1/hospitals")
public class HospitalController {

    private final HospitalRepository hospitalRepository;
    private final DepartmentRepository departmentRepository;

    public HospitalController(
            HospitalRepository hospitalRepository,
            DepartmentRepository departmentRepository) {
        this.hospitalRepository = hospitalRepository;
        this.departmentRepository = departmentRepository;
    }

    @GetMapping
    public List<Hospital> listHospitals() {
        return hospitalRepository.findByActiveTrue();
    }

    @GetMapping("/{hospitalId}/departments")
    public List<Department> listDepartments(@PathVariable Long hospitalId) {
        return departmentRepository.findByHospitalIdAndActiveTrue(hospitalId);
    }
}
