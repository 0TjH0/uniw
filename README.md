# UniW

UniW es una aplicación móvil desarrollada en Flutter para ayudar a estudiantes a registrar, clasificar y analizar sus gastos personales de forma sencilla y visual. La plataforma está orientada a promover una gestión financiera responsable, facilitando el control del presupuesto semanal o mensual mediante una interfaz clara y herramientas de análisis básicas.

## Descripción general

UniW combina principios de diseño centrado en el usuario con soluciones técnicas modernas para ofrecer una experiencia práctica en dispositivos móviles. El sistema permite:

- registrar gastos con categoría, descripción y fecha;
- establecer un presupuesto máximo local;
- revisar el historial de movimientos;
- visualizar estadísticas mediante gráficos interactivos.

Esta aplicación fue desarrollada como parte de un proyecto académico en el área de Sistemas de Información, con enfoque en usabilidad, persistencia de datos y análisis de información financiera.

## Tecnologías utilizadas

- Flutter
- Dart
- SQLite (persistencia local)
- fl_chart (gráficos estadísticos)

## Funcionalidades principales

- CRUD de gastos: agregar, consultar, actualizar y eliminar registros.
- Gestión de presupuesto local almacenado en base de datos SQLite.
- Historial de gastos para seguimiento financiero.
- Estadísticas visuales con gráficos de distribución y comportamiento de gastos.

## Estructura del proyecto

- lib/main.dart: punto de entrada de la aplicación.
- lib/screens/: pantallas principales de la interfaz.
- lib/database/: lógica de acceso a datos con SQLite.
- lib/models/: modelos de negocio, como el gasto.

## Cómo ejecutar el proyecto

1. Asegúrate de tener Flutter instalado en tu entorno.
2. Desde la carpeta del proyecto, ejecuta:

   flutter pub get
   flutter run

3. Si deseas compilar para una plataforma específica, puedes usar:

   flutter run -d <dispositivo>

## Nota académica

Este proyecto está pensado como una herramienta de apoyo para la gestión financiera estudiantil y como evidencia aplicada de desarrollo de software, diseño de interfaces y manejo de datos locales en aplicaciones móviles.

