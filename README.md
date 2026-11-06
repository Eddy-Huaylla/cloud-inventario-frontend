# Sistema de Inventario — UPN (`inventariofinal`)

Aplicación multiplataforma desarrollada en **Flutter** para el control y gestión de inventario, implementada bajo arquitectura **MVVM (`ChangeNotifier`)** e integrada con **reconocimiento de voz en español (`es-PE`)**.

---

## Características Principales

* **Autenticación de Usuarios (`Login`):** Validación de credenciales contra el servicio REST institucional.
* **Registro de Ingresos (`Ingreso`):** Entrada de stock mediante selección manual o dictado por voz indicando **cantidad + producto** (ej. *"10 Paracetamol"*).
* **Registro de Salidas (`Salida`):** Salida de stock con búsqueda manual o por voz y validación automática de stock disponible.
* **Historial de Movimientos (`Movimientos`):** Consulta de entradas (`ING`) y salidas (`SAL`) con filtros combinables por **Producto** y **Usuario**, mostrando el stock actual del producto seleccionado.
* **Búsqueda de Productos (`Buscar`):** Filtrado en tiempo real por texto o por voz (código, nombre, unidad o área) y vista detallada del producto.
* **Alta de Productos (`NuevoProducto`):** Registro de nuevos productos con carga dinámica de catálogos de unidades y áreas.

---

## Stack Tecnológico

* **Frontend:** [Flutter](https://flutter.dev/) & [Dart](https://dart.dev/) (`^3.13.3`) — Material Design 3
* **Arquitectura:** MVVM (*Model - View - ViewModel*) con `ChangeNotifier`
* **Reconocimiento de Voz:** [`speech_to_text`](https://pub.dev/packages/speech_to_text) (`^7.3.0`)
* **Cliente HTTP:** [`http`](https://pub.dev/packages/http) (`^1.2.0`)
* **Backend consumido:** API REST en Azure (`http://localhost:5000/api`)
* **Entorno de Desarrollo:** Docker & VS Code Dev Containers (`.devcontainer`)

---

## Estructura del Proyecto

```text
├── .agents/
│   ├── rules/                 # Reglas del workspace para agentes de IA
│   └── skills/                # Skills de arquitectura MVVM, API REST, Voz y UI Theme
├── .devcontainer/             # Configuración de contenedor de desarrollo (Docker + VS Code)
├── docs/
│   ├── DEVELOPMENT.md         # Guía detallada de instalación, Docker y troubleshooting
│   └── INFRASTRUCTURE.md      # Guía de envoltorios multiplataforma y despliegue en Azure
├── lib/
│   ├── main.dart              # Punto de entrada de la aplicación
│   ├── models/                # Modelos de datos (Usuario, Producto, Inventario, Combos)
│   ├── services/              # Clientes HTTP para consumo de la API REST
│   ├── theme/                 # Sistema de diseño (AppColors, AppTextStyles, AppTheme)
│   ├── viewmodels/            # Gestión de estado y lógica de negocio (ChangeNotifier)
│   └── views/                 # Pantallas de interfaz de usuario
└── pubspec.yaml               # Dependencias y configuración del paquete Flutter
```

---

## Inicio Rápido (Quick Start)

1. Abre el proyecto en **Visual Studio Code**.
2. Presiona `F1` y ejecuta **`Dev Containers: Reopen in Container`**.
3. En la terminal integrada del contenedor, levanta el servidor de desarrollo:
   ```bash
   make dev
   ```
4. Abre **[http://localhost:8080](http://localhost:8080)** en tu navegador.

### Comandos disponibles (`Makefile`)

| Comando | Descripción | Equivalente Flutter |
| :--- | :--- | :--- |
| `make dev` | Levanta servidor web local en `0.0.0.0:8080` (apunta a localhost) | `flutter run -d web-server --web-hostname 0.0.0.0 --web-port 8080` |
| `make install` | Descarga las dependencias del proyecto | `flutter pub get` |
| `make lint` | Ejecuta el analizador estático de código | `flutter analyze` |
| `make test` | Ejecuta los tests del proyecto | `flutter test` |
| `make build` | Compila versión Web apuntando a Azure | `flutter build web --release --dart-define=API_URL=...` |
| `make build-apk` | Compila instalador Android APK apuntando a Azure | `flutter build apk --release --dart-define=API_URL=...` |
| `make build-windows` | Compila ejecutable de Windows apuntando a Azure | `flutter build windows --release --dart-define=API_URL=...` |
| `make clean` | Limpia la caché de compilación | `flutter clean` |

---

## Configuración de Entornos y Compilación Multiplataforma (`--dart-define`)

El proyecto centraliza la URL del backend en [`lib/config/app_config.dart`](./lib/config/app_config.dart) siguiendo el estándar oficial de Google Flutter con `String.fromEnvironment`:

* **Por defecto (desarrollo local sin parámetros):** Apunta a `http://localhost:5000/api`.
* **Personalizado / Producción:** Se inyecta la URL del backend en tiempo de compilación con el parámetro `--dart-define=API_URL=<URL>`.

### Ejemplos de Compilación por Plataforma:

#### 1. Flutter Web (Producción)
```bash
# Con Flutter CLI:
flutter build web --release --dart-define=API_URL=https://api-upninventario2026.azurewebsites.net/api

# O con Makefile:
make build
make build API_URL=https://mi-otra-api.azurewebsites.net/api
```

#### 2. Android (Instalador APK)
```bash
# Con Flutter CLI:
flutter build apk --release --dart-define=API_URL=https://api-upninventario2026.azurewebsites.net/api

# O con Makefile:
make build-apk
```
*El binario generado se ubicará en `build/app/outputs/flutter-apk/app-release.apk`.*

#### 3. Windows (Escritorio PC)
```bash
# Con Flutter CLI:
flutter build windows --release --dart-define=API_URL=https://api-upninventario2026.azurewebsites.net/api

# O con Makefile:
make build-windows
```
*El ejecutable y sus librerías se ubicarán en `build/windows/x64/runner/Release/`.*

---

📖 **Documentación Técnica Adicional:**
* **[Guía Completa de Desarrollo y Docker (`docs/DEVELOPMENT.md`)](./docs/DEVELOPMENT.md):** Requisitos previos, detalles de volúmenes, sincronización de permisos (`UID/GID`) y solución de problemas.
* **[Guía de Envoltorios y Despliegue en Azure (`docs/INFRASTRUCTURE.md`)](./docs/INFRASTRUCTURE.md):** Cómo usar y configurar cada envoltorio (`web/`, `android/`, `windows/`, `linux/`, `ios/`, `macos/`), arquitectura en Azure (`Azure Static Web Apps`), costos y distribución de instaladores.
