package vn.dktn.vts.service;

import java.util.List;
import java.util.stream.Collectors;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import vn.dktn.vts.dto.taxicompany.TaxiCompanyRequest;
import vn.dktn.vts.dto.taxicompany.TaxiCompanyResponse;
import vn.dktn.vts.entity.TaxiCompany;
import vn.dktn.vts.exception.CustomException;
import vn.dktn.vts.exception.ErrorCode;
import vn.dktn.vts.exception.ResourceNotFoundException;
import vn.dktn.vts.repository.TaxiCompanyRepository;

@Service
public class TaxiCompanyService {

    private final TaxiCompanyRepository taxiCompanyRepository;

    @Autowired
    public TaxiCompanyService(TaxiCompanyRepository taxiCompanyRepository) {
        this.taxiCompanyRepository = taxiCompanyRepository;
    }

    public List<TaxiCompanyResponse> getAllTaxiCompanies() {
        return taxiCompanyRepository.findAll().stream()
                .map(this::convertToResponse)
                .collect(Collectors.toList());
    }

    public List<TaxiCompanyResponse> searchTaxiCompanies(String name, Integer minFleetSize, Integer maxFleetSize) {
        return taxiCompanyRepository.findByFilters(name, minFleetSize, maxFleetSize).stream()
                .map(this::convertToResponse)
                .collect(Collectors.toList());
    }

    public TaxiCompanyResponse getTaxiCompanyById(Long id) {
        TaxiCompany taxiCompany = findTaxiCompanyById(id);
        return convertToResponse(taxiCompany);
    }

    public TaxiCompanyResponse createTaxiCompany(TaxiCompanyRequest request) {
        // Check if company with the same name already exists
        if (taxiCompanyRepository.existsByName(request.getName())) {
            throw new CustomException(ErrorCode.TAXI_COMPANY_NAME_EXIST);
        }

        TaxiCompany taxiCompany = TaxiCompany.builder()
                .name(request.getName())
                .fleetSize(request.getFleetSize())
                .hotline(request.getHotline())
                .build();

        TaxiCompany savedCompany = taxiCompanyRepository.save(taxiCompany);
        return convertToResponse(savedCompany);
    }

    public TaxiCompanyResponse updateTaxiCompany(Long id, TaxiCompanyRequest request) {
        TaxiCompany existingCompany = findTaxiCompanyById(id);

        // Update company details
        existingCompany.setName(request.getName());
        existingCompany.setFleetSize(request.getFleetSize());
        existingCompany.setHotline(request.getHotline());

        TaxiCompany updatedCompany = taxiCompanyRepository.save(existingCompany);
        return convertToResponse(updatedCompany);
    }

    public void deleteTaxiCompany(Long id) {
        if (!taxiCompanyRepository.existsById(id)) {
            throw new ResourceNotFoundException("Taxi company not found with id: " + id);
        }
        taxiCompanyRepository.deleteById(id);
    }

    private TaxiCompany findTaxiCompanyById(Long id) {
        return taxiCompanyRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Taxi company not found with id: " + id));
    }

    private TaxiCompanyResponse convertToResponse(TaxiCompany taxiCompany) {
        return TaxiCompanyResponse.builder()
                .id(taxiCompany.getId())
                .name(taxiCompany.getName())
                .fleetSize(taxiCompany.getFleetSize())
                .hotline(taxiCompany.getHotline())
                .build();
    }
}
