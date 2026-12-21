package com.pmsp.backend.organization.company;

public record CompanyResponse(Long id, String name, String legalName, String status) {

    public static CompanyResponse from(Company company) {
        return new CompanyResponse(
                company.getId(),
                company.getName(),
                company.getLegalName(),
                company.getStatus());
    }
}