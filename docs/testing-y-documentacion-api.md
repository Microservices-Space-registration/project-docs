# Estándar de pruebas, cobertura y documentación de API

Aplica a todos los microservicios Java. Decisión registrada en [ADR-0007](adr/0007-pruebas-cobertura-y-openapi.md). El primer servicio que lo implementa es [api-gateway](https://github.com/Microservices-Space-registration/api-gateway); sirve de ejemplo de referencia.

## 1. Pruebas

**Herramientas:** JUnit 5 (con `@ParameterizedTest` y `@Nested`), Mockito, AssertJ. Para integración, Testcontainers (PostgreSQL, MongoDB, RabbitMQ); `WebTestClient` en WebFlux o `MockMvc` en MVC.

**Qué se prueba por cada criterio de aceptación (CA) de la historia:**

| Tipo | Qué cubre | Ejemplos |
|---|---|---|
| Camino feliz | El CA se cumple con datos válidos | reserva libre → 201; token válido → reenvía con identidad |
| Camino no feliz | Cada error que las reglas `RN-*` prometen | solapamiento → 409; fuera de horario → 422; sin permiso → 403; dependencia caída → 503 |
| Bordes | Los límites de cada regla y entradas raras | 0, 1, máximo y máximo + 1; `null`, vacío, solo espacios; texto con caracteres especiales; cambio de hora y zona horaria; franja contigua (`fin = inicio`); concurrencia |

**Reglas de estilo**
- Una clase de prueba por clase de producción; `@Nested` para agrupar (felices, rechazos, bordes).
- Nombre en español con el formato `condicion_resultado`, por ejemplo `tokenExpirado_401`. Las pruebas de un CA llevan su id cuando ayuda a trazar (`US_BKG_02_rechazaSolapamiento`).
- Una afirmación de negocio por prueba; los datos repetitivos van en `@ParameterizedTest` con `@ValueSource` o `@CsvSource`.
- Las pruebas no dependen del reloj, la red ni el orden: se inyecta el `Clock` y se usan puertos aleatorios.

**Cuándo usar Mockito**
- Sí: para colaboradores de la clase bajo prueba (repositorios, clientes HTTP, publicadores de eventos, la cadena de filtros). Activar stubs estrictos con `@ExtendWith(MockitoExtension.class)` y verificar solo las interacciones que importan (`verify(chain, never())` al rechazar).
- No: sobre la propia clase bajo prueba, sobre objetos de valor ni sobre reglas puras (precio, transiciones de estado), que se prueban sin mocks.
- No sustituye a las pruebas de integración: una restricción de base de datos (por ejemplo, no solapamiento, ADR-0004) solo se demuestra con una base real en Testcontainers.

## 2. Cobertura (JaCoCo)

`mvn verify` falla si el conjunto no alcanza **80 % de líneas y 70 % de ramas**. Se excluye solo la clase `*Application`; los DTO no se excluyen porque sus validaciones sí se prueban.

```xml
<plugin>
  <groupId>org.jacoco</groupId>
  <artifactId>jacoco-maven-plugin</artifactId>
  <version>0.8.12</version>
  <configuration><excludes><exclude>**/*Application.class</exclude></excludes></configuration>
  <executions>
    <execution><id>agent</id><goals><goal>prepare-agent</goal></goals></execution>
    <execution><id>report</id><phase>verify</phase><goals><goal>report</goal></goals></execution>
    <execution>
      <id>check</id><phase>verify</phase><goals><goal>check</goal></goals>
      <configuration><rules><rule><element>BUNDLE</element><limits>
        <limit><counter>LINE</counter><value>COVEREDRATIO</value><minimum>0.80</minimum></limit>
        <limit><counter>BRANCH</counter><value>COVEREDRATIO</value><minimum>0.70</minimum></limit>
      </limits></rule></rules></configuration>
    </execution>
  </executions>
</plugin>
```

El informe queda en `target/site/jacoco/index.html`. El workflow `java-ci` ejecuta `mvn verify`, así que el umbral se aplica en cada PR.

**La cobertura no demuestra calidad.** En lógica crítica (seguridad, precios, solapamientos, reembolsos) se hace además una prueba de sensibilidad antes de dar por buena la suite: se rompe la regla a propósito y se comprueba que alguna prueba falla. Se anota el resultado en el PR.

## 3. Documentación de la API (OpenAPI / Swagger)

- Cada servicio incluye `springdoc-openapi` (versión 2.6.x, compatible con Spring Boot 3.3; confirmar al usarla por primera vez) y publica `/v3/api-docs` y `/swagger-ui.html`.
- Cada endpoint declara `@Operation(summary)` y un `@ApiResponse` por **cada código de respuesta que prometen las reglas** (incluidos 400, 401, 403, 404, 409, 422 y 503 según corresponda). Los errores se documentan como `application/problem+json`.
- Los DTO llevan `@Schema` con descripción y ejemplo; las restricciones de Bean Validation se reflejan solas.
- Seguridad: esquema `bearer` JWT global y marca de público en los endpoints sin token (`login`, `register`, `refresh`).
- Una prueba de humo comprueba que `/v3/api-docs` responde 200 y contiene las rutas del servicio, para que la documentación no se rompa en silencio.
- El gateway reunirá la documentación de todos los servicios en un único Swagger UI (historia `US-GW-02`). Los servicios internos no publican puertos, así que esa es la vía de acceso.

## 4. Lista de revisión rápida de un PR
- [ ] Cada CA tiene caso feliz, caso no feliz y bordes.
- [ ] `mvn verify` en verde, con el umbral de cobertura.
- [ ] Prueba de sensibilidad hecha en lógica crítica.
- [ ] Endpoints nuevos en OpenAPI con todos sus códigos de respuesta.
- [ ] Historias de infraestructura: criterios verificados en CI o a mano, y anotado en el PR.
