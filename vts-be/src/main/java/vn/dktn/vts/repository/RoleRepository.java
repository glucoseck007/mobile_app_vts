package vn.dktn.vts.repository;

import java.util.Optional;

import org.springframework.data.jpa.repository.JpaRepository;

import vn.dktn.vts.entity.Role;

public interface RoleRepository extends JpaRepository<Role, Long> {

    Optional<Role> findByName(Role.RoleName name);

}
