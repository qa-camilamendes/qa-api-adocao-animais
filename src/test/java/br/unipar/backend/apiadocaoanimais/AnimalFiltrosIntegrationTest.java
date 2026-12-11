package br.unipar.backend.apiadocaoanimais;

import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;
import java.time.Duration;
import java.util.HashMap;
import java.util.Map;
import java.util.Set;
import java.util.TreeSet;
import java.util.stream.Stream;
import javax.sql.DataSource;

import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.parallel.Execution;
import org.junit.jupiter.api.parallel.ExecutionMode;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.Arguments;
import org.junit.jupiter.params.provider.MethodSource;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.web.server.LocalServerPort;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.context.DynamicPropertyRegistry;
import org.springframework.test.context.DynamicPropertySource;
import tools.jackson.databind.ObjectMapper;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertTrue;

@SpringBootTest(webEnvironment = SpringBootTest.WebEnvironment.RANDOM_PORT)
@ActiveProfiles("qa")
@Execution(ExecutionMode.SAME_THREAD)
class AnimalFiltrosIntegrationTest {
    private static final ObjectMapper JSON = new ObjectMapper();
    private static final String URL_PATTERN = "jdbc:postgresql://127\\.0\\.0\\.1:[0-9]{1,5}/qa_ado_red_[0-9a-f]{10}";

    @LocalServerPort
    private int port;

    @Autowired
    private DataSource dataSource;

    private final HttpClient http = HttpClient.newBuilder().connectTimeout(Duration.ofSeconds(5)).build();
    private final Map<String, Long> ids = new HashMap<>();
    private Map<Long, AnimalPersistido> antes;

    @DynamicPropertySource
    static void bancoDescartavel(DynamicPropertyRegistry registry) throws SQLException {
        String url = obrigatoria("SPRING_DATASOURCE_URL");
        String usuario = obrigatoria("SPRING_DATASOURCE_USERNAME");
        String senha = obrigatoria("SPRING_DATASOURCE_PASSWORD");
        if (!url.matches(URL_PATTERN) || !usuario.matches("qa_ado_red_[0-9a-f]{10}")
                || !url.endsWith("/" + usuario)
                || !obrigatoria("SPRING_CONFIG_LOCATION").startsWith("file:")) {
            throw new IllegalStateException("O teste exige o endpoint e a configuração externa do PostgreSQL RED.");
        }
        try (var connection = DriverManager.getConnection(url, usuario, senha)) {
            confirmarIdentidade(connection);
        }
        registry.add("spring.datasource.url", () -> url);
        registry.add("spring.datasource.username", () -> usuario);
        registry.add("spring.datasource.password", () -> senha);
        registry.add("server.address", () -> "127.0.0.1");
        registry.add("spring.jpa.hibernate.ddl-auto", () -> "create-drop");
        registry.add("spring.sql.init.mode", () -> "never");
    }

    private static String obrigatoria(String chave) {
        String valor = System.getenv(chave);
        if (valor == null || valor.isBlank()) {
            throw new IllegalStateException("Configuração obrigatória ausente: " + chave);
        }
        return valor;
    }

    private static void confirmarIdentidade(Connection connection) throws SQLException {
        try (var query = connection.createStatement();
             var row = query.executeQuery("""
                     select current_database(), current_user, current_schema(),
                            current_setting('server_version_num')
                     """)) {
            String esperado = obrigatoria("SPRING_DATASOURCE_USERNAME");
            if (!row.next() || !esperado.equals(row.getString(1)) || !esperado.equals(row.getString(2))
                    || !"public".equals(row.getString(3)) || !"170011".equals(row.getString(4))) {
                throw new IllegalStateException("Identidade do PostgreSQL RED divergente.");
            }
        }
    }

    @BeforeEach
    void prepararMassa() throws SQLException {
        try (var connection = dataSource.getConnection()) {
            confirmarIdentidade(connection);
            try (var clear = connection.createStatement();
                 var insert = connection.prepareStatement("""
                         insert into public.animais (nome, especie, idade, porte, adotado)
                         values (?, ?, 2, ?, ?) returning id
                         """)) {
                clear.executeUpdate("truncate table public.animais");
                char alias = 'A';
                for (String especie : new String[]{"Cachorro", "Gato"}) {
                    for (String porte : new String[]{"Medio", "Pequeno"}) {
                        for (boolean adotado : new boolean[]{true, false}) {
                            String chave = Character.toString(alias++);
                            insert.setString(1, chave);
                            insert.setString(2, especie);
                            insert.setString(3, porte);
                            insert.setBoolean(4, adotado);
                            try (var row = insert.executeQuery()) {
                                assertTrue(row.next(), "A inserção sintética deve gerar ID");
                                ids.put(chave, row.getLong(1));
                            }
                        }
                    }
                }
            }
            antes = lerMassa(connection);
            assertEquals(8, antes.size(), "O oráculo pressupõe oito linhas discriminantes");
        }
    }

