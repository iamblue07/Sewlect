package com.sewlect.architecture;

import com.tngtech.archunit.base.DescribedPredicate;
import com.tngtech.archunit.core.domain.JavaClass;
import com.tngtech.archunit.core.domain.JavaClasses;
import com.tngtech.archunit.core.domain.JavaCodeUnit;
import com.tngtech.archunit.core.domain.JavaField;
import com.tngtech.archunit.core.domain.JavaType;
import com.tngtech.archunit.core.importer.ImportOption;
import com.tngtech.archunit.junit.AnalyzeClasses;
import com.tngtech.archunit.junit.ArchTest;
import com.tngtech.archunit.lang.ArchCondition;
import com.tngtech.archunit.lang.ArchRule;
import com.tngtech.archunit.lang.ConditionEvents;
import com.tngtech.archunit.lang.SimpleConditionEvent;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.data.repository.Repository;
import org.springframework.stereotype.Service;
import org.springframework.validation.annotation.Validated;
import org.springframework.web.bind.annotation.RestController;

import java.util.Set;
import java.util.stream.Collectors;
import java.util.stream.Stream;

import static com.tngtech.archunit.core.domain.JavaClass.Predicates.resideInAPackage;
import static com.tngtech.archunit.lang.syntax.ArchRuleDefinition.classes;
import static com.tngtech.archunit.lang.syntax.ArchRuleDefinition.codeUnits;
import static com.tngtech.archunit.lang.syntax.ArchRuleDefinition.fields;
import static com.tngtech.archunit.lang.syntax.ArchRuleDefinition.noClasses;
import static com.tngtech.archunit.lang.syntax.ArchRuleDefinition.noFields;
import static com.tngtech.archunit.library.dependencies.SlicesRuleDefinition.slices;
import static org.assertj.core.api.Assertions.assertThat;

@AnalyzeClasses(packages = "com.sewlect", importOptions = ImportOption.DoNotIncludeTests.class)
class ArchitectureTest {

    private static final String ROOT = "com.sewlect.";
    private static final String SHARED = "common";

    @ArchTest
    static void theProductionClassesAreImported(JavaClasses imported) {
        assertThat(imported.size()).isGreaterThan(500);
        assertThat(features(imported)).contains("catalog", "identity", "outfit", "tryon");
    }

    @ArchTest
    static final ArchRule controllersNeverUseRepositories = noClasses()
            .that().resideInAPackage("..controller..")
            .should().dependOnClassesThat().resideInAPackage("com.sewlect..repository..");

    @ArchTest
    static final ArchRule repositoriesAreUsedOnlyByServicesPipelinesAndSupport = classes()
            .that().resideInAPackage("com.sewlect..repository..")
            .should().onlyHaveDependentClassesThat()
            .resideInAnyPackage("..repository..", "..service..", "..pipeline..", "..support..");

    @ArchTest
    static void noFeatureUsesAnotherFeaturesRepository(JavaClasses imported) {
        features(imported).forEach(feature -> noClasses()
                .that().resideOutsideOfPackage(ROOT + feature + "..")
                .should().dependOnClassesThat().resideInAPackage(ROOT + feature + "..repository..")
                .check(imported));
    }

    @ArchTest
    static void commonUsesNoFeature(JavaClasses imported) {
        noClasses()
                .that().resideInAPackage(ROOT + SHARED + "..")
                .should().dependOnClassesThat().resideInAnyPackage(features(imported).stream()
                        .map(feature -> ROOT + feature + "..")
                        .toArray(String[]::new))
                .check(imported);
    }

    @ArchTest
    static final ArchRule featuresHaveNoCycles = slices()
            .matching("com.sewlect.(*)..")
            .should().beFreeOfCycles()
            .ignoreDependency(resideInAPackage(ROOT + SHARED + ".."), DescribedPredicate.alwaysTrue())
            .ignoreDependency(DescribedPredicate.alwaysTrue(), resideInAPackage(ROOT + SHARED + ".."));

    @ArchTest
    static final ArchRule controllerFieldsAreNoEntities = fields()
            .that().areDeclaredInClassesThat().resideInAPackage("..controller..")
            .should(new ArchCondition<JavaField>("not be of an entity type") {
                @Override
                public void check(JavaField field, ConditionEvents events) {
                    reportEntities(field.getDescription(), Stream.of(field.getType()), events);
                }
            });

    @ArchTest
    static final ArchRule controllerSignaturesUseNoEntities = codeUnits()
            .that().areDeclaredInClassesThat().resideInAPackage("..controller..")
            .should(new ArchCondition<JavaCodeUnit>("neither take nor return an entity type") {
                @Override
                public void check(JavaCodeUnit unit, ConditionEvents events) {
                    reportEntities(unit.getDescription(),
                            Stream.concat(Stream.of(unit.getReturnType()), unit.getParameterTypes().stream()), events);
                }
            });

    @ArchTest
    static final ArchRule restControllersResideInController = classes()
            .that().areAnnotatedWith(RestController.class)
            .should().resideInAPackage("..controller..");

    @ArchTest
    static final ArchRule servicesResideInServiceOrEngine = classes()
            .that().areAnnotatedWith(Service.class)
            .should().resideInAnyPackage("..service..", "..engine..");

    @ArchTest
    static final ArchRule settingsAreValidatedRecordsInProperties = classes()
            .that().areAnnotatedWith(ConfigurationProperties.class)
            .should().resideInAPackage("..properties..")
            .andShould().beRecords()
            .andShould().beAnnotatedWith(Validated.class);

    @ArchTest
    static final ArchRule repositoryInterfacesResideInRepository = classes()
            .that().areAssignableTo(Repository.class)
            .should().resideInAPackage("..repository..");

    @ArchTest
    static final ArchRule noValueInjection = noClasses()
            .should().dependOnClassesThat().areAssignableTo(Value.class);

    @ArchTest
    static final ArchRule noFieldInjection = noFields()
            .should().beAnnotatedWith(Autowired.class);

    @ArchTest
    static final ArchRule oneHttpClientStack = noClasses()
            .should().dependOnClassesThat().haveNameMatching("java\\.net\\.http\\.HttpClient(\\$.*)?")
            .because("outbound calls go through RestClient");

    private static Set<String> features(JavaClasses imported) {
        return imported.stream()
                .map(JavaClass::getPackageName)
                .filter(name -> name.startsWith(ROOT))
                .map(name -> name.substring(ROOT.length()).split("\\.")[0])
                .filter(name -> !name.equals(SHARED))
                .collect(Collectors.toSet());
    }

    private static void reportEntities(String owner, Stream<JavaType> types, ConditionEvents events) {
        types.flatMap(type -> type.getAllInvolvedRawTypes().stream())
                .filter(type -> type.getPackageName().startsWith(ROOT) && type.getPackageName().contains(".entity"))
                .forEach(type -> events.add(SimpleConditionEvent.violated(owner,
                        owner + " uses the entity " + type.getName())));
    }
}
