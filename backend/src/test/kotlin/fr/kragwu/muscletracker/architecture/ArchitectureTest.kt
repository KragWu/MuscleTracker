package fr.kragwu.muscletracker.architecture

import com.tngtech.archunit.core.importer.ClassFileImporter
import com.tngtech.archunit.core.importer.ImportOption
import org.assertj.core.api.Assertions.assertThatThrownBy
import org.junit.jupiter.api.Test

class ArchitectureTest {
    private val productionClasses =
        ClassFileImporter()
            .withImportOption(ImportOption.DoNotIncludeTests())
            .importPackages(ROOT_PACKAGE)

    private val violatingFixtures =
        ClassFileImporter().importPackages("$ROOT_PACKAGE.architecture.fixtures")

    @Test
    fun `production domain does not depend on Spring nor on adapters`() {
        domainIsIndependent.check(productionClasses)
    }

    @Test
    fun `production use cases do not depend on adapters`() {
        applicationDoesNotKnowAdapters.check(productionClasses)
    }

    @Test
    fun `a domain class importing Spring or an adapter is rejected`() {
        assertThatThrownBy { domainIsIndependent.check(violatingFixtures) }
            .isInstanceOf(AssertionError::class.java)
            .hasMessageContaining("SpringDependentDomainClass")
            .hasMessageContaining("AdapterDependentDomainClass")
    }
}
