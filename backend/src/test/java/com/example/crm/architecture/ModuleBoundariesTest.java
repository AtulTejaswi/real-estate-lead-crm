package com.example.crm.architecture;

import static com.tngtech.archunit.lang.syntax.ArchRuleDefinition.noClasses;

import com.tngtech.archunit.core.domain.JavaClasses;
import com.tngtech.archunit.core.importer.ImportOption;
import com.tngtech.archunit.junit.AnalyzeClasses;
import com.tngtech.archunit.junit.ArchTest;
import java.util.Arrays;

/**
 * Architecture gate (plan section 9, 2): modular monolith boundaries. The shared kernel must not
 * depend on business modules, and business modules must not depend on each other directly (use a
 * module's published API package when integration is added in later phases).
 */
@AnalyzeClasses(packages = "com.example.crm", importOptions = ImportOption.DoNotIncludeTests.class)
class ModuleBoundariesTest {

    private static final String[] MODULES = {
        "identity", "tenant", "lead", "pipeline", "task", "visit", "property", "report", "audit", "file", "notification"
    };

    @ArchTest
    static final com.tngtech.archunit.lang.ArchRule shared_kernel_does_not_depend_on_modules = noClasses()
            .that()
            .resideInAPackage("com.example.crm.shared..")
            .should()
            .dependOnClassesThat()
            .resideInAnyPackage(modulePackages(null));

    @ArchTest
    static void business_modules_do_not_depend_on_each_other(JavaClasses classes) {
        for (String module : MODULES) {
            noClasses()
                    .that()
                    .resideInAPackage("com.example.crm." + module + "..")
                    .should()
                    .dependOnClassesThat()
                    .resideInAnyPackage(modulePackages(module))
                    .check(classes);
        }
    }

    private static String[] modulePackages(String except) {
        return Arrays.stream(MODULES)
                .filter(module -> !module.equals(except))
                .map(module -> "com.example.crm." + module + "..")
                .toArray(String[]::new);
    }
}
