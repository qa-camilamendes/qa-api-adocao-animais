package br.unipar.backend.apiadocaoanimais;

import java.nio.file.Files;
import java.nio.file.Path;
import java.sql.DriverManager;
import org.springframework.boot.EnvironmentPostProcessor;
import org.springframework.boot.SpringApplication;
import org.springframework.core.Ordered;
import org.springframework.core.env.ConfigurableEnvironment;

/** Runs in the test classpath before Spring creates its context or datasource. */
public final class QaDatasourceGuard implements EnvironmentPostProcessor, Ordered {
    @Override
    public int getOrder() {
        return Ordered.LOWEST_PRECEDENCE;
    }

    @Override
    public void postProcessEnvironment(ConfigurableEnvironment environment, SpringApplication application) {
        String run = System.getenv("ADO_QA_RUN");
        String url = System.getenv("SPRING_DATASOURCE_URL");
        String user = System.getenv("SPRING_DATASOURCE_USERNAME");
        String password = System.getenv("SPRING_DATASOURCE_PASSWORD");
        String config = System.getenv("SPRING_CONFIG_LOCATION");
        if (run == null || !run.matches("[0-9a-f]{10}") || url == null || user == null
                || password == null || !password.matches("[0-9a-f]{64}") || config == null) {
            throw rejected("execution metadata");
        }
        String database = "qa_ado_red_" + run;
        if (!user.equals(database)
                || !url.matches("jdbc:postgresql://127\\.0\\.0\\.1:[1-9][0-9]{0,4}/" + database)) {
            throw rejected("synthetic endpoint");
        }
        require(config, environment, "spring.config.location", "effective config location");
        require(url, environment, "spring.datasource.url", "effective datasource url");
        require(user, environment, "spring.datasource.username", "effective datasource user");
        require(password, environment, "spring.datasource.password", "effective datasource password");
        if (!environment.matchesProfiles("qa")) {
            throw rejected("effective profile");
        }
        require("127.0.0.1", environment, "server.address", "effective server address");
        require("create-drop", environment, "spring.jpa.hibernate.ddl-auto", "effective schema mode");
        require("never", environment, "spring.sql.init.mode", "effective sql init mode");
        try {
            Path path = Path.of(java.net.URI.create(config));
            if (!Files.isRegularFile(path) || !path.getFileName().toString().equals("qa-only.properties")
                    || !path.getParent().getFileName().toString().equals("qa-ado-auto-" + run)) {
                throw rejected("configuration file identity");
            }
            try (var connection = DriverManager.getConnection(url + "?connectTimeout=3&socketTimeout=3", user, password);
                 var statement = connection.createStatement();
                 var row = statement.executeQuery("""
                         select current_database(), current_user, current_schema(),
                                current_setting('server_version_num'), current_setting('server_encoding'),
                                shobj_description(oid, 'pg_database')
                         from pg_database where datname = current_database()
                         """)) {
                if (!row.next() || !database.equals(row.getString(1)) || !database.equals(row.getString(2))
                        || !"public".equals(row.getString(3)) || !"170011".equals(row.getString(4))
                        || !"UTF8".equals(row.getString(5)) || !run.equals(row.getString(6))) {
                    throw rejected("database identity");
                }
            }
        } catch (IllegalStateException rejection) {
            throw rejection;
        } catch (Exception failure) {
            // Avoid JDBC URLs, credentials or local paths in the failure.
            throw rejected("database probe or configuration URI");
        }
    }

    private static void require(String expected, ConfigurableEnvironment environment, String key, String reason) {
        if (!expected.equals(environment.getProperty(key))) {
            throw rejected(reason);
        }
    }

    private static IllegalStateException rejected(String reason) {
        return new IllegalStateException("ADO-QA-GUARD: ambiente de teste rejeitado (" + reason + "); use qa/Run-Tests.ps1.");
    }
}
