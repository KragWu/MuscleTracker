package fr.kragwu.muscletracker.architecture.fixtures.catalog.domain

import org.springframework.stereotype.Service

/** Fixture: a domain class that wrongly depends on Spring. Used only to prove the rule fails. */
@Service
class SpringDependentDomainClass
