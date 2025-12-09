# TripPlanner - Aplicación de Planificación de Viajes

Una aplicación moderna de iOS para planificar y gestionar viajes, construida con SwiftUI y arquitectura MVVM.

## Características Principales

### Gestión de Viajes
- Crear, editar y eliminar viajes
- Organizar viajes por días con actividades detalladas
- Seguimiento de presupuesto en tiempo real
- Guardar imágenes de viaje

### Planificación de Actividades
- Agregar actividades con horarios y ubicaciones
- Categorías personalizadas (Alojamiento, Comida, Transporte, Turismo, etc.)
- Sistema de completado de tareas
- Búsqueda de ubicaciones integrada

### Integración con MapKit
- Visualización de todas las actividades en un mapa interactivo
- Rutas entre ubicaciones
- Anotaciones personalizadas por categoría
- Vista 3D realista

### Gestión de Documentos
- Almacenar documentos importantes del viaje (pasaportes, boletos, reservaciones)
- Categorización de documentos
- Vista previa de documentos
- Importación de PDFs e imágenes

### Sincronización con CloudKit
- Respaldo automático en iCloud
- Sincronización entre dispositivos
- Gestión de cuenta de iCloud

### Exportación a PDF
- Generación de itinerarios profesionales
- Diseño atractivo con información completa
- Compartir directamente desde la app

## Arquitectura

### MVVM (Model-View-ViewModel)
La aplicación sigue el patrón MVVM para una separación clara de responsabilidades:

```
Models/
├── Trip.swift           # Modelo principal de viaje
├── TripDay.swift        # Modelo de día del viaje
├── Activity.swift       # Modelo de actividad
└── TripDocument.swift   # Modelo de documento

ViewModels/
├── TripListViewModel.swift      # Lógica de lista de viajes
└── TripDetailViewModel.swift    # Lógica de detalles del viaje

Views/
├── TripListView.swift           # Vista principal de lista
├── TripDetailView.swift         # Vista de detalles
├── AddEditTripView.swift        # Vista de crear/editar
├── DayDetailView.swift          # Vista de día
├── AddActivityView.swift        # Vista de actividad
├── TripMapView.swift            # Vista de mapa
└── DocumentsView.swift          # Vista de documentos

Services/
├── CloudKitManager.swift        # Gestión de CloudKit
└── PDFExportService.swift       # Generación de PDFs
```

## Requisitos

- iOS 17.0+
- Xcode 15.0+
- Swift 5.9+
- Cuenta de Apple Developer (para CloudKit)

## Configuración

### 1. Clonar el proyecto
```bash
cd /Users/dianamaldonado/Documents/projects/TripPlanner
```

### 2. Configurar CloudKit

1. Abre el proyecto en Xcode
2. Ve a "Signing & Capabilities"
3. Habilita "iCloud"
4. Selecciona "CloudKit"
5. Crea un contenedor de CloudKit o usa el predeterminado

### 3. Configurar Capacidades

Asegúrate de que las siguientes capacidades estén habilitadas:
- iCloud (CloudKit)
- Maps
- Location Services (opcional, para ubicación del usuario)

### 4. Ejecutar Tests

```bash
# Desde la terminal
xcodebuild test -scheme TripPlanner -destination 'platform=iOS Simulator,name=iPhone 15'

# O desde Xcode
Cmd + U
```

## Testing

La aplicación incluye pruebas unitarias completas para:

- ✅ Modelos de datos (Trip, Activity, TripDay, Document)
- ✅ Cálculos de presupuesto
- ✅ Lógica de ViewModels
- ✅ Filtrado y búsqueda
- ✅ Gestión de estado

Cobertura de tests: 25+ casos de prueba

## Características Técnicas

### CloudKit
- Almacenamiento en la nube privada
- Sincronización automática
- Gestión de assets (imágenes)
- Conversión bidireccional CKRecord ↔ Swift Models

### MapKit
- Anotaciones personalizadas
- Rutas entre ubicaciones
- Cálculo automático de regiones
- Búsqueda de ubicaciones con MKLocalSearch

### PDF Export
- Generación con UIGraphicsPDFRenderer
- Diseño profesional multi-página
- Información completa del itinerario
- Compartir con UIActivityViewController

### SwiftUI
- Navegación moderna con NavigationStack
- Animaciones fluidas
- Búsqueda integrada
- PhotosPicker para imágenes
- FileImporter para documentos

## Uso

### Crear un Viaje
1. Toca el botón "+" en la pantalla principal
2. Completa la información del viaje
3. Opcionalmente agrega una imagen
4. Guarda el viaje

### Agregar Días y Actividades
1. Abre los detalles del viaje
2. Toca "Agregar Día"
3. Dentro de cada día, agrega actividades
4. Completa horarios, ubicaciones y costos

### Ver en Mapa
1. Desde los detalles del viaje, toca "Ver Mapa"
2. Visualiza todas las actividades con ubicación
3. Activa/desactiva las rutas con el botón superior

### Exportar PDF
1. Abre los detalles del viaje
2. Toca el menú (tres puntos)
3. Selecciona "Exportar PDF"
4. Comparte el PDF generado

## Mejoras Futuras

- [ ] Widget de iOS para próximos viajes
- [ ] Integración con Weather API
- [ ] Compartir viajes con otros usuarios
- [ ] Modo offline completo
- [ ] Apple Watch app
- [ ] Integración con Calendar
- [ ] Recordatorios de actividades
- [ ] Galería de fotos del viaje

## Autora

Diana Maldonado - iOS Developer

## Licencia

Este proyecto es privado y con fines de portafolio.

---

## Notas para Portafolio

Este proyecto demuestra:

✨ **Arquitectura MVVM** - Separación clara de responsabilidades
✨ **Testing** - Pruebas unitarias completas
✨ **CloudKit** - Sincronización en la nube
✨ **MapKit** - Integración de mapas y ubicaciones
✨ **PDF Generation** - Exportación de documentos
✨ **Modern SwiftUI** - Navegación, búsqueda, y UI moderna
✨ **File Management** - Gestión de documentos e imágenes
✨ **Data Modeling** - Relaciones complejas entre modelos
