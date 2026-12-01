# Sistema Piedras Castillo

Aplicación de escritorio para la gestión de clientes, empleados, cotizaciones, proyectos y materiales de la empresa **Piedras Castillo** (venta e instalación de piedras para cocinas). Desarrollada en **C# (.NET 8)** con **Windows Forms** y **SQL Server**.

## Tabla de contenidos

- [Descripción](#descripción)
- [Tecnologías](#tecnologías)
- [Requisitos previos](#requisitos-previos)
- [Instalación en la computadora remota](#instalación-en-la-computadora-remota)
  - [1. Instalar GitHub](#1-instalar-github)
  - [2. Instalar Git](#2-instalar-git)
  - [3. Clonar el repositorio](#3-clonar-el-repositorio)
  - [4. Configurar SQL Server y la base de datos](#4-configurar-sql-server-y-la-base-de-datos)
  - [5. Abrir el proyecto en Visual Studio](#5-abrir-el-proyecto-en-visual-studio)
- [Estructura del repositorio](#estructura-del-repositorio)
- [Cómo empezar](#cómo-empezar)
- [Convenciones de commit](#convenciones-de-commit)
- [Licencia](#licencia)

## Descripción

El **Sistema Piedras Castillo** es una aplicación de escritorio orientada a la administración integral de la empresa Piedras Castillo, dedicada a la venta e instalación de piedras para cocinas. Permite llevar el control de:

- **Clientes:** registro y seguimiento de clientes.
- **Empleados:** gestión del personal de la empresa.
- **Cotizaciones:** creación y administración de cotizaciones.
- **Proyectos:** seguimiento de proyectos de instalación.
- **Materiales:** inventario de piedras y materiales utilizados.

La aplicación está construida bajo una arquitectura en capas (UI, BLL, DAL, Entities) y se conecta a una base de datos **SQL Server**.

## Tecnologías

| Componente        | Tecnología                                                          |
| ----------------- | ------------------------------------------------------------------- |
| Lenguaje          | C# 12 (.NET 8 LTS)                                                  |
| IDE               | Visual Studio 2022 17.10+ (carga de trabajo *Desarrollo de escritorio .NET*) |
| Base de datos     | SQL Server 2022 / 2025 (Express o superior)                         |
| Cliente SQL       | SQL Server Management Studio (SSMS)                                 |
| Acceso a datos    | Microsoft.Data.SqlClient (ADO.NET) o EF Core 8                      |
| Interfaz          | Windows Forms (WinForms)                                            |

## Requisitos previos

Antes de comenzar, asegúrate de tener (o estar dispuesto a instalar) lo siguiente:

- **Cuenta de GitHub** y, opcionalmente, el cliente **GitHub Desktop**.
- **Git** instalado en tu computadora.
- **SQL Server** (Express o superior) y **SQL Server Management Studio (SSMS)**.
- **Visual Studio 2022** (la edición **Community** es gratuita y aparece con el ícono morado característico asociado a C# / .NET) con la carga de trabajo **"Desarrollo de escritorio .NET"**. Esta carga de trabajo incluye las bibliotecas de **Windows Forms** que el proyecto utiliza para generar los formularios de la aplicación.

## Instalación en la computadora remota

Sigue los pasos en orden para dejar el repositorio y la aplicación listos para usarse en una computadora nueva.

### 1. Instalar GitHub

GitHub es la plataforma donde está alojado este repositorio. Para interactuar con él desde tu computadora:

1. **Crea una cuenta de GitHub** (si aún no tienes una) en: <https://github.com/signup>
2. (Opcional pero recomendado) **Descarga e instala GitHub Desktop**, el cliente gráfico oficial que facilita la gestión de repositorios sin usar la consola: <https://desktop.github.com/>
   - Guía oficial de instalación y configuración: <https://docs.github.com/es/desktop/installing-and-configuring-github-desktop/overview/getting-started-with-github-desktop>
3. Inicia sesión con tu cuenta de GitHub.

> **Nota:** Para este proyecto **no es obligatorio** tener GitHub Desktop; con tener una cuenta y usar **Git** por consola es suficiente. GitHub Desktop se menciona porque simplifica la vida a usuarios sin experiencia previa.

### 2. Instalar Git

Git es el sistema de control de versiones que te permitirá descargar (clonar) el repositorio y mantenerlo sincronizado.

1. Descarga Git para Windows desde el sitio oficial: <https://git-scm.com/download/win>
2. Ejecuta el instalador y deja las opciones por defecto (son suficientes para este proyecto).
   - Guía de instalación oficial: <https://git-scm.com/book/es/v2/Primeros-pasos-Instalaci%C3%B3n-de-Git>
3. Verifica la instalación abriendo una ventana nueva de **cmd** (tecla `Win + R`, escribe `cmd` y presiona `Enter`) y ejecutando:

   ```cmd
   git --version
   ```

   Deberías ver algo como `git version 2.4x.x.windows.x`.

### 3. Clonar el repositorio

Una vez instalado Git, descarga el repositorio a tu computadora:

1. Abre el **cmd** (tecla `Win + R`, escribe `cmd` y presiona `Enter`).
2. Navega hasta la carpeta donde quieres guardar el proyecto, por ejemplo:

   ```cmd
   cd C:\Users\%USERNAME%\Documents
   ```

   > Puedes elegir cualquier otra carpeta; solo recuerda la ruta para los pasos siguientes.

3. Clona el repositorio ejecutando:

   ```cmd
   git clone https://github.com/raul-burga-t/PiedrasCastilloApp.git
   ```

4. Entra a la carpeta del proyecto:

   ```cmd
   cd PiedrasCastilloApp
   ```

   En este punto tendrás una copia completa del repositorio en tu computadora, dentro de la carpeta `PiedrasCastilloApp`.

### 4. Configurar SQL Server y la base de datos

La aplicación requiere una base de datos **SQL Server** para funcionar. Sigue estos pasos para crearla y poblarla:

1. **Abre SQL Server Management Studio (SSMS)** (si no lo tienes, descárgalo e instálalo desde <https://learn.microsoft.com/es-es/sql/ssms/download-sql-server-management-studio-ssms>).
2. Conéctate a tu instancia local de SQL Server (por ejemplo, `localhost` o `(localdb)\MSSQLLocalDB`).
3. En el explorador de archivos de Windows, abre la carpeta **`scripts`** del repositorio que acabas de clonar. Ahí encontrarás, entre otros, los siguientes archivos `.sql`:
   - **`bd_PiedrasCastillo.sql`** — crea la estructura completa de la base de datos (tablas, relaciones, restricciones, etc.).
   - **`01_poblacion.sql`** — contiene los registros (datos) que poblarán la base de datos.
4. **Crea la base de datos ejecutando `bd_PiedrasCastillo.sql`:**
   - En SSMS, abre el archivo `scripts\bd_PiedrasCastillo.sql` (Archivo → Abrir → Archivo…, o arrastra el archivo a SSMS).
   - Ejecuta el script con `F5` (o el botón **Execute**). Esto creará la base de datos y todas sus tablas.
5. **Carga los registros ejecutando `01_poblacion.sql`:**
   - Abre el archivo `scripts\01_poblacion.sql` en SSMS.
   - Ejecútalo con `F5`. Esto insertará los datos iniciales (clientes, empleados, materiales, etc.) en las tablas creadas en el paso anterior.
6. Verifica que las tablas tengan datos ejecutando, por ejemplo:

   ```sql
   USE bd_PiedrasCastillo;
   SELECT COUNT(*) FROM Clientes;
   ```

> **Importante:** Ejecuta **primero** `bd_PiedrasCastillo.sql` y **después** `01_poblacion.sql`. El orden es necesario porque el segundo script inserta datos en las tablas que crea el primero.

### 5. Abrir el proyecto en Visual Studio

1. Abre **Visual Studio 2022** (aparece con el ícono morado característico de Microsoft asociado a C# / .NET).
   - Si aún no lo tienes, descárgalo de <https://visualstudio.microsoft.com/es/downloads/> (la edición **Community** es gratuita).
   - Durante la instalación, marca la carga de trabajo **"Desarrollo de escritorio .NET"** (`.NET desktop development`). Esta carga de trabajo instala las bibliotecas de **Windows Forms** que el proyecto necesita para generar los formularios.
2. Abre la solución:
   - **Archivo → Abrir → Proyecto o solución…**
   - Navega hasta la carpeta del repositorio y selecciona `src\PiedrasCastillo.sln`.
3. **Restaura los paquetes NuGet:** clic derecho sobre la solución en el Explorador de soluciones → **Restaurar paquetes NuGet**.
4. **Actualiza la cadena de conexión** a SQL Server en `PiedrasCastillo.DAL/appsettings.json` (ajusta el `Server` y, si aplica, el usuario y la contraseña) para que apunte a la instancia donde creaste la base de datos.
5. **Compila y ejecuta** la solución con `F5` (o el botón ▶).

Si todo está correcto, se abrirá el formulario principal del **Sistema Piedras Castillo**.

## Estructura del repositorio

```
PiedrasCastilloApp/
├── docs/                # Documentación y scripts SQL del proyecto
├── iconos/              # Íconos utilizados por la interfaz
├── scripts/             # Scripts SQL de base de datos y consultas
│   ├── bd_PiedrasCastillo.sql                  # Estructura de la base de datos
│   ├── 01_poblacion.sql                        # Registros iniciales
│   ├── Consultas Básicas - Piedras Castillo.sql
│   └── Consultas_Avanzadas_PiedrasCastillo.sql
└── src/                 # Solución y proyectos (UI, BLL, DAL, Entities)
```

## Cómo empezar

Para desarrolladores que ya tienen el entorno listo, los pasos rápidos son:

1. Clonar el repositorio:

   ```cmd
   git clone https://github.com/raul-burga-t/PiedrasCastilloApp.git
   ```

2. Abrir `src/PiedrasCastillo.sln` en Visual Studio 2022.
3. Restaurar paquetes NuGet (clic derecho en la solución > **Restore NuGet Packages**).
4. Crear la base de datos ejecutando `scripts/bd_PiedrasCastillo.sql` en SSMS.
5. Cargar datos con `scripts/01_poblacion.sql`.
6. Actualizar la cadena de conexión en `PiedrasCastillo.DAL/appsettings.json`.
7. Compilar y ejecutar (`F5`).

## Convenciones de commit

Para mantener un historial ordenado, usa los siguientes prefijos en los mensajes de commit:

| Prefijo    | Uso                                            |
| ---------- | ---------------------------------------------- |
| `feat`     | Nueva funcionalidad                            |
| `fix`      | Corrección de errores                          |
| `docs`     | Cambios en documentación                       |
| `refactor` | Reestructuración sin cambio de comportamiento  |
| `test`     | Pruebas                                        |

Ejemplo:

```
feat: agregar módulo de cotizaciones
fix: corregir cálculo de IGV en reportes
```

## Licencia

Este proyecto se distribuye bajo los términos del archivo `LICENSE` incluido en el repositorio.
