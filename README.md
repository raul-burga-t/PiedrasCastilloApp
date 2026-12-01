\# Sistema Piedras Castillo

Aplicación de escritorio para la gestión de clientes, empleados, cotizaciones,

proyectos y materiales de la empresa Piedras Castillo (venta e instalación de

piedras para cocinas). Desarrollada en C# (.NET 8) con Windows Forms y SQL Server.

\## Tecnologías

\- Lenguaje: C# 12 (.NET 8 LTS)

\- IDE: Visual Studio 2022 17.10+

\- Base de datos: SQL Server 2022 / 2025 (Express o superior)

\- Acceso a datos: Microsoft.Data.SqlClient (ADO.NET) o EF Core 8

\- Interfaz: Windows Forms (WinForms)

\## Estructura del repositorio

\- docs/ Scripts SQL y documentación del proyecto

\- src/ Solución y proyectos (UI, BLL, DAL, Entities)

\- scripts/ Utilitarios de despliegue y respaldo

\## Cómo empezar

1\. Clonar el repositorio: git clone https://github.com/<usuario>/PiedrasCastilloApp.git

2\. Abrir src/PiedrasCastillo.sln en Visual Studio 2022.

3\. Restaurar paquetes NuGet (clic derecho en la solución > Restore NuGet Packages).

4\. Crear la base de datos ejecutando docs/bd\_PiedrasCastillo.sql en SSMS.

5\. Cargar datos con docs/01\_poblacion.sql.

6\. Actualizar la cadena de conexión en PiedrasCastillo.DAL/appsettings.json.

7\. Compilar y ejecutar (F5).

\## Convenciones de commit

\- feat: nueva funcionalidad

\- fix: corrección de errores

\- docs: cambios en documentación

\- refactor: reestructuración sin cambio de comportamiento

\- test: pruebas



