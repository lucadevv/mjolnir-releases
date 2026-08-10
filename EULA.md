# Acuerdo de Licencia de Usuario Final (EULA) — mjolnir

> **Versión 1.0 — vigente desde el 17 de julio de 2026.**

Este Acuerdo de Licencia de Usuario Final (el "Acuerdo") regula el uso de los binarios distribuidos de mjolnir. Al instalar o usar el Software, el Usuario acepta quedar vinculado por este Acuerdo. Si no está de acuerdo, no debe instalar ni usar el Software.

Última actualización: 17 de julio de 2026

---

## 1. Definiciones

- **"Software"**: los binarios distribuidos de mjolnir, incluyendo la herramienta de línea de comandos (CLI) y el servidor MCP, junto con sus actualizaciones y documentación asociada. El Software NO incluye el código fuente, que es confidencial y no se distribuye.
- **"Titular"**: Luis Carranza, LLC, sociedad de responsabilidad limitada constituida bajo las leyes del Estado de Delaware, Estados Unidos (Delaware Limited Liability Company, File No. 10608059), con domicilio en 131 Continental Dr, Suite 305, Newark, DE 19713, Estados Unidos, propietaria de todos los derechos sobre el Software.
- **"Usuario"** (o "Licenciatario"): la persona física o jurídica que instala o usa el Software bajo una licencia otorgada por el Titular.
- **"Plan contratado"**: la modalidad comercial (seats, máquinas, soporte, vigencia) acordada por escrito entre el Titular y el Usuario.

## 2. Concesión de licencia

Sujeto al cumplimiento de este Acuerdo y al pago de las tarifas del Plan contratado, el Titular concede al Usuario una licencia:

- **No exclusiva** e **intransferible**;
- **Revocable** conforme a la cláusula 9 (Terminación);
- Limitada al número de **puestos (seats) y/o máquinas** del Plan contratado;
- Para **uso interno** del Licenciatario: analizar codebases de su propiedad, o codebases de sus clientes cuando cuente con autorización expresa de éstos para hacerlo.

Ningún otro derecho se concede, ni expreso ni implícito.

## 3. Restricciones

El Usuario NO podrá, ni directamente ni a través de terceros:

1. Redistribuir, publicar, vender, alquilar, prestar o poner el Software a disposición de terceros por cualquier medio;
2. Sublicenciar o ceder los derechos de este Acuerdo;
3. Realizar ingeniería inversa, descompilar, desensamblar o intentar derivar el código fuente del Software, salvo en la medida en que la ley aplicable lo permita de forma irrenunciable;
4. Ofrecer el Software o sus funcionalidades como servicio a terceros (SaaS, servicio gestionado, bureau de análisis o equivalente);
5. Eludir, desactivar o interferir con los mecanismos de licenciamiento, activación o verificación del Software;
6. Eliminar o alterar avisos de propiedad, marcas o leyendas de copyright del Software.

## 4. Propiedad intelectual

El Software se **licencia, no se vende**. El Titular retiene la totalidad de los derechos, título e interés sobre el Software, incluyendo todos los derechos de propiedad intelectual presentes y futuros. Este Acuerdo no transfiere al Usuario ningún derecho de propiedad. Los resultados de análisis generados por el Software sobre el código del Usuario pertenecen al Usuario.

## 5. Datos y privacidad