    @AfterEach
    void limparMassa() throws SQLException {
        try (var connection = dataSource.getConnection()) {
            confirmarIdentidade(connection);
            try (var clear = connection.createStatement()) {
                clear.executeUpdate("truncate table public.animais");
            }
        }
    }

    @ParameterizedTest(name = "{0}")
    @MethodSource("combinacoes")
    void ctAdo016CombinaFiltros(String variante, String query, String aliases) throws Exception {
        verificar(variante, query, aliases);
    }

    @ParameterizedTest(name = "{0}")
    @MethodSource("semCorrespondencia")
    void ctAdo017RetornaListaVazia(String variante, String query) throws Exception {
        verificar(variante, query, "");
    }

    private void verificar(String variante, String query, String aliases) throws Exception {
        var esperados = new TreeSet<Long>();
        aliases.chars().mapToObj(valor -> Character.toString((char) valor))
                .forEach(alias -> esperados.add(ids.get(alias)));
        String endpoint = "/animais/filtro" + (query.isEmpty() ? "" : "?" + query);
        var request = HttpRequest.newBuilder(URI.create("http://127.0.0.1:" + port + endpoint))
                .header("Accept", "application/json").timeout(Duration.ofSeconds(10)).GET().build();
        var resposta = http.send(request, HttpResponse.BodyHandlers.ofString());
        var corpo = JSON.readTree(resposta.body());
        var observados = new TreeSet<Long>();
        if (corpo.isArray()) {
            for (var item : corpo) {
                if (item.path("id").isIntegralNumber()) {
                    observados.add(item.path("id").longValue());
                }
            }
        }
        Map<Long, AnimalPersistido> depois;
        try (var connection = dataSource.getConnection()) {
            confirmarIdentidade(connection);
            depois = lerMassa(connection);
        }
        System.out.printf("ADO-RED variante=%s rota=%s HTTP=%d esperados=%s observados=%s integridade=%s%n",
                variante, endpoint, resposta.statusCode(), esperados, observados, antes.equals(depois));

        assertEquals(antes, depois, "O filtro deve preservar todos os registros e seus campos");
        assertEquals(200, resposta.statusCode(), "HTTP GET " + endpoint);
        assertTrue(resposta.headers().firstValue("Content-Type").orElse("").startsWith("application/json"),
                "O contrato retorna JSON");
        assertTrue(corpo.isArray(), "O corpo deve ser uma lista");
        Set<Long> idsUnicos = new TreeSet<>();
        for (var item : corpo) {
            assertTrue(item.isObject() && item.path("id").isIntegralNumber(), "Cada item exige um ID numérico");
            assertTrue(idsUnicos.add(item.path("id").longValue()), "ID duplicado na lista");
        }
        assertEquals(esperados.size(), corpo.size(), "Quantidade de animais");
        assertEquals(esperados, idsUnicos, "Conjunto de IDs, independente de ordenação");
    }

    private static Map<Long, AnimalPersistido> lerMassa(Connection connection) throws SQLException {
        var resultado = new HashMap<Long, AnimalPersistido>();
        try (var query = connection.createStatement();
             var rows = query.executeQuery("select id, nome, especie, idade, porte, adotado from public.animais")) {
            while (rows.next()) {
                resultado.put(rows.getLong(1), new AnimalPersistido(rows.getString(2), rows.getString(3),
                        rows.getObject(4, Integer.class), rows.getString(5), rows.getObject(6, Boolean.class)));
            }
        }
        return resultado;
    }

    private record AnimalPersistido(String nome, String especie, Integer idade, String porte, Boolean adotado) {}

    static Stream<Arguments> combinacoes() {
        return Stream.of(
                Arguments.of("F01", "", "ABCDEFGH"),
                Arguments.of("F02", "especie=Cachorro", "ABCD"),
                Arguments.of("F03", "porte=Medio", "ABEF"),
                Arguments.of("F04-true", "adotado=true", "ACEG"),
                Arguments.of("F04-false", "adotado=false", "BDFH"),
                Arguments.of("F05", "especie=Cachorro&porte=Medio", "AB"),
                Arguments.of("F06-true", "especie=Cachorro&adotado=true", "AC"),
                Arguments.of("F06-false", "especie=Cachorro&adotado=false", "BD"),
                Arguments.of("F07-true", "porte=Medio&adotado=true", "AE"),
                Arguments.of("F07-false", "porte=Medio&adotado=false", "BF"),
                Arguments.of("F08-true", "especie=Cachorro&porte=Medio&adotado=true", "A"),
                Arguments.of("F08-false", "especie=Cachorro&porte=Medio&adotado=false", "B"));
    }

    static Stream<Arguments> semCorrespondencia() {
        return Stream.of(
                Arguments.of("N01", "especie=Inexistente"),
                Arguments.of("N02", "porte=Inexistente"),
                Arguments.of("N03", "especie=Inexistente&porte=Medio&adotado=false"),
                Arguments.of("N04", "especie=Cachorro&porte=Inexistente&adotado=true"));
    }
}
