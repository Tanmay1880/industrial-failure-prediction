package com.pmsp.backend.organization.company;

import java.util.List;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class CompanyService {

    private final CompanyRepository companies;

    public CompanyService(CompanyRepository companies) {
        this.companies = companies;
    }

    @Transactional(readOnly = true)
    public List<CompanyResponse> findAll() {
        return companies.findAll().stream()
                .map(CompanyResponse::from)
                .toList();
    }
}