- El Software analiza el código **localmente, en la máquina del Usuario**. El Software no transmite el código fuente analizado a servidores del Titular.
- El Software incluye una funcionalidad de telemetría **deshabilitada por defecto (opt-in)**. Si el Usuario la habilita explícitamente, se envía únicamente un agregado anonimizado de métricas de cobertura de análisis (categorías predefinidas, conteos y un identificador de instalación anónimo). El payload exacto puede inspeccionarse antes de cualquier envío mediante el propio Software (`mjolnir blindspots --show-payload`). Nunca se envía código fuente, nombres de archivos ni contenido del codebase analizado.
- Las licencias en modalidad de **suscripción** incorporan un mecanismo de verificación periódica de vigencia ("check-in") con la infraestructura del Titular. Dicho mecanismo transmite únicamente: (i) la clave de licencia del Usuario; (ii) un identificador de instalación derivado mediante función hash del identificador de máquina provisto por el sistema operativo, cuya única finalidad es el cómputo de puestos (seats) del Plan contratado; y (iii) la versión del Software en uso. Nunca se transmite código fuente, nombres de archivos ni contenido del codebase analizado. El envío exacto puede inspeccionarse, antes de cualquier transmisión, mediante el propio Software (`mjolnir license status`). El check-in se ejecuta como máximo una vez cada veinticuatro (24) horas, no condiciona ni interrumpe el funcionamiento del Software, y el Usuario puede desactivarlo en cualquier momento (`mjolnir license checkin off`, o la variable de entorno `MJOLNIR_LICENSE_CHECKIN=0`), así como desactivar únicamente el envío del identificador de instalación (`MJOLNIR_LICENSE_FINGERPRINT=0`); desactivado el check-in, la renovación se efectúa mediante la activación manual de la clave que el Titular provea al Usuario.
- Las licencias en modalidad **perpetua** no ejecutan check-in alguno: no transmiten dato alguno por red en concepto de licenciamiento, ni en la activación ni con posterioridad. La activación de la licencia es, en ambas modalidades, una verificación criptográfica **local**, sin consulta a servidores del Titular.
- El mecanismo de actualización (`mjolnir update` / bootstrap) descarga los binarios desde la infraestructura de distribución del Titular; esa operación implica las conexiones de red propias de la descarga.

## 6. Actualizaciones y soporte

El acceso a actualizaciones, nuevas versiones y soporte técnico se rige por el Plan contratado. El Titular no está obligado a proveer actualizaciones ni soporte fuera de lo pactado en dicho Plan. Las actualizaciones entregadas quedan sujetas a este Acuerdo, salvo que se acompañen de términos propios.

## 7. Garantía

EL SOFTWARE SE PROVEE "TAL CUAL" (AS IS) Y "SEGÚN DISPONIBILIDAD", SIN GARANTÍAS DE NINGÚN TIPO, EXPRESAS O IMPLÍCITAS, INCLUYENDO SIN LIMITACIÓN GARANTÍAS DE COMERCIABILIDAD, IDONEIDAD PARA UN FIN PARTICULAR, EXACTITUD DE LOS RESULTADOS DE ANÁLISIS O NO INFRACCIÓN. El Usuario reconoce que los resultados del análisis estático son informativos y que las decisiones tomadas a partir de ellos son de su exclusiva responsabilidad.

## 8. Límite de responsabilidad

En la máxima medida permitida por la ley aplicable, la responsabilidad total y acumulada del Titular por cualquier reclamo derivado de este Acuerdo o del uso del Software no excederá el **monto efectivamente pagado por el Usuario al Titular durante los doce (12) meses anteriores al hecho que originó el reclamo**. El Titular no será responsable por daños indirectos, incidentales, consecuentes, lucro cesante, pérdida de datos o interrupción de negocio, aun cuando hubiera sido advertido de su posibilidad.

## 9. Terminación

- Este Acuerdo rige mientras la licencia esté vigente conforme al Plan contratado.
- El Titular podrá revocar la licencia con efecto inmediato ante cualquier incumplimiento del Usuario de las cláusulas 2, 3 o 4.
- Al terminar la licencia, por cualquier causa, el Usuario deberá **cesar todo uso del Software y desinstalarlo** de todas sus máquinas, eliminando las copias en su poder.
- Las cláusulas 4 (Propiedad intelectual), 7 (Garantía), 8 (Límite de responsabilidad) y 10 (Ley aplicable) sobreviven a la terminación.

## 10. Ley aplicable y jurisdicción

Este Acuerdo se rige por las leyes del Estado de Delaware, Estados Unidos, sin consideración a sus principios de conflicto de leyes. Toda controversia derivada de este Acuerdo se someterá a los tribunales competentes del Estado de Delaware, Estados Unidos.

## 11. Disposiciones generales

- Este Acuerdo constituye el acuerdo íntegro entre las partes respecto del Software y reemplaza cualquier entendimiento previo, sin perjuicio de los términos comerciales del Plan contratado.
- Si alguna cláusula fuera declarada inválida, las restantes conservarán plena vigencia.
- La falta de ejercicio de un derecho por el Titular no constituye renuncia a ese derecho.
- El Titular podrá actualizar este Acuerdo para versiones futuras del Software; la versión aplicable es la que acompaña a la versión del Software en uso.

---

**Contacto del Titular**: contact@luiscarranza.com
