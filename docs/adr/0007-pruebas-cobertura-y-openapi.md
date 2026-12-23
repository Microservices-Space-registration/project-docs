# ADR-0007: Pruebas con JUnit y Mockito, cobertura obligatoria y API documentada con OpenAPI

- Estado: aceptada (complementa la estrategia de pruebas del [ADR-0005](0005-monorepo-y-pruebas.md))

## Contexto
Las reglas de negocio (solapamientos, reembolsos, precios, seguridad) son lo que más cuesta equivocar. Una suite que solo cubre el camino feliz da falsa confianza, y una API sin documentar obliga a leer el código para usarla. Además, los servicios internos no publican puertos, por lo que la documentación debe poder consultarse desde un único sitio.

## Decisión
- **Pruebas:** JUnit 5 + Mockito + AssertJ en todos los servicios. Cada criterio de aceptación se prueba con caso feliz, caso no feliz y bordes. Testcontainers para repositorios, restricciones de base de datos y mensajería.
- **Cobertura:** JaCoCo con compuerta en `mvn verify`: mínimo 80 % de líneas y 70 % de ramas. Como la cobertura no mide la calidad, en lógica crítica se hace además una prueba de sensibilidad (romper la regla a propósito y comprobar que alguna prueba falla).
- **Documentación de API:** springdoc-openapi en cada servicio; cada endpoint con sus códigos de respuesta. El gateway agrega los documentos de todos los servicios en un Swagger UI único (`US-GW-02`).
- Los detalles y la plantilla de JaCoCo viven en [testing-y-documentacion-api.md](../testing-y-documentacion-api.md); la definición de hecho de `CLAUDE.md` los exige en cada historia.

## Alternativas descartadas
- Umbral del 100 %: empuja a escribir pruebas sin valor para mover un número.
- Solo pruebas de integración: lentas y poco precisas para localizar un fallo de una regla concreta.
- Wiki o documento manual de endpoints: se desactualiza; OpenAPI se genera del código.

## Consecuencias
- (+) Los errores de regla se detectan en el PR, y cada servicio queda documentado y consultable.
- (−) Más tiempo por historia; se compensa con menos regresiones.
- (−) El umbral es por servicio completo (BUNDLE), así que una clase poco probada puede quedar escondida si el resto compensa; la revisión de PR cubre ese hueco.
