package vn.dktn.vts.repository;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;
import vn.dktn.vts.entity.TaxiCompany;

import java.util.List;

@Repository
public interface TaxiCompanyRepository extends JpaRepository<TaxiCompany, Long> {
    boolean existsByName(String name);

    @Query("SELECT t FROM TaxiCompany t WHERE " +
           "(:name IS NULL OR LOWER(t.name) LIKE LOWER(CONCAT('%', :name, '%'))) AND " +
           "(:minFleetSize IS NULL OR t.fleetSize >= :minFleetSize) AND " +
           "(:maxFleetSize IS NULL OR t.fleetSize <= :maxFleetSize)")
    List<TaxiCompany> findByFilters(
            @Param("name") String name,
            @Param("minFleetSize") Integer minFleetSize,
            @Param("maxFleetSize") Integer maxFleetSize);
}
