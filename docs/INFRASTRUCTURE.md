# Guía de Envoltorios Multiplataforma e Infraestructura de Despliegue (Azure)

Este documento explica cómo funcionan los **6 envoltorios nativos (*platform wrappers*)** del proyecto Flutter (`UPN-INVENTARIO2`), qué **configuración particular** requiere cada uno para que funcionen el consumo de API (`http`) y el reconocimiento de voz (`speech_to_text`), y cuál es la **arquitectura de despliegue y servicios en Microsoft Azure** para la versión Web y la distribución del resto de plataformas.

---

## 1. Arquitectura de Envoltorios en Flutter (`lib/` vs Carpetas de Plataforma)

En Flutter, el **100% de la lógica de negocio, vistas MVVM y llamadas HTTP vive en [`lib/`](../lib/main.dart)**. Las carpetas `web/`, `android/`, `ios/`, `windows/`, `linux/` y `macos/` son **envoltorios (*shells*)** que empaquetan ese mismo código Dart para cada sistema operativo:

```mermaid
flowchart TD
    Code["📦 Código Fuente Único: lib/\n(Views, ViewModels, Services, Models)"]
    Code --> Web["🌐 web/\n(flutter build web)\nArchivos HTML + JS"]
    Code --> Android["🤖 android/\n(flutter build apk)\nInstalador .apk / .aab"]
    Code --> Win["🪟 windows/\n(flutter build windows)\nEjecutable .exe"]
    Code --> Linux["🐧 linux/\n(flutter build linux)\nBinario Linux x64"]
    Code --> Apple["🍎 ios/ y macos/\n(flutter build ipa / macos)\nPaquetes .ipa y .app"]
```

### Tabla Resumen de los 6 Envoltorios

| Envoltorio | Plataforma Destino | Comando de Compilación | Artefacto Generado (`build/`) | ¿Dónde se despliega / distribuye? |
| :--- | :--- | :--- | :--- | :--- |
| **[`web/`](../web/index.html)** | Navegadores (Chrome, Edge, Safari) | `flutter build web` (`make build`) | Carpeta `build/web/` (`index.html`, `main.dart.js`, `assets/`) | **Servidor Cloud en Azure** (`Azure Static Web Apps` o `Azure Blob Storage`). |
| **[`android/`](../android/app/src/main/AndroidManifest.xml)** | Celulares y Tablets Android | `flutter build apk --release` | `build/app/outputs/flutter-apk/app-release.apk` | Se instala en el celular (descarga directa desde `GitHub Releases` / `Azure Blob Storage` o `Google Play Store`). |
| **[`windows/`](../windows/CMakeLists.txt)** | Escritorio Windows 10/11 | `flutter build windows --release` | `build/windows/x64/runner/Release/*.exe` | Se comprime en `.zip` o instalador `.msix` y se descarga en la PC del usuario. |
| **[`linux/`](../linux/CMakeLists.txt)** | Escritorio Linux (Debian/Ubuntu) | `flutter build linux --release` | `build/linux/x64/release/bundle/` | Paquete ejecutable `.tar.gz` / `.deb` para estaciones Linux. |
| **[`ios/`](../ios/Runner/Info.plist)** | iPhone / iPad (iOS) | `flutter build ipa` *(requiere Mac)* | `build/ios/ipa/*.ipa` | `Apple TestFlight` o `App Store`. |
| **[`macos/`](../macos/Runner/Info.plist)** | Escritorio Mac (macOS) | `flutter build macos` *(requiere Mac)* | `build/macos/Build/Products/Release/*.app` | Archivo `.dmg` o `Mac App Store`. |

---

## 2. Particularidades Técnicas de Cada Envoltorio

Aunque el código en [`lib/`](../lib/) es el mismo, **cada envoltorio tiene requisitos propios de permisos y seguridad** para permitir el acceso a Internet (API en Azure) y al **Micrófono (`speech_to_text`)**:

### 🌐 1. Envoltorio `web/` (Navegadores Web)
* **Archivos clave:** [`web/index.html`](../web/index.html) y [`web/manifest.json`](../web/manifest.json).
* **Particularidades obligatorias en producción:**
  1. **HTTPS obligatorio para el micrófono:** Los navegadores modernos (Chrome y Edge) bloquean la API de reconocimiento de voz (`Web Speech API`) en sitios `http://` inseguros (solo la permiten en `localhost` o en dominios con **`https://`**). Por ello, el servicio de Azure donde se aloje debe proveer certificado SSL (`https://`).
  2. **CORS en el Backend:** Como el navegador ejecuta las peticiones desde el dominio del Frontend hacia el dominio del Backend, el Backend en Azure debe tener habilitado `UseCors` (ya configurado en el Backend `.NET 8`).
  3. **Ruteo SPA (`staticwebapp.config.json`):** Al desplegar en Azure Static Web Apps, cualquier recarga de ruta debe redirigirse a `/index.html`.

