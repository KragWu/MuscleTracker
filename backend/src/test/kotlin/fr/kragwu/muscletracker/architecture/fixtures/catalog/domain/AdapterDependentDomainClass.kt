package fr.kragwu.muscletracker.architecture.fixtures.catalog.domain

import fr.kragwu.muscletracker.architecture.fixtures.catalog.adapter.SomeAdapter

/** Fixture: a domain class that wrongly depends on an adapter. Used only to prove the rule fails. */
class AdapterDependentDomainClass(
    val adapter: SomeAdapter,
)
