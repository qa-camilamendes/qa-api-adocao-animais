package br.unipar.backend.apiadocaoanimais.repository;

import br.unipar.backend.apiadocaoanimais.model.Animal;
import jakarta.persistence.criteria.Predicate;
import org.hibernate.query.criteria.HibernateCriteriaBuilder;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;

import java.util.ArrayList;
import java.util.List;

public interface AnimalRepository extends JpaRepository<Animal, Long>, JpaSpecificationExecutor<Animal> {

    default List<Animal> filtrar(String especie, String porte, Boolean adotado) {
        return findAll((root, query, builder) -> {
            // Hibernate's value expression binds the text while keeping LOWER on the database.
            HibernateCriteriaBuilder criteria = (HibernateCriteriaBuilder) builder;
            List<Predicate> filtros = new ArrayList<>(3);
            if (especie != null) {
                filtros.add(criteria.equal(criteria.lower(root.get("especie")),
                        criteria.lower(criteria.value(especie))));
            }
            if (porte != null) {
                filtros.add(criteria.equal(criteria.lower(root.get("porte")),
                        criteria.lower(criteria.value(porte))));
            }
            if (adotado != null) {
                filtros.add(criteria.equal(root.get("adotado"), adotado));
            }
            return criteria.and(filtros.toArray(Predicate[]::new));
        });
    }
}