### 🤖 2. Envoltorio `android/` (Dispositivos Móviles Android)
* **Archivo clave:** [`android/app/src/main/AndroidManifest.xml`](../android/app/src/main/AndroidManifest.xml).
* **Particularidades obligatorias para compilar el `.apk` de producción:**
  * En modo *Debug*, Flutter inyecta el permiso de internet automáticamente, pero al generar el `.apk` de producción (`--release`), Android bloquea las llamadas HTTP y el micrófono si no están declarados en [`AndroidManifest.xml`](../android/app/src/main/AndroidManifest.xml):
    ```xml
    <uses-permission android:name="android.permission.INTERNET"/>
    <uses-permission android:name="android.permission.RECORD_AUDIO"/>
    ```
  * Además, desde **Android 11 (API 30+)**, para que `speech_to_text` detecte el motor de voz de Google en el celular, dentro del bloque `<queries>` de [`AndroidManifest.xml`](../android/app/src/main/AndroidManifest.xml#L39-L44) debe incluirse:
    ```xml
    <intent>
        <action android:name="android.speech.RecognitionService" />
    </intent>
    ```
* **Requisito para compilar:** Tener instalado el **Android SDK** (Android Studio / Command-line tools) y **Java JDK 17**.

### 🍎 3. Envoltorios `ios/` y `macos/` (Ecosistema Apple)
* **Archivos clave:** [`ios/Runner/Info.plist`](../ios/Runner/Info.plist) y [`macos/Runner/DebugProfile.entitlements`](../macos/Runner/DebugProfile.entitlements).
* **Particularidades obligatorias:**
  * Apple cierra automáticamente la aplicación si intenta usar el micrófono sin declarar los textos de permiso en [`ios/Runner/Info.plist`](../ios/Runner/Info.plist):
    ```xml
    <key>NSMicrophoneUsageDescription</key>
    <string>Se requiere acceso al micrófono para buscar y registrar productos por voz.</string>
    <key>NSSpeechRecognitionUsageDescription</key>
    <string>Se requiere reconocimiento de voz para dictar comandos de inventario.</string>
    ```
* **Requisito para compilar:** Por restricción de Apple, solo se pueden compilar desde una computadora con **macOS y Xcode**.

### 🪟 4. Envoltorio `windows/` (Escritorio Windows)
* **Archivo clave:** [`windows/CMakeLists.txt`](../windows/CMakeLists.txt).
* **Particularidades:**
  * Genera un programa `.exe` nativo en C++ que no necesita navegador ni servidor web; se conecta directo por HTTPS al Backend de Azure y utiliza el motor de voz nativo de Windows (*Windows Speech Recognition*).
* **Requisito para compilar:** Ejecutar `flutter build windows` desde Windows con **Visual Studio 2022** y el paquete *"Desarrollo para el escritorio con C++"*.

### 🐧 5. Envoltorio `linux/` (Escritorio Linux)
* **Archivo clave:** [`linux/CMakeLists.txt`](../linux/CMakeLists.txt).
* **Particularidades:**
  * Compila una aplicación de escritorio GTK3 nativa. Todas las pantallas y peticiones HTTP funcionan al 100%, pero el plugin `speech_to_text` no cuenta con motor nativo en Linux escritorio (el dictado por voz en Linux debe probarse mediante el envoltorio `web/` en Google Chrome).

---

## 3. Arquitectura de Despliegue en Microsoft Azure (Envoltorio `web/`)

A diferencia de las aplicaciones móviles (`.apk`) o de escritorio (`.exe`) que se instalan en el dispositivo del usuario, el envoltorio **`web/`** sí requiere alojarse en un servicio Cloud para ser accedido mediante una URL pública.

```mermaid
flowchart LR
    subgraph Usuarios["👥 Dispositivos Cliente"]
        Browser["🌐 Navegador Web\nChrome / Edge"]
        Mobile["📱 Celular Android\nApp .apk"]
        Desktop["🪟 PC Windows\nApp .exe"]
    end

    subgraph Azure["☁️ Microsoft Azure - Resource Group: rg-upn-inventario"]
        SWA["⚡ Azure Static Web App\nFrontend Flutter Web: build/web\nPlan Free - HTTPS y CDN incluidos"]
        API["⚙️ Azure App Service\nBackend .NET 8 Web API\nPlan B1 Basic"]
        subgraph VNet["🔒 Azure Virtual Network: 10.0.0.0/16"]
            Subnet["Subred: snet-backend\nService Endpoint Microsoft.Sql"]
            API --- Subnet
        end
        Subnet ==>|"Tráfico Interno - Puerto 1433"| SQL[("🗄️ Azure SQL Database\nBD_INVENTARIO_UPN")]
    end

    Browser -->|"1. Descarga App Web - HTTPS 443"| SWA
    Browser -->|"2. Peticiones API REST - HTTPS 443"| API
    Mobile -->|"Peticiones API REST - HTTPS 443"| API
    Desktop -->|"Peticiones API REST - HTTPS 443"| API
```

---

## 4. Catálogo de Servicios en Azure para el Frontend y Análisis de Costos

Si el profesor consulta qué servicios se habilitan en Azure para desplegar el Frontend Web (y distribuir los instaladores móviles/escritorio), este es el detalle exacto:

| # | Servicio en Azure | Rol en el Frontend | ¿Es Gratis o Cobra? | ¿En qué momento empieza a cobrar? |
| :--- | :--- | :--- | :--- | :--- |
| **1** | **Azure Static Web Apps** *(Recomendado para `web/`)* | Aloja los archivos estáticos compilados por `flutter build web` (`build/web/`), provee dominio con **certificado SSL/HTTPS gratuito** (`*.azurestaticapps.net`) y distribución global por CDN. | **100% Gratis siempre** en el plan **`Free`**. | • El plan **`Free`** **nunca cobra ($0.00/mes)**: incluye 100 GB de ancho de banda mensual, SSL gratis y hasta 2 dominios personalizados.<br>• Solo cobra si cambias manualmente al plan **`Standard`** (**~$9.00 USD/mes**). |
| **2** | **GitHub Actions** *(Integrado con Static Web Apps)* | Ejecuta el pipeline de CI/CD que compila automáticamente el proyecto (`flutter build web`) en cada `git push` y sube la carpeta `build/web` a Azure. | **Gratis** (incluido en repositorios públicos de GitHub y 2,000 min/mes en privados con GitHub Student). | Solo cobra si en un repositorio privado superas los 2,000 minutos de compilación al mes. |
| **3** | **Azure Blob Storage** *(Alternativa para `web/` o para alojar el `.apk` y `.exe`)* | Almacenamiento de objetos en la nube. Sirve para guardar los instaladores **`app-release.apk` (Android)** y **`inventario-windows.zip` (`.exe`)** para que los usuarios los descarguen mediante un enlace directo. | **Gratis por 12 meses** (5 GB LRS) con *Azure for Students*. | Después de los 12 meses o si superas los 5 GB, cuesta **~$0.02 USD por GB al mes** (almacenar un `.apk` de 20 MB cuesta menos de **$0.001 USD/mes**). |

---

## 5. Paso a Paso para Desplegar el Frontend Web en Azure

### Opción A: Despliegue Manual Rápido (Compilando con nuestro contenedor Docker)
1. En tu contenedor de desarrollo del Frontend, genera la carpeta de producción:
   ```bash
   make build
   ```
   *(Esto crea la carpeta estática optimizada `build/web/`).*
2. Crea un recurso **`Static Web App`** en el portal de Azure seleccionando el plan **`Free`**.
3. Despliega la carpeta `build/web/` usando la extensión **Azure Static Web Apps** de VS Code o con el CLI de Static Web Apps (`swa deploy ./build/web --env production`).

### Opción B: Despliegue Automático por GitHub Actions (CI/CD)
1. Al crear el **`Azure Static Web App`** en el portal de Azure, selecciona **Deployment details → GitHub** y conecta tu repositorio `UPN-INVENTARIO2`.
2. Azure creará un archivo `.github/workflows/azure-static-web-apps-*.yml` que compila `flutter build web` y publica `build/web` automáticamente cada vez que haces `git push`.

---

## 6. Resumen Ejecutivo para Sustentación / Exposición

> *"Para el Frontend desarrollado en Flutter contamos con una arquitectura de código único (`lib/`) capaz de compilarse hacia 6 envoltorios nativos:*
> 1. ***Despliegue Web (`web/`):** Se compila a archivos estáticos HTML/JS (`flutter build web`) y se aloja en **Azure Static Web Apps** bajo el plan **Free ($0/mes permanente)**, el cual nos brinda distribución por CDN y el certificado **HTTPS obligatorio** para que los navegadores Chrome y Edge habiliten la captura de micrófono del módulo de reconocimiento de voz (`speech_to_text`).*
> 2. ***Distribución Móvil (`android/`) y Escritorio (`windows/`):** Se empaquetan como binarios nativos (`.apk` y `.exe` respectivamente). Estos no requieren un servidor de cómputo para ejecutarse, ya que corren en el dispositivo del usuario final y se distribuyen como archivos descargables (vía GitHub Releases o Azure Blob Storage), consumiendo por HTTPS la misma API centralizada en `Azure App Service`."*
