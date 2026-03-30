# 👨‍👩‍👧‍👦 Parental Control Admin

**Gestiona, protege y supervisa el uso digital de tus hijos de forma inteligente**

---

## 📖 Descripción

**Parental Control Admin** es una aplicación móvil desarrollada en Flutter que permite a los padres administrar y supervisar el uso del dispositivo de sus hijos.

Desde una interfaz clara e intuitiva, el administrador (padre) puede establecer límites de tiempo, configurar restricciones, visualizar reportes de actividad y gestionar múltiples perfiles de hijos, garantizando un uso responsable de la tecnología.

---

## 🚀 Funcionalidades principales (PADRE)

### 👤 Gestión de hijos

- Crear y administrar perfiles de hijos
- Asociar dispositivos a cada perfil
- Visualizar información general de cada hijo

### ⏱ Control de tiempo de uso

- Establecer límites diarios de uso
- Configurar restricciones por horarios
- Reiniciar o ajustar tiempo manualmente

### 📊 Reportes de actividad

- Visualizar estadísticas de uso del dispositivo
- Monitorear tiempo invertido por aplicación
- Analizar patrones de uso

### ⚙️ Configuración de aplicaciones

- Permitir o restringir aplicaciones específicas
- Configurar reglas de acceso

### 🔔 Notificaciones

- Recibir alertas sobre uso excesivo
- Notificaciones de actividad relevante
- Eventos importantes del sistema

### 🔗 Vinculación de dispositivos

- Generar y validar códigos de vinculación
- Conectar el dispositivo del hijo con el del padre
- Gestión de dispositivos vinculados

### 🚫 Filtros de contenido

- Configurar restricciones de contenido
- Bloquear acceso a contenido no permitido

---

## 🧱 Arquitectura

El proyecto está diseñado bajo un enfoque moderno basado en:

### 🧩 Feature-First + Clean Architecture

Se organiza por funcionalidades (features), donde cada módulo es independiente y escalable.

### 🔹 Separación de capas

- **UI (Presentation)**: Widgets, pantallas y manejo de interacción
- **Domain**: Lógica de negocio y reglas
- **Services / Repository**: Acceso a datos y persistencia

### 🔄 Gestión de estado

- Uso de **Provider** para manejo reactivo del estado
- Separación clara entre lógica y presentación

---

## 📂 Estructura del proyecto

```
lib/
├── app.dart
├── core
│   ├── config        # Configuración global de la app
│   ├── constants     # Constantes reutilizables
│   ├── layout        # Layouts base reutilizables
│   ├── storage       # Manejo de almacenamiento local
│   ├── theme         # Temas y estilos globales
│   ├── validators    # Validaciones reutilizables
│   └── widgets       # Componentes UI reutilizables
│
├── features
│   ├── auth           # Autenticación del padre
│   ├── configuration  # Configuración general
│   ├── dashboard      # Panel principal con resumen
│   ├── filters        # Gestión de filtros de contenido
│   ├── notifications  # Sistema de notificaciones
│   ├── profile        # Gestión de perfiles de hijos
│   └── time           # Control de tiempo de uso
│
├── main.dart
```

---

## 🛠 Tecnologías utilizadas

- **Flutter**
- **Dart**
- **Provider** (gestión de estado)
- **SharedPreferences** (persistencia local)
- Arquitectura basada en **Clean Architecture**

---

## ⚙️ Instalación

Sigue estos pasos para ejecutar el proyecto:

```bash
# Clonar el repositorio
git clone https://github.com/tc-innova/prototipo_control_padres.git

# Entrar al proyecto
cd prototipo-control-padres

# Instalar dependencias
flutter pub get

# Ejecutar la aplicación
flutter run
```

---

## ▶️ Uso

Flujo básico del administrador (padre):

1. Iniciar sesión en la aplicación
2. Crear o seleccionar un perfil de hijo
3. Vincular el dispositivo del hijo mediante código
4. Configurar:
   - Límites de tiempo
   - Aplicaciones permitidas
   - Filtros de contenido

5. Supervisar actividad desde el dashboard
6. Recibir notificaciones y ajustar configuraciones según necesidad

---

## ✅ Buenas prácticas aplicadas

- Separación clara de responsabilidades (Clean Architecture)
- Modularización por features
- Reutilización de componentes UI
- Manejo centralizado de estado con Provider
- Código desacoplado y testeable
- Validaciones reutilizables
- Uso de constantes para evitar hardcoding

---

## 📈 Escalabilidad del proyecto

El proyecto está diseñado para crecer sin comprometer la mantenibilidad:

- Fácil incorporación de nuevas features sin afectar las existentes
- Estructura modular que permite trabajar en equipo
- Bajo acoplamiento entre módulos
- Preparado para integrar APIs externas o backend en el futuro
- Posibilidad de migrar a otros gestores de estado si es necesario
