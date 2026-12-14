# GymRank

## Miembros del grupo LX-XXX-X (sustituir)

1. Martín Gómez, Alejandro
2. Rodríguez Galán, Sergio
3. Aragón López, Isidro

## Índice

1. [Introducción al problema](#1-introducción-al-problema)
2. [Glosario de términos](#2-glosario-de-términos)
3. [Visión general del sistema](#3-visión-general-del-sistema)
4. [Catálogo de requisitos](#4-catálogo-de-requisitos)
5. [Modelo conceptual](#5-modelo-conceptual)
6. [Matrices de trazabilidad](#6-matrices-de-trazabilidad)
7. [Modelo relacional en 3FN](#7-modelo-relacional-en-3fn)
8. [Matriz de trazabilidad MC/SQL](#8-matriz-de-trazabilidad-mcsql)
9. [Referencias](#referencias)


## 1. Introducción al problema

### 1.1. Contexto y descripción del problema

La práctica regular de ejercicio físico y, en particular, del entrenamiento de fuerza se ha consolidado como un pilar fundamental de la salud y el bienestar. Un cliente, interesado en fomentar un estilo de vida saludable, nos ha encargado el sistema de información de una aplicación móvil para deportistas que entrenan fuerza. La idea principal es convertir cada kilo levantado en puntos y hacer visible el progreso de cada persona en su cuerpo (por grupos musculares) y permitiendo la comparación del mismo frente al de sus amigos.

**Lo que el cliente nos ha pedido**

- Registrar los entrenamientos diarios de forma sencilla: ejercicio, repeticiones, peso y horas de cada serie.
- Otorgar una puntuación por cada serie y limitar los puntos diarios, para evitar el sobreentrenamiento y promover una competencia justa.
- Mostrar el progreso muscular de cada deportista con un código de colores (gris, verde, azul, morado y dorado) en cada grupo muscular.
- Ofrecer clasificaciones (rankings) entre amigos y personas cercanas, ordenadas por puntos totales.

**Problemas que se quieren resolver**

Un gran número de deportistas, tanto principiantes como de nivel intermedio, se enfrentan a problemas recurrentes que afectan a su constancia y a su progreso:

- **Falta de motivación y de seguimiento estructurado.** Apuntar los entrenamientos en papel o en notas desorganizadas impide medir de forma objetiva la progresión en cargas, series y repeticiones.
- **Ausencia de un componente social y competitivo sano.** Mantener la disciplina en el gimnasio o en la rutina diaria resulta más difícil cuando no existe una comunidad ni un mecanismo para comparar el rendimiento con amigos o con atletas cercanos geográfica o socialmente.
- **Desequilibrio muscular no controlado.** Es habitual trabajar más ciertos grupos musculares (por ejemplo, pecho o brazo) y descuidar otros (pierna o espalda), sin una representación clara del nivel real alcanzado en cada zona del cuerpo.

### 1.2. Situación actual y oportunidad

Muchas aplicaciones de fitness existentes son excesivamente complejas, cobran suscripciones elevadas o carecen de una gamificación basada en un sistema claro de puntos y de colores por nivel de progreso muscular. Quien solo quiere apuntar lo que levanta acaba abandonando herramientas pensadas para perfiles avanzados.

Existe, por tanto, una oportunidad clara para una aplicación móvil centrada en tres ideas:

1. **Registrar entrenamientos en pocos toques** (series, repeticiones y peso utilizado).
2. **Puntuar el esfuerzo de forma limitada y justa**: los puntos diarios tienen un tope y los ejercicios necesitan descanso entre repeticiones.
3. **Mostrar el progreso y la comparación social de forma visual**: un mapa muscular por colores y clasificaciones locales y entre amigos.

### 1.3. Clientes y usuarios

**Clientes.** Entidades, entrenadores o promotores del proyecto enfocados en promover un estilo de vida saludable e incentivar el deporte gamificado. Son quienes definen las reglas del juego (límites de puntos, descansos, niveles de color) y quienes supervisan la plataforma.

**Usuarios finales**

**Cliente**. Persona de entre 15 y 70 años que realiza actividad física regular y usa la aplicación a diario para registrar sus entrenamientos, ganar puntos, ver su progreso por grupo muscular y compararse con sus amigos.
**Administrador**. Personal del cliente que supervisa la plataforma encargado de mantener el catálogo de ejercicios y supervisar las cuentas de los usuarios.
**Visitante**. Persona que descarga la aplicación por primera vez y aún no tiene cuenta. 

### 1.4. Expectativas y alcance

El cliente espera una aplicación sencilla (registrar una serie debe llevar segundos), motivadora (puntos y colores visibles), justa (límites que impidan trampas o sobreentrenamiento) y social (clasificaciones entre amigos).

**Alcance de este proyecto.** Se desarrolla la parte de sistema de información: requisitos, modelo conceptual, modelo relacional y base de datos en MariaDB con sus reglas de negocio. Quedan fuera el diseño visual de las pantallas, las notificaciones, los pagos y la integración con dispositivos externos.


## 2. Glosario de términos

Términos específicos del dominio del problema, ordenados alfabéticamente.

**Administrador**. Usuario del sistema responsable de la supervisión global de la plataforma: gestiona el catálogo de ejercicios y administra las cuentas de los usuarios.

**Clasificación (ranking)**. Lista con nombre (por ejemplo, «Ranking General» o «Amigos de Triana») que reúne a varios clientes y los muestra ordenados por sus puntos totales de mayor a menor. Los clientes con los mismos puntos comparten posición. 

**Cliente**. Usuario registrado que practica entrenamiento de fuerza y usa la aplicación para registrar sus entrenamientos, ganar puntos y compararse con otros.

**Descanso**. Tiempo mínimo de 3 días que debe pasar entre dos series de un mismo ejercicio de un cliente (regla RN-05). Permite la recuperación del músculo.

**Duración (de un entrenamiento)**. Minutos transcurridos entre el inicio de la primera serie y el final de la última serie del entrenamiento. Se calcula, no se introduce.

**Ejercicio**. Movimiento de entrenamiento de fuerza del catálogo (por ejemplo, «Press banca» o «Sentadilla»). Cada ejercicio pertenece a un único grupo muscular.

**Entrenamiento**. Sesión de un cliente en un día concreto y en una ubicación, formada por una o varias series. Un cliente solo puede registrar un entrenamiento al día (RN-04).

**Entrenamiento de fuerza**. Práctica deportiva con cargas (pesas, máquinas o peso corporal) orientada a aumentar la fuerza y la masa muscular.

**Gamificación**. Uso de elementos propios de los juegos (puntos, niveles, colores y clasificaciones) para motivar la constancia en una actividad que no es un juego.

**Grupo muscular**. Zona del cuerpo que trabaja un ejercicio. En el sistema hay cuatro: **PECHO**, **BRAZO**, **PIERNA** y **ESPALDA**.

**Nivel de progreso (color)**. Categoría que alcanza un cliente en cada grupo muscular según sus puntos acumulados: **GRIS**, **VERDE**, **AZUL**, **MORADO** o **DORADO** (regla RN-11). Es el código de colores del mapa muscular.

**Peso**. Carga en kilogramos (kg) utilizada en una serie. 

**Progreso muscular**. Resumen de un cliente en un grupo muscular: puntos acumulados y nivel de color alcanzado. Cada cliente tiene cuatro, uno por grupo. 

**Puntos**. Valor numérico del esfuerzo. Los *puntos obtenidos* de una serie son sus repeticiones por su peso; los *puntos de un entrenamiento* son la suma de los de sus series; los *puntos diarios* son los de un cliente en un día; los *puntos totales* de un cliente son los de todas sus series. 

**Repetición**. Cada vez que se completa el movimiento de un ejercicio dentro de una serie. 

**Serie (de ejercicio)**. Conjunto de repeticiones de un ejercicio con un mismo peso, realizado en un intervalo de tiempo (hora de inicio y hora de fin) dentro de un entrenamiento. Es la unidad que genera puntos. 

**Sobreentrenamiento**. Exceso de carga o de frecuencia sin descanso suficiente, que perjudica el progreso y la salud. Los límites de puntos diarios (RN-03) y de descanso (RN-05) intentan evitarlo. 

**Visitante**. Persona que ha descargado la aplicación y todavía no ha creado una cuenta; solo puede registrarse o iniciar sesión. 

---
## 3. Visión general del sistema

### 3.1. Requisitos generales

El sistema debe cumplir con las siguientes capacidades generales:

**RG-1**. Gestión de usuarios.
Como Administrador,
quiero gestionar los usuarios del sistema (clientes y administradores), sus perfiles y su puntuación acumulada,
para controlar quién usa la aplicación y supervisar su actividad.

**RG-2**. Gestión de entrenamientos. 
Como Cliente,
quiero gestionar mis entrenamientos diarios 
para llevar un seguimiento objetivo y ordenado de mi actividad física.

**RG-3**. Gestión de ejercicios.
Como Administrador, 
quiero gestionar el catálogo de ejercicios, clasificados por grupo muscular, 
para que los clientes puedan elegirlos al registrar sus series.

**RG-4**. Gestión de series de ejercicio 
Como Cliente,
quiero gestionar las series de mis entrenamientos (repeticiones, peso y horas), 
para obtener puntos por mi esfuerzo.

**RG-5**. Gestión de clasificaciones. 
Como Cliente, 
quiero gestionar y consultar clasificaciones de clientes ordenadas por puntos,
para compararme con mis amigos y con otros deportistas.

### 3.2. Usuarios del sistema

El sistema se compone de la base de datos que desarrolla este proyecto y de las aplicaciones que la consumirán: una aplicación móvil para los clientes y un panel web para los administradores (ambas fuera del alcance de este trabajo). Los cálculos de puntos y niveles y la comprobación de las reglas de negocio los realiza la propia base de datos, por lo que no se considera un usuario adicional.

**Visitante** (usuario no registrado). Persona que descarga la aplicación por primera vez. Puede crear una cuenta nueva (se convierte en Cliente) e iniciar sesión con sus credenciales. 
**Cliente**. Usuario registrado que realiza actividad física y hace un uso activo de la aplicación. Puede registrar, modificar y consultar sus entrenamientos y sus series. Consultar el catálogo de ejercicios. Visualizar su progreso muscular (puntos y color por grupo). Consultar y unirse a clasificaciones. 
**Administrador**. Usuario responsable de la supervisión global de la plataforma. Puede gestionar el catálogo de ejercicios y sus grupos musculares. Administrar y supervisar las cuentas de los usuarios y consultar sus estadísticas.

---

## 4. Catálogo de requisitos

### 4.1. Mapa de historias de usuario

El mapa organiza las funciones de la aplicación según el camino que sigue el usuario al usarla y según la prioridad de programación.

**Actividad 1** Cuenta y perfil.

**Actividad 2** Registro de entrenamientos.

**Actividad 3** Registro de series.

**Actividad 4** Catálogo y progreso.

**Actividad 5** Ranking y competición.

**Cómo se organizan las entregas de la aplicación**

- **Fase 1**. El usuario se registra, inicia sesión, crea un entrenamiento, añade series con sus repeticiones y su peso (los puntos se calculan solos) y ve la clasificación con sus amigos.
- **Fase 2**. La aplicación comprueba sola que nadie hace más de un entrenamiento al día, que no se pasan de 20.000 puntos en un día, que se descansan 3 días por ejercicio y que nadie sube el peso al doble de golpe.
- **Fase 3**. El usuario ve su progreso por grupo muscular con un color según los puntos acumulados y dispone de estadísticas y consultas avanzadas.

**Fase 1**

**Actividad 1**.
-   Crear una cuenta nueva en la app (RG-1).
-   Validar que el usuario tenga entre 15 y 70 años (RN-01) y la contraseña más de 8 caracteres (RN-02).

**Actividad 2**.
-   Crear un nuevo entrenamiento diario (RG-2).
-   Ver el historial con los entrenamientos pasados (RF-2.1).

**Actividad 3**
-   Añadir una serie con repeticiones y peso, los puntos se calculan solos (RG-4).
-   Ver el desglose (RF-4.1).

**Actividad 4**
-   Ver el catálogo de ejercicios (RF-3.1).
 
**Actividad 5**
-   Ver la tabla de clasificación con amigos, ordenada por puntos (RF-5.2, RN-08).

**Fase 2**

**Actividad 1**
-   Listado de clientes y puntos para el administrador (RF-1.1)

**Actividad 2**
-   Un entrenamiento al día (RN-04).
-   Máximo 20.000 puntos al día (RN-03).
-   Sin fechas futuras ni cambios de fecha (RN-10, RN-12)
-   Resumen mensual (RF-2.3).

**Actividad 3**
-   Descanso de 3 días por ejercicio (RN-05).
-   Peso máximo: el doble del máximo del mes (RN-06).
-   Valores y horas coherentes (RN-07, RN-09)
-   Records personales (RF-4.2).

**Actividad 4**
-   Estadísticas de carga por ejercicio (RF-3.4).

**Actividad 5**
-   Mi posición en cada clasificación (RF-5.3).

**Fase 3**

**Actividad 1**
-   Progreso muscular por colores (RF-1.3, RN-11).
-   Líder de cada grupo (RF-1.5).
-   Clientes inactivos (RF-1.4).
-   Tramos de edad (RF-1.2).

**Actividad 2**
-   Entrenamientos destacados (RF-2.2).
-   Mejor entrenamiento de cada cliente (RF-2.4).

**Actividad 3**
-   Evolución del peso (RF-4.3).
-   Series con más puntos (RF-4.4).

**Actividad 4**
-   Ejercicios más realizados y nunca realizados (RF-3.2, RF-3.3).
-   Filtrar por grupo muscular (RF-3.1).

**Actividad 5**
-   Estadísticas de las clasificaciones (RF-5.1).
-   Líder de cada clasificación (RF-5.4).



### 4.2. Requisitos de información

Cada requisito de información describe, en un primer párrafo, los datos que se guardan de una entidad y, en un párrafo aparte por cada asociación, cómo se relaciona con las demás. 

#### RI-1. Información de los usuarios

Como Administrador del sistema, 
quiero almacenar la siguiente información de los usuarios: su email (único), su contraseña y su nombre, 
para gestionar las cuentas de la aplicación.

Un Usuario es siempre un Cliente o un Administrador, nunca las dos cosas a la vez.

De cada Cliente guardaremos, además, su fecha de nacimiento. A partir de ella se calcula su edad. También se calculan sus puntos totales, que son la suma de los puntos de todas las series de todos sus entrenamientos. Del Administrador no se guarda información adicional.

Cada Cliente podrá realizar múltiples entrenamientos (véase RI-2).

Cada Cliente tiene un ProgresoMuscular por cada grupo muscular (pecho, brazo, pierna y espalda). De cada ProgresoMuscular se calculan los puntos acumulados en ese grupo y el nivel de color alcanzado (gris, verde, azul, morado o dorado).

Cada Cliente podrá participar en múltiples Clasificaciones (véase RI-5).

#### RI-2. Información de los entrenamientos

Como Administrador del sistema, 
quiero almacenar la siguiente información de los Entrenamientos: su nombre, su fecha y su ubicación, 
para mantener el registro diario de actividad de cada cliente.

La duración de un Entrenamiento (en minutos, desde el inicio de su primera serie hasta el final de la última) y sus puntos totales (la suma de los puntos de sus series) se calculan a partir de sus series.

Cada Entrenamiento pertenece a un único Cliente.

Cada Entrenamiento contiene una o varias Series de Ejercicio: un entrenamiento se registra junto con su primera serie y no puede quedarse sin series. Una serie no puede existir sin su entrenamiento, y al eliminar un Entrenamiento se eliminan sus series.

#### RI-3. Información de los ejercicios

Como Administrador del sistema,
quiero almacenar la siguiente información de los Ejercicios del catálogo: su nombre (único) y su grupo muscular (pecho, brazo, pierna o espalda), 
para clasificarlos y que los clientes puedan elegirlos al confeccionar sus series.

Cada Ejercicio puede aparecer en múltiples Series de Ejercicio. Un Ejercicio que nadie ha realizado todavía puede existir en el catálogo.

#### RI-4. Información de las series de ejercicio

Como Administrador del sistema,
quiero almacenar la siguiente información de las Series de Ejercicio: sus repeticiones, su peso en kilogramos, su hora de inicio y su hora de fin, 
para registrar la carga física y calcular la puntuación otorgada.

Los puntos obtenidos de una Serie se calculan multiplicando sus repeticiones por su peso.

Cada Serie pertenece a un único Entrenamiento y se corresponde con un único Ejercicio.

#### RI-5. Información de las clasificaciones

Como Administrador del sistema,
quiero almacenar la siguiente información de las Clasificaciones: su nombre (único), por ejemplo «Ranking General» o «Amigos de Triana»,
para permitir la comparación social de puntuaciones entre clientes.

Cada Clasificación incluye a múltiples Clientes (sus participantes) y cada Cliente puede participar en múltiples Clasificaciones. Los participantes se muestran ordenados por sus puntos totales (RN-08).

### 4.3. Reglas de negocio

Las reglas de negocio se numeran aparte (no pertenecen a un requisito general) porque pueden afectar a varias entidades. Sus pruebas de aceptación están en el apartado 4.6.

**RN-01** **Edad permitida de registro.** La edad de un cliente, calculada a partir de su fecha de nacimiento en la fecha de registro, debe estar comprendida entre 15 y 70 años, ambos incluidos (15 ≤ edad ≤ 70). La regla se vuelve a comprobar si se modifica la fecha de nacimiento.

**RN-02** **Longitud mínima de la contraseña.** La contraseña de un usuario debe tener más de 8 caracteres (longitud ≥ 9).

**RN-03** **Límite diario de puntos.** Un cliente no puede obtener más de 20.000 puntos en un mismo día: la suma de los puntos de todas sus series de una fecha debe ser menor o igual que 20.000.

**RN-04** **Límite diario de entrenamientos.** Un cliente solo puede registrar un entrenamiento al día.

**RN-05** **Descanso entre series del mismo ejercicio.** Entre dos series del mismo ejercicio de un mismo cliente deben pasar al menos 3 días. No se puede registrar una serie de un ejercicio si el cliente ya tiene otra serie de ese ejercicio en una fecha que difiere menos de 3 días de la nueva (esto incluye el propio día).

**RN-06** **Límite de incremento de peso.** El peso de una serie no puede superar el doble del peso máximo que el cliente ha registrado en ese mismo ejercicio durante el último mes, es decir, desde el mismo día del mes anterior hasta el día anterior al del entrenamiento. Si no hay series de ese ejercicio en ese periodo, la regla no limita el peso.

**RN-07** **Valores positivos.** En una serie, tanto las repeticiones como el peso deben ser mayores que 0.

**RN-08** **Criterio de ordenación de las clasificaciones.** Los clientes de una clasificación se muestran siempre ordenados por sus puntos totales de mayor a menor. Los clientes con los mismos puntos comparten posición.

**RN-09** **Coherencia temporal de las series.** La hora de fin de una serie debe ser posterior a su hora de inicio, y las series de un mismo entrenamiento no pueden solaparse en el tiempo (una serie puede empezar justo cuando termina la anterior).

**RN-10** **Entrenamientos no futuros.** No se puede registrar un entrenamiento con fecha posterior a la fecha actual.

**RN-11** **Niveles de color del progreso muscular.** El nivel de un cliente en un grupo muscular depende de los puntos que ha acumulado en él: **GRIS** menos de 3.000; **VERDE** de 3.000 a 9.999; **AZUL** de 10.000 a 24.999; **MORADO** de 25.000 a 49.999; **DORADO** 50.000 o más.

**RN-12** **Entrenamiento inmutable.** La fecha y el cliente de un entrenamiento no pueden modificarse una vez registrado (sí su nombre y su ubicación), porque los límites de puntos, de descanso y de peso se calculan con ellos.

### 4.4. Requisitos funcionales

Los requisitos funcionales son listados y consultas. Cada requisito general tiene al menos cuatro requisitos funcionales. Cada requisito funcional tiene su prueba de aceptación.

#### RG-1 · Gestión de usuarios

##### RF-1.1. Listado de clientes

Como Administrador, 
quiero listar los clientes registrados con su email, nombre, edad y puntos totales, ordenados de mayor a menor puntuación, 
para supervisar la actividad de la plataforma.

*Prueba de aceptación:*

- Se muestran el email, el nombre, la edad (años cumplidos hoy) y los puntos totales de cada cliente.
- Aparecen todos los clientes, también los que aún no han entrenado (con 0 puntos), y no aparece ningún administrador.
- Los puntos totales de un cliente coinciden con la suma de los puntos de todas sus series.
- El orden es de mayor a menor puntuación y, a igualdad de puntos, por nombre.
- Solo el rol Administrador tiene acceso al listado.

##### RF-1.2. Distribución de clientes por tramos de edad

Como Administrador, 
quiero consultar cuántos clientes hay en cada tramo de edad (15-17, 18-29, 30-49 y 50-70 años) y su media de puntos, mostrando solo los tramos con al menos 2 clientes, 
para conocer el perfil de los usuarios de la plataforma.

*Prueba de aceptación:*

- Cada cliente se cuenta en un único tramo.
- Solo se muestran los tramos con al menos 2 clientes.
- Para cada tramo se muestran el número de clientes, la media de puntos totales (con 2 decimales) y la edad mínima y máxima.
- Los tramos aparecen ordenados de menor a mayor edad.

##### RF-1.3. Progreso muscular de un cliente

Como Cliente,
quiero ver mis puntos y mi nivel de color en cada grupo muscular, 
para saber qué zonas tengo más desarrolladas y cuáles descuido.

*Prueba de aceptación:*

- Se muestran siempre cuatro filas (PECHO, BRAZO, PIERNA y ESPALDA); un grupo sin series tiene 0 puntos y nivel GRIS.
- Los puntos de cada grupo son la suma de los puntos de las series de ejercicios de ese grupo.
- El nivel cumple la regla RN-11: con 2.999,99 puntos es GRIS y con 3.000 es VERDE.
- Las filas aparecen ordenadas de mayor a menor puntos.

##### RF-1.4. Clientes inactivos

Como Administrador, 
quiero listar los clientes que no han entrenado en los 30 días que terminan en una fecha de referencia, con la fecha de su último entrenamiento y los días transcurridos desde él, 
para detectar a quienes están abandonando la aplicación.

*Prueba de aceptación:*

- Aparecen los clientes sin ningún entrenamiento entre el día fecha−29 y la fecha de referencia, ambos incluidos.
- Un cliente que nunca ha entrenado aparece con la fecha de último entrenamiento vacía.
- Un cliente con un entrenamiento 29 días antes de la fecha de referencia no aparece; con uno 30 días antes, sí.
- Primero aparecen los que llevan más días sin entrenar; los que nunca han entrenado van los primeros.

##### RF-1.5. Líder de cada grupo muscular

Como Cliente, 
quiero ver qué cliente lidera cada grupo muscular y cuántos puntos tiene,
para saber a quién intentar alcanzar.

*Prueba de aceptación:*

- Se muestra una fila por grupo muscular con el nombre del cliente que más puntos ha acumulado en ese grupo y sus puntos.
- Si hay un empate, se muestra el cliente registrado antes.
- Un grupo que nadie ha entrenado aparece sin líder y con 0 puntos.

#### RG-2 · Gestión de entrenamientos

##### RF-2.1. Historial de entrenamientos de un cliente

Como Cliente, 
quiero consultar el historial de mis entrenamientos con su fecha, nombre, ubicación, duración y puntos, 
para visualizar el seguimiento de las sesiones realizadas.

*Prueba de aceptación:*

- Se muestran la fecha, el nombre, la ubicación, la duración (en minutos) y los puntos totales de cada entrenamiento del cliente.
- Solo aparecen entrenamientos del cliente consultado, en orden cronológico (del más antiguo al más reciente).
- La duración es el tiempo entre el inicio de la primera serie y el final de la última.
- Los puntos totales coinciden con la suma de los puntos de sus series.

##### RF-2.2. Entrenamientos de un periodo con un mínimo de puntos

Como Administrador, 
quiero listar los entrenamientos realizados entre dos fechas que alcanzan al menos un número de puntos, con su cliente, número de series y puntos, 
para localizar las sesiones más destacadas.

*Prueba de aceptación:*

- Se muestran los entrenamientos con fecha entre las dos fechas indicadas (ambas incluidas) y con al menos X puntos.
- Un entrenamiento con exactamente X puntos aparece; con 0,01 puntos menos, no.
- Cada fila muestra el nombre del cliente, la fecha, el nombre del entrenamiento, el número de series y los puntos.
- El orden es de mayor a menor puntos.

##### RF-2.3. Resumen mensual de un cliente

Como Cliente, 
quiero ver, mes a mes, cuántos entrenamientos hice, los puntos conseguidos, la media de puntos por serie y mi mejor serie 
para comprobar mi evolución.

*Prueba de aceptación:*

- Hay una fila por cada mes en el que el cliente entrenó, con año, mes, número de entrenamientos, puntos, media de puntos por serie (2 decimales) y puntos de su mejor serie.
- Los meses sin entrenamientos no aparecen.
- Las filas están en orden cronológico.

##### RF-2.4. Entrenamiento más productivo de cada cliente

Como Administrador, 
quiero ver, para cada cliente que ha entrenado, su entrenamiento con más puntos, 
para reconocer sus mejores sesiones.

*Prueba de aceptación:*

- Hay una fila por cada cliente con entrenamientos, con la fecha, el nombre y los puntos de su mejor entrenamiento; si hay empate, aparecen todos los empatados.
- Los clientes sin entrenamientos no aparecen.
- El orden es de mayor a menor puntos.

#### RG-3 · Gestión de ejercicios

##### RF-3.1. Catálogo de ejercicios filtrable

Como Cliente, 
quiero consultar el catálogo de ejercicios, filtrándolo por grupo muscular y por texto, 
para seleccionar los ejercicios que incluiré en mis series.

*Prueba de aceptación:*

- Sin filtros se muestran todos los ejercicios con su nombre y su grupo muscular.
- Al filtrar por un grupo (PECHO, BRAZO, PIERNA o ESPALDA) solo aparecen ejercicios de ese grupo.
- Al escribir un texto aparecen los ejercicios cuyo nombre lo contiene, sin distinguir mayúsculas de minúsculas.
- El orden es por grupo muscular y nombre.

##### RF-3.2. Ejercicios más realizados

Como Administrador,
quiero ver los 5 ejercicios con más series registradas y cuántos clientes distintos los han realizado, 
para decidir qué ejercicios potenciar en el catálogo.

*Prueba de aceptación:*

- Se muestran como máximo 5 filas con el nombre, el grupo muscular, el número de series y el número de clientes distintos.
- Un cliente que hizo el ejercicio varias veces cuenta una sola vez en la columna de clientes.
- El orden es de mayor a menor número de series.

##### RF-3.3. Ejercicios nunca realizados

Como Administrador, 
quiero listar los ejercicios del catálogo que nadie ha realizado nunca, 
para depurar el catálogo.

*Prueba de aceptación:*

- Solo aparecen ejercicios sin ninguna serie registrada; un ejercicio con una única serie no aparece.
- Si todavía no hay series en el sistema, aparecen todos los ejercicios.

##### RF-3.4. Estadísticas de carga por ejercicio

Como Administrador,
quiero ver el peso mínimo, medio y máximo de cada ejercicio con al menos 10 series registradas, 
para valorar las cargas habituales y revisar los límites de la regla RN-06.

*Prueba de aceptación:*

- Para cada ejercicio con 10 o más series se muestran el número de series, el peso mínimo, el peso medio (2 decimales) y el peso máximo.
- Los ejercicios con menos de 10 series no aparecen.
- El orden es de mayor a menor peso medio.

#### RG-4 · Gestión de series de ejercicio

##### RF-4.1. Desglose de las series de un entrenamiento

Como Cliente,
quiero consultar el desglose de las series de un entrenamiento concreto, 
para revisar el detalle de repeticiones, cargas y puntos conseguidos en cada ejercicio.

*Prueba de aceptación:*

- Para el entrenamiento del cliente en la fecha elegida se muestran, de cada serie, la hora de inicio, la hora de fin, el ejercicio, su grupo muscular, las repeticiones, el peso y los puntos.
- Los puntos de cada serie son sus repeticiones multiplicadas por su peso.
- Las series aparecen ordenadas por hora de inicio.

##### RF-4.2. Récord personal de un cliente en cada ejercicio

Como Cliente, 
quiero ver mi peso máximo y mi mejor serie en cada ejercicio que he realizado,
para conocer mis récords personales.

*Prueba de aceptación:*

- Hay una fila por cada ejercicio realizado por el cliente, con su peso máximo y los puntos de su mejor serie.
- Los ejercicios que el cliente no ha realizado no aparecen.
- El orden es de mayor a menor peso máximo.

##### RF-4.3. Evolución del peso de un cliente en un ejercicio

Como Cliente, 
quiero ver cronológicamente las series que he hecho de un ejercicio, 
para comprobar cómo evoluciona mi peso.

*Prueba de aceptación:*

- Se muestran la fecha, las repeticiones, el peso y los puntos de cada serie del cliente en ese ejercicio, en orden cronológico.
- No aparecen series de otros ejercicios ni de otros clientes.

##### RF-4.4. Las 10 series con más puntos

Como Cliente, 
quiero ver las 10 series con más puntos de toda la plataforma y su diferencia con la media, 
para motivarme con marcas de referencia.

*Prueba de aceptación:*

- Se muestran como máximo 10 filas, de mayor a menor puntos, con el cliente, el ejercicio, la fecha, las repeticiones, el peso y los puntos.
- La diferencia con la media es la resta entre los puntos de la serie y la media de puntos de todas las series (2 decimales); una serie con puntos iguales a la media tendría diferencia 0.

#### RG-5 · Gestión de clasificaciones

##### RF-5.1. Clasificaciones con su número de participantes y sus puntos

Como Cliente, 
quiero listar las clasificaciones que tienen al menos 2 participantes con su número de participantes, su media de puntos y los puntos del mejor, 
para elegir con cuáles compararme.

*Prueba de aceptación:*

- Solo aparecen clasificaciones con al menos 2 participantes.
- Para cada una se muestran el nombre, el número de participantes, la media de puntos totales (2 decimales) y los puntos del mejor participante.
- El orden es de mayor a menor número de participantes y, a igualdad, por nombre.

##### RF-5.2. Ranking de una clasificación

Como Cliente, 
quiero consultar la tabla de una clasificación ordenada por puntos totales, 
para comparar mi rendimiento global con el de otros clientes o amigos.

*Prueba de aceptación:*

- Se muestran la posición, el nombre y los puntos totales de los participantes de la clasificación seleccionada.
- Se cumple la regla RN-08: el orden es de mayor a menor puntos y, a igualdad, por nombre.
- Los clientes con los mismos puntos comparten posición y la siguiente se salta (1, 2, 2, 4).
- Un participante sin series aparece con 0 puntos.

##### RF-5.3. Mis clasificaciones y mi posición

Como Cliente,
quiero ver en qué clasificaciones participo, mi posición en cada una y cuántos participantes tiene, 
para saber cómo voy frente a mis amigos.

*Prueba de aceptación:*

- Para el cliente se muestra cada clasificación en la que participa, su posición y el número de participantes.
- Si el cliente no participa en ninguna clasificación, no se muestra ninguna fila.
- El orden es por posición y, a igualdad, por nombre de la clasificación.

##### RF-5.4. Líder de cada clasificación

Como Cliente, 
quiero ver quién lidera cada clasificación y con cuántos puntos, 
para saber a quién tengo que superar.

*Prueba de aceptación:*

- Hay una fila por clasificación con el nombre del líder y sus puntos totales.
- Si dos participantes empatan en cabeza, aparecen los dos.
- El orden es por nombre de la clasificación.

### 4.5. Requisitos no funcionales

Cada requisito no funcional pertenece a una categoría y tiene una prueba de aceptación medible: un valor concreto que se puede comprobar.

#### RNF-1. Rendimiento · tiempo de respuesta de la clasificación

Como Cliente, 
quiero que la tabla de clasificación se cargue en menos de 1 segundo, 
para comparar mis puntos con otros usuarios sin demoras ni interrupciones.

*Prueba de aceptación:*

- Con 10.000 clientes y al menos 480.000 series cargados en la base de datos, la consulta de la clasificación (RF-5.2) tarda menos de 1 segundo en el 95 % de 100 ejecuciones consecutivas, medido en el servidor de base de datos.

#### RNF-2. Disponibilidad · servicio accesible a cualquier hora

Como Cliente,
quiero que la aplicación esté disponible el 99,9 % del tiempo, 
para poder registrar mis entrenamientos en el gimnasio a cualquier hora del día.

*Prueba de aceptación:*

- Una sonda de monitorización consulta el servicio cada minuto: en un mes natural, el tiempo acumulado de indisponibilidad no supera los 43,8 minutos (0,1 % de 30,4 días).

#### RNF-3. Usabilidad · registro rápido de una serie

Como Cliente, 
quiero registrar una serie con pocas pulsaciones, 
para no perder tiempo entre una serie y la siguiente.

*Prueba de aceptación:*

- En una prueba con 10 usuarios que no conocen la aplicación, al menos 9 completan el registro de una serie (ejercicio, repeticiones y peso) en menos de 30 segundos y con un máximo de 5 pulsaciones.

#### RNF-4. Seguridad · acceso por rol y datos personales

Como Administrador, 
quiero que solo los administradores autenticados puedan ver los listados de usuarios y que las comunicaciones viajen cifradas,
para proteger los datos personales (email y fecha de nacimiento) conforme al RGPD.

*Prueba de aceptación:*

- En 20 peticiones a los listados de clientes (RF-1.1, RF-1.2 y RF-1.4) realizadas sin autenticar o con rol Cliente, el 100 % es rechazado.
- Todas las comunicaciones con el servidor usan HTTPS con TLS 1.2 o superior, comprobado con un analizador de configuración TLS.

### 4.6. Pruebas de aceptación de las reglas de negocio

Cada regla de negocio tiene casos válidos (deben aceptarse) y no válidos (deben rechazarse), incluidos los valores límite. Todos los casos se han ejecutado sobre la base de datos del tercer entregable y dan el resultado esperado. Los scripts se ejecutan en el orden 1, 2, 4, 5 y 3 (el script 3 se deja para el final para que las consultas y los cursores muestren los datos del poblado). Las reglas RN-02, RN-04, RN-07 y la primera parte de RN-09 se cumplen con restricciones `UNIQUE` y `CHECK` del script 1; RN-01, RN-03, RN-05, RN-06, RN-09 (solapamiento), RN-10, RN-12, la jerarquía y la composición Entrenamiento–SerieEjercicio, con los triggers del script 4; RN-08 y RN-11, con la función `fn_nivel_progreso` del script 2 y las vistas `vwRanking` y `vwProgresoMuscular` del script 3. Al final de los scripts 1 y 4 hay sentencias de prueba comentadas que provocan cada error; se ejecutan una a una después de cargar los datos del script 5. Los casos de los límites de las fechas se expresan respecto a una fecha de referencia (en los ejemplos, hoy es el 14/12/2026).

#### RN-01. Edad permitida de registro

| Prueba | Situación y acción | Resultado esperado |
|:-------|:-------------------|:-------------------|
| P-RN01-1 | Un visitante se registra con fecha de nacimiento hace exactamente 15 años (14/12/2011). | **Aceptado** |
| P-RN01-2 | Se registra con fecha de nacimiento 15/12/2011 (cumple 15 años mañana, tiene 14). | **Rechazado** (RN-01) |
| P-RN01-3 | Se registra con fecha de nacimiento 15/12/1955 (cumple 71 años mañana, tiene 70). | **Aceptado** |
| P-RN01-4 | Se registra con fecha de nacimiento 14/12/1955 (hace exactamente 71 años). | **Rechazado** (RN-01) |
| P-RN01-5 | Se registra con 30 años. | **Aceptado** |
| P-RN01-6 | Un cliente ya registrado modifica su fecha de nacimiento y pasa a tener 10 años. | **Rechazado** (RN-01) |

#### RN-02. Longitud mínima de la contraseña

| Prueba | Situación y acción | Resultado esperado |
|:-------|:-------------------|:-------------------|
| P-RN02-1 | Contraseña `Abcdefgh1` (9 caracteres). | **Aceptada** |
| P-RN02-2 | Contraseña `Abcdefg1` (8 caracteres). | **Rechazada** |
| P-RN02-3 | Contraseña `Abcdefghi` (9 letras, sin números): la regla solo limita la longitud. | **Aceptada** |
| P-RN02-4 | Contraseña `12345678` (8 caracteres). | **Rechazada** |

#### RN-03. Límite diario de puntos

Cliente A y cliente B. El día D1 es el 10/11/2026 y el día D2 es el 14/11/2026.

| Prueba | Situación y acción | Resultado esperado |
|:-------|:-------------------|:-------------------|
| P-RN03-1 | A registra el día D1 una serie de Sentadilla de 100 repeticiones × 190 kg (19.000 puntos). | **Aceptada** |
| P-RN03-2 | A añade el mismo día Press banca 10 × 100 kg (1.000 puntos): el total del día es 20.000. | **Aceptada** (límite exacto) |
| P-RN03-3 | A añade el mismo día Remo con barra 1 × 1 kg: el total sería 20.001. | **Rechazada** (RN-03) |
| P-RN03-4 | B (otro cliente) registra el día D1 una serie de 19.000 puntos. | **Aceptada** (el límite es por cliente) |
| P-RN03-5 | A registra el día D2 una serie de Remo con barra de 100 × 190 kg (19.000 puntos). | **Aceptada** (el límite es por día) |
| P-RN03-6 | A añade el día D2 Curl martillo 10 × 110 kg (1.100 puntos): el total sería 20.100. | **Rechazada** (RN-03) |
| P-RN03-7 | A modifica una serie existente de forma que el total de su día pase de 20.000. | **Rechazada** (RN-03) |

#### RN-04. Límite diario de entrenamientos

| Prueba | Situación y acción | Resultado esperado |
|:-------|:-------------------|:-------------------|
| P-RN04-1 | Un cliente sin entrenamientos crea uno el 01/10/2026. | **Aceptado** |
| P-RN04-2 | El mismo cliente crea otro el 01/10/2026. | **Rechazado** (entrada duplicada cliente-fecha) |
| P-RN04-3 | El mismo cliente crea otro el 02/10/2026. | **Aceptado** |
| P-RN04-4 | Otro cliente crea uno el 01/10/2026. | **Aceptado** |

#### RN-05. Descanso entre series del mismo ejercicio

El cliente C1 tiene entrenamientos los días 02/11, 03/11, 04/11 y 05/11 de 2026. El cliente C2 tiene uno el 04/11.

| Prueba | Situación y acción | Resultado esperado |
|:-------|:-------------------|:-------------------|
| P-RN05-1 | C1 registra Press banca el 02/11. | **Aceptada** |
| P-RN05-2 | C1 añade otra serie de Press banca el mismo 02/11 (0 días de diferencia). | **Rechazada** (RN-05) |
| P-RN05-3 | C1 registra Press banca el 04/11 (2 días después del 02/11). | **Rechazada** (RN-05) |
| P-RN05-4 | C1 registra Press banca el 05/11 (3 días después del 02/11). | **Aceptada** |
| P-RN05-5 | C1 registra Remo con barra el 04/11 (otro ejercicio). | **Aceptada** |
| P-RN05-6 | C2 registra Press banca el 04/11 (otro cliente). | **Aceptada** |
| P-RN05-7 | C1 intenta registrar Press banca el 03/11, a 1 día del 02/11 y a 2 del 05/11. | **Rechazada** (RN-05) |
| P-RN05-8 | C1 modifica la serie del 04/11 para que pase a ser de Press banca. | **Rechazada** (RN-05) |

#### RN-06. Límite de incremento de peso

| Prueba | Situación y acción | Resultado esperado |
|:-------|:-------------------|:-------------------|
| P-RN06-1 | D1 registra Press banca 10 × 100 kg el 10/10/2026 (primer registro del ejercicio). | **Aceptada** |
| P-RN06-2 | D1 registra Press banca 5 × 201 kg el 20/10/2026 (máximo del último mes: 100 kg; 201 > 200). | **Rechazada** (RN-06) |
| P-RN06-3 | D1 registra Press banca 5 × 200 kg el 20/10/2026 (justo el doble). | **Aceptada** |
| P-RN06-4 | D1 registra Sentadilla 5 × 300 kg el 20/10/2026 (ejercicio sin historial: no hay límite). | **Aceptada** |
| P-RN06-5 | D2 hizo Remo con barra con 100 kg el 10/10/2026 y registra 5 × 250 kg el 10/11/2026 (exactamente un mes después: la serie del 10/10 aún cuenta). | **Rechazada** (RN-06) |
| P-RN06-6 | D2 registra Remo con barra 5 × 250 kg el 11/11/2026 (un mes y un día después: la serie del 10/10 ya no cuenta). | **Aceptada** |
| P-RN06-7 | Un cliente modifica el peso de una serie de 60 kg a 125 kg cuando su máximo del último mes en ese ejercicio es 60 kg. | **Rechazada** (RN-06) |

#### RN-07. Valores positivos

| Prueba | Situación y acción | Resultado esperado |
|:-------|:-------------------|:-------------------|
| P-RN07-1 | Serie con 0 repeticiones. | **Rechazada** |
| P-RN07-2 | Serie con −5 repeticiones. | **Rechazada** |
| P-RN07-3 | Serie con peso 0 kg. | **Rechazada** |
| P-RN07-4 | Serie con peso −20 kg. | **Rechazada** |
| P-RN07-5 | Serie de 1 repetición con 0,5 kg. | **Aceptada** |

#### RN-08. Criterio de ordenación de las clasificaciones

| Prueba | Situación y acción | Resultado esperado |
|:-------|:-------------------|:-------------------|
| P-RN08-1 | Clasificación con A (3.000 puntos), B (2.000) y F (1.000). | Orden: 1.º A, 2.º B, 3.º F |
| P-RN08-2 | Clasificación con A (3.000), B (2.000), C (2.000), D (1.500) y E (0). | Posiciones: A 1, B 2, C 2, D 4, E 5 (B y C empatan y comparten posición; la siguiente se salta) |
| P-RN08-3 | Un participante sin ninguna serie. | Aparece con 0 puntos al final |

#### RN-09. Coherencia temporal de las series

El entrenamiento ya tiene una serie de 18:00 a 18:10.

| Prueba | Situación y acción | Resultado esperado |
|:-------|:-------------------|:-------------------|
| P-RN09-1 | Nueva serie de 18:05 a 18:15 (solape parcial). | **Rechazada** (RN-09) |
| P-RN09-2 | Nueva serie de 18:10 a 18:20 (empieza justo cuando termina la anterior). | **Aceptada** |
| P-RN09-3 | Nueva serie de 17:50 a 18:00 (termina justo cuando empieza la existente). | **Aceptada** |
| P-RN09-4 | Nueva serie de 18:02 a 18:08 (contenida en la existente). | **Rechazada** (RN-09) |
| P-RN09-5 | Nueva serie de 19:00 a 19:00 (hora de fin igual a la de inicio). | **Rechazada** |
| P-RN09-6 | Nueva serie de 19:10 a 19:00 (hora de fin anterior a la de inicio). | **Rechazada** |
| P-RN09-7 | Se modifica una serie para moverla a un horario que solapa con otra del mismo entrenamiento. | **Rechazada** (RN-09) |

#### RN-10. Entrenamientos no futuros

| Prueba | Situación y acción | Resultado esperado |
|:-------|:-------------------|:-------------------|
| P-RN10-1 | Se crea un entrenamiento con la fecha de hoy. | **Aceptado** |
| P-RN10-2 | Se crea un entrenamiento con la fecha de mañana. | **Rechazado** (RN-10) |
| P-RN10-3 | Se crea un entrenamiento con la fecha de ayer. | **Aceptado** |

#### RN-11. Niveles de color del progreso muscular

| Prueba | Puntos en el grupo muscular | Nivel esperado |
|:-------|:----------------------------|:---------------|
| P-RN11-1 | 0 | GRIS |
| P-RN11-2 | 2.999,99 | GRIS |
| P-RN11-3 | 3.000 | VERDE |
| P-RN11-4 | 9.999,99 | VERDE |
| P-RN11-5 | 10.000 | AZUL |
| P-RN11-6 | 24.999,99 | AZUL |
| P-RN11-7 | 25.000 | MORADO |
| P-RN11-8 | 49.999,99 | MORADO |
| P-RN11-9 | 50.000 | DORADO |
| P-RN11-10 | 120.000 | DORADO |

#### RN-12. Entrenamiento inmutable

| Prueba | Situación y acción | Resultado esperado |
|:-------|:-------------------|:-------------------|
| P-RN12-1 | Se cambia la fecha de un entrenamiento registrado. | **Rechazado** (RN-12) |
| P-RN12-2 | Se asigna un entrenamiento registrado a otro cliente. | **Rechazado** (RN-12) |
| P-RN12-3 | Se cambian el nombre y la ubicación de un entrenamiento registrado. | **Aceptado** |

#### Restricciones de la jerarquía de usuarios

| Prueba | Situación y acción | Resultado esperado |
|:-------|:-------------------|:-------------------|
| P-JER-1 | Se registra como cliente a un usuario que ya es administrador. | **Rechazado** (un usuario no puede ser las dos cosas) |
| P-JER-2 | Se registra como administrador a un usuario que ya es cliente. | **Rechazado** |
| P-JER-3 | Se registra un usuario con un email que ya existe. | **Rechazado** (email único) |

#### Composición Entrenamiento–SerieEjercicio (1..*)

| Prueba | Situación y acción | Resultado esperado |
|:-------|:-------------------|:-------------------|
| P-COM-1 | Se crea un entrenamiento junto con su primera serie. | **Aceptado** |
| P-COM-2 | Se crea un entrenamiento cuya primera serie incumple una regla (por ejemplo RN-06). | **Rechazado** (no se guarda ni el entrenamiento ni la serie) |
| P-COM-3 | Se borra una serie de un entrenamiento que tiene varias. | **Aceptado** |
| P-COM-4 | Se borra la única serie de un entrenamiento. | **Rechazado** |
| P-COM-5 | Se mueve la única serie de un entrenamiento a otro entrenamiento. | **Rechazado** |
| P-COM-6 | Se borra un entrenamiento. | **Aceptado** (se borran también sus series) |


## 5. Modelo conceptual

### 5.1. Diagrama de clases UML

![Modelo conceptual de GymRank](modelo_conceptual.png)


### 5.2. Escenarios de prueba

Cada escenario se describe con un texto y un diagrama de objetos UML. Los objetos en verde son válidos y los de color rojo violan la restricción indicada. Todos los escenarios suponen que la fecha actual es el 14/12/2026.

#### Escenario 0. Situación base válida

Ana Pérez (nacida el 12/04/1999, 27 años) tiene dos entrenamientos. «Empuje A» (02/11/2026) contiene dos series, Press banca (10 repeticiones × 60 kg = 600 puntos) y Aperturas con mancuernas (12 × 14 kg = 168 puntos), y dura 18 minutos y suma 768 puntos. «Tracción A» (04/11/2026) contiene una serie de Remo con barra (10 × 60 kg = 600 puntos) y dura 9 minutos. Los puntos totales de Ana son 1.368. Ana y Luis García participan en la clasificación «Amigos de Triana». Todas las restricciones se cumplen.

#### Escenario 1. Registro de usuarios (RN-01, RN-02 y jerarquía)

Cuatro intentos de registro el 14/12/2026. c1 nació el 14/12/2011 (15 años justos) y su contraseña tiene 9 caracteres: es válido. c2 nació el 15/12/2011 y le faltan 364 días para cumplir 15 años: viola RN-01. **c3** tiene una contraseña de 8 caracteres: viola RN-02. u4 sería a la vez Cliente y Administrador: viola `{disjunta}`. Además, **laura** es un Administrador válido.

#### Escenario 2. Entrenamientos de un cliente (RN-04, RN-10 y RN-12)

Ana ya tiene el entrenamiento e1 del 02/11/2026. Un segundo entrenamiento e2 el mismo día viola RN-04. El entrenamiento e3 del 03/11/2026 es válido (otro día). El entrenamiento e4 del 15/12/2026 está en el futuro y viola RN-10. Además, una vez registrado e1 no se puede cambiar su fecha ni su cliente (RN-12), solo su nombre y su ubicación.


#### Escenario 3. Límite diario de 20.000 puntos (RN-03)

El día 10/11/2026 un cliente registra una serie de Sentadilla de 100 × 190 kg (19.000 puntos) y otra de Press banca de 10 × 100 kg (1.000 puntos): suma 20.000, el límite exacto, y es válido. Una tercera serie de Remo con barra de 1 × 1 kg (1 punto) llevaría el día a 20.001 y viola RN-03.


#### Escenario 4. Descanso de 3 días (RN-05)

Ana hace Press banca el 02/11/2026 (serie sA, válida). Repetirlo el 04/11/2026 (sB) viola RN-05 porque solo han pasado 2 días. Hacerlo el 05/11/2026 (sC) es válido porque han pasado 3 días.


#### Escenario 5. Incremento máximo de peso (RN-06)

Ana y Luis levantan 100 kg en Press banca el 10/10/2026. El 20/10/2026 Ana sube a 200 kg (exactamente el doble del máximo del último mes) y es válido. Luis sube a 201 kg y viola RN-06.


#### Escenario 6. Series de un entrenamiento (RN-07 y RN-09)

En el entrenamiento del 10/11/2026, s1 (18:00-18:10) es válida y s2 (18:10-18:20) también, porque empieza justo cuando termina s1. La serie s3 (18:15-18:25) se solapa con s2 y viola RN-09. La serie s4 tiene 0 repeticiones y viola RN-07. La serie s5 termina (18:45) antes de empezar (18:50) y viola RN-09.


#### Escenario 7. Clasificación ordenada y niveles de color (RN-08 y RN-11)

La clasificación «Amigos de Triana» reúne a Luis García (67.114 puntos), Ana Pérez (34.356) y Lucía Fernández (15.294) y se muestra en ese orden (1.º, 2.ª y 3.ª). El progreso muscular de Luis en PIERNA (53.520 puntos) es DORADO y en ESPALDA (10.860) es AZUL; el de Ana en PIERNA (30.120) es MORADO, según los umbrales de RN-11. Son los datos del script 5 de poblado.


---

## 6. Matrices de trazabilidad

Las matrices relacionan los requisitos con los elementos del modelo conceptual (apartado 5): clases y enumeraciones, asociaciones y restricciones. Una 'X' indica que el elemento del modelo representa o implementa el requisito.

**Leyenda de columnas.** Clases: 'Usu' Usuario, 'Cl' Cliente, 'Adm' Administrador, 'Ent' Entrenamiento, 'Ser' SerieEjercicio, 'Eje' Ejercicio, 'Cla' Clasificación, 'Pro' ProgresoMuscular; enumeraciones: 'GM' GrupoMuscular, 'NP' NivelProgreso. Asociaciones: 'Gen' generalización Usuario ← Cliente/Administrador, 'rea' realiza, 'con' contiene, 'cor' corresponde a, 'par' participa en, 'tie' tiene.

### 6.1. Requisitos de información y elementos del modelo conceptual

| Requisito | Usu | Cli | Adm | Ent | Ser | Eje | Cla | Pro | GM | NP | Gen | rea | con | cor | par | tie |
|:--|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|
| RI-1 | X | X | X |  |  |  |  | X | X | X | X | X |  |  | X | X |
| RI-2 |  |  |  | X |  |  |  |  |  |  |  | X | X |  |  |  |
| RI-3 |  |  |  |  |  | X |  |  | X |  |  |  |  | X |  |  |
| RI-4 |  |  |  |  | X |  |  |  |  |  |  |  | X | X |  |  |
| RI-5 |  |  |  |  |  |  | X |  |  |  |  |  |  |  | X |  |

### 6.2. Reglas de negocio, elementos del modelo conceptual y restricciones UML

La última columna indica la restricción del diagrama de clases que expresa la regla (apartado 5.1). La fila J-1 corresponde a la restricción `{disjunta, completa}` de la jerarquía de usuarios.

| Regla | Usu | Cli | Adm | Ent | Ser | Eje | Cla | Pro | GM | NP | Gen | rea | con | cor | par | tie | Restricción UML |
|:--|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:--|
| RN-01 |  | X |  |  |  |  |  |  |  |  |  |  |  |  |  |  | R-01 `{RN-01}` |
| RN-02 | X |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  | R-02 `{RN-02}` |
| RN-03 |  | X |  | X | X |  |  |  |  |  |  | X | X |  |  |  | R-03 `{RN-03}` |
| RN-04 |  | X |  | X |  |  |  |  |  |  |  | X |  |  |  |  | R-04 `{RN-04}` |
| RN-05 |  | X |  | X | X | X |  |  |  |  |  | X | X | X |  |  | R-05 `{RN-05}` |
| RN-06 |  | X |  | X | X | X |  |  |  |  |  | X | X | X |  |  | R-06 `{RN-06}` |
| RN-07 |  |  |  |  | X |  |  |  |  |  |  |  |  |  |  |  | R-07 `{RN-07}` |
| RN-08 |  | X |  |  |  |  | X |  |  |  |  |  |  |  | X |  | R-08 `{RN-08}` |
| RN-09 |  |  |  | X | X |  |  |  |  |  |  |  | X |  |  |  | R-09 `{RN-09}` |
| RN-10 |  |  |  | X |  |  |  |  |  |  |  |  |  |  |  |  | R-10 `{RN-10}` |
| RN-11 |  |  |  |  | X | X |  | X | X | X |  |  |  | X |  | X | R-11 `{RN-11}` |
| RN-12 |  | X |  | X |  |  |  |  |  |  |  | X |  |  |  |  | R-12 `{RN-12}` |
| J-1 | X | X | X |  |  |  |  |  |  |  | X |  |  |  |  |  | R-J `{disjunta, completa}` |

### 6.3. Requisitos funcionales y elementos del modelo conceptual

| Requisito | Usu | Cli | Adm | Ent | Ser | Eje | Cla | Pro | GM | NP | Gen | rea | con | cor | par | tie |
|:--|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|
| RF-1.1 | X | X |  | X | X |  |  |  |  |  | X | X | X |  |  |  |
| RF-1.2 |  | X |  | X | X |  |  |  |  |  |  | X | X |  |  |  |
| RF-1.3 |  | X |  | X | X | X |  | X | X | X |  | X | X | X |  | X |
| RF-1.4 | X | X |  | X |  |  |  |  |  |  | X | X |  |  |  |  |
| RF-1.5 | X | X |  | X | X | X |  |  | X |  | X | X | X | X |  |  |
| RF-2.1 |  | X |  | X | X |  |  |  |  |  |  | X | X |  |  |  |
| RF-2.2 | X | X |  | X | X |  |  |  |  |  | X | X | X |  |  |  |
| RF-2.3 | X | X |  | X | X |  |  |  |  |  | X | X | X |  |  |  |
| RF-2.4 | X | X |  | X | X |  |  |  |  |  | X | X | X |  |  |  |
| RF-3.1 |  |  |  |  |  | X |  |  | X |  |  |  |  |  |  |  |
| RF-3.2 |  | X |  | X | X | X |  |  |  |  |  | X | X | X |  |  |
| RF-3.3 |  |  |  |  | X | X |  |  |  |  |  |  |  | X |  |  |
| RF-3.4 |  |  |  |  | X | X |  |  |  |  |  |  |  | X |  |  |
| RF-4.1 | X | X |  | X | X | X |  |  | X |  | X | X | X | X |  |  |
| RF-4.2 | X | X |  | X | X | X |  |  | X |  | X | X | X | X |  |  |
| RF-4.3 | X | X |  | X | X | X |  |  |  |  | X | X | X | X |  |  |
| RF-4.4 | X | X |  | X | X | X |  |  |  |  | X | X | X | X |  |  |
| RF-5.1 |  | X |  | X | X |  | X |  |  |  |  | X | X |  | X |  |
| RF-5.2 | X | X |  | X | X |  | X |  |  |  | X | X | X |  | X |  |
| RF-5.3 | X | X |  | X | X |  | X |  |  |  | X | X | X |  | X |  |
| RF-5.4 | X | X |  | X | X |  | X |  |  |  | X | X | X |  | X |  |


## 7. Modelo relacional en 3FN

El modelo relacional se obtiene aplicando al modelo conceptual (apartado 5) las reglas de transformación: cada clase da lugar a una relación, las asociaciones uno a muchos se convierten en claves ajenas, la asociación muchos a muchos se convierte en una relación propia y la jerarquía se transforma según la estrategia justificada en el apartado 7.1.

### Relaciones obtenidas

Notación: 'PK' = clave primaria; 'AK' = clave alternativa (única); 'FK' = clave ajena. Cada relación corresponde a una tabla del script 1 (por ejemplo, USUARIOS es la tabla `Usuarios` y SERIESEJERCICIO, `SeriesEjercicio`).

```
USUARIOS (idUsuario, email, contrasena, nombre)
    PK: idUsuario
    AK: email

CLIENTES (idCliente, fechaNacimiento)
    PK: idCliente
    FK: idCliente -> USUARIOS(idUsuario)

ADMINISTRADORES (idAdministrador)
    PK: idAdministrador
    FK: idAdministrador -> USUARIOS(idUsuario)

EJERCICIOS (idEjercicio, nombre, grupoMuscular)
    PK: idEjercicio
    AK: nombre

ENTRENAMIENTOS (idEntrenamiento, idCliente, nombre, fecha, ubicacion)
    PK: idEntrenamiento
    AK: (idCliente, fecha)                                   -- RN-04
    FK: idCliente -> CLIENTES(idCliente)

SERIESEJERCICIO (idSerie, idEntrenamiento, idEjercicio, repeticiones, peso, horaInicio, horaFin, puntosObtenidos)
    PK: idSerie
    FK: idEntrenamiento -> ENTRENAMIENTOS(idEntrenamiento)   -- borrado en cascada (composición)
    FK: idEjercicio -> EJERCICIOS(idEjercicio)
    puntosObtenidos = repeticiones * peso                    -- columna generada

CLASIFICACIONES (idClasificacion, nombre)
    PK: idClasificacion
    AK: nombre

PARTICIPACIONES (idClasificacion, idCliente)
    PK: {idClasificacion,idCliente}
    FK: idClasificacion -> CLASIFICACIONES(idClasificacion)
    FK: idCliente -> CLIENTES(idCliente)
```

### Justificación de la tercera forma normal

| Relación | Dependencias funcionales | Conclusión |
|:---------|:-------------------------|:-----------|
| USUARIOS | `idUsuario → email, contrasena, nombre` y `email → idUsuario, contrasena, nombre` | Las claves candidatas son `idUsuario` y `email`; no hay dependencias entre atributos no clave. **3FN (y BCNF).** |
| CLIENTES | `idCliente → fechaNacimiento` | **3FN.** |
| ADMINISTRADORES | Sin atributos no clave | **3FN.** |
| EJERCICIOS | `idEjercicio → nombre, grupoMuscular` y `nombre → idEjercicio, grupoMuscular` | `nombre` es clave candidata, así que `nombre → grupoMuscular` no es una dependencia transitiva. **3FN.** |
| ENTRENAMIENTOS | `idEntrenamiento → idCliente, nombre, fecha, ubicacion` y `(idCliente, fecha) → idEntrenamiento` (RN-04) | Las dos claves candidatas determinan al resto. **3FN (y BCNF).** |
| SERIESEJERCICIO | `idSerie → idEntrenamiento, idEjercicio, repeticiones, peso, horaInicio, horaFin, puntosObtenidos` | Existe la dependencia `repeticiones, peso → puntosObtenidos` entre atributos no clave. Por eso `puntosObtenidos` se declara **columna generada**: la calcula y mantiene el propio SGBD y no puede quedar inconsistente. Una 3FN estricta se obtendría eliminándola y calculando `repeticiones × peso` en las consultas. |
| CLASIFICACIONES | `idClasificacion → nombre` y `nombre → idClasificacion` | **3FN.** |
| PARTICIPACIONES | Sin atributos no clave | **3FN.** |

Todos los atributos son atómicos (primera forma normal). Las relaciones con clave simple cumplen la segunda forma normal y PARTICIPACIONES no tiene atributos no clave. Los atributos derivados (`edad`, `duración`, `puntosTotales` de entrenamientos y de clientes, `puntos` y `nivel` del progreso) no se almacenan, lo que evita redundancias y anomalías de actualización.

### 7.1. Justificación de la estrategia de transformación de jerarquías

Para transformar la jerarquía `{disjunta, completa}` de Usuario (abstracta) en Cliente y Administrador, se han evaluado las tres alternativas habituales:

**Opción A (Una tabla única):** Descartada porque dejaría `fechaNacimiento` nulo en administradores y obligaría a validar mediante *triggers* que solo los clientes registren entrenamientos o participaciones.
**Opción B (Una tabla por subclase):** Descartada porque duplica credenciales (`email`, `contrasena`, `nombre`), complica el *login* al requerir consultar dos tablas e impide garantizar con una única clave que el *email* sea irrepetible en todo el sistema.
**Opción C (Una tabla por clase — Elegida):** Se crean `USUARIOS`, `CLIENTES` y `ADMINISTRADORES`. Evita nulos, mantiene el *email* único en una sola tabla y permite que las claves ajenas de `ENTRENAMIENTOS` y `PARTICIPACIONES` apunten directamente a `CLIENTES`, asegurando por diseño que solo los clientes interactúan con esas entidades.

**Implementación de restricciones en la Opción C:**

**Disyunción:** Los *triggers* `trg_clientes_bi` y `trg_administradores_bi` del script 4 impiden que un mismo usuario exista en ambas subclases.
**Completitud:** Los procedimientos `sp_registrar_cliente` y `sp_registrar_administrador` crean el usuario y su rol en una misma transacción, evitando usuarios sin especialización.

**Composición Entrenamiento–SerieEjercicio (1..\*):** El procedimiento `sp_crear_entrenamiento` crea el entrenamiento y su primera serie en una misma transacción, y los triggers `trg_series_bd` y `trg_series_bu` impiden que un entrenamiento se quede sin series. Al borrar un entrenamiento, sus series se eliminan en cascada (`ON DELETE CASCADE`).

---

## 8. Matriz de trazabilidad MC/SQL

| Restricción del MC | Elemento SQL | Script |
|:--|:--|:--|
| `{único}` email, nombre de Ejercicio y de Clasificación | `UQ_Usuarios_email`, `UQ_Ejercicios_nombre`, `UQ_Clasificaciones_nombre` | 1 |
| `{disjunta}` | `trg_clientes_bi`, `trg_clientes_bu`, `trg_administradores_bi`, `trg_administradores_bu` | 4 |
| `{completa}` | `sp_registrar_cliente`, `sp_registrar_administrador` | 2 |
| Composición contiene 1..\* | `FK_Series_Entrenamientos` (`ON DELETE CASCADE`), `sp_crear_entrenamiento`, `trg_series_bu`, `trg_series_bd` | 1, 2, 4 |
| R-01 `{RN-01}` | `trg_clientes_bi`, `trg_clientes_bu`, `fn_edad` | 2, 4 |
| R-02 `{RN-02}` | `CK_Usuarios_RN02_contrasena` | 1 |
| R-03 `{RN-03}` | `trg_series_bi`, `trg_series_bu` | 4 |
| R-04 `{RN-04}` | `UQ_Entrenamientos_RN04` | 1 |
| R-05 `{RN-05}` | `trg_series_bi`, `trg_series_bu` | 4 |
| R-06 `{RN-06}` | `trg_series_bi`, `trg_series_bu` | 4 |
| R-07 `{RN-07}` | `CK_Series_RN07` | 1 |
| R-08 `{RN-08}` | `vwRanking`, `sp_cursor_ranking` | 3 |
| R-09 `{RN-09}` | `CK_Series_RN09`, `trg_series_bi`, `trg_series_bu` | 1, 4 |
| R-10 `{RN-10}` | `trg_entrenamientos_bi` | 4 |
| R-11 `{RN-11}` | `fn_nivel_progreso`, `fn_puntos_grupo`, `vwProgresoMuscular` | 2, 3 |
| R-12 `{RN-12}` | `trg_entrenamientos_bu` | 4 |
| `/edad`, `/puntosTotales` de Cliente | `fn_edad`, `fn_puntos_cliente`, `vwClientes` | 2, 3 |
| `/duración`, `/puntosTotales` de Entrenamiento | `vwEntrenamientos` | 3 |
| `/puntosObtenidos` de SerieEjercicio | columna generada `puntosObtenidos` | 1 |


---

## Referencias

- Material de la asignatura (Tema 10: Introducción a SQL y Tema 11: SQL Avanzado).
- Documentación de MariaDB: https://mariadb.com/kb/
