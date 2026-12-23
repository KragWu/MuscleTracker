package fr.kragwu.muscletracker.architecture

import com.tngtech.archunit.lang.ArchRule
import com.tngtech.archunit.lang.syntax.ArchRuleDefinition.noClasses

const val ROOT_PACKAGE = "fr.kragwu.muscletracker"

/** The domain knows neither the framework nor the adapters (ADR-0005). */
val domainIsIndependent: ArchRule =
    noClasses()
        .that()
        .resideInAPackage("..domain..")
        .should()
        .dependOnClassesThat()
        .resideInAnyPackage("org.springframework..", "..adapter..")
        .allowEmptyShould(true)

/** Use cases depend on the domain and on ports, never on adapters (ADR-0005). */
val applicationDoesNotKnowAdapters: ArchRule =
    noClasses()
        .that()
        .resideInAPackage("..application..")
        .should()
        .dependOnClassesThat()
        .resideInAPackage("..adapter..")
        .allowEmptyShould(true)
