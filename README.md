# 🫀 Heart Disease Prediction System

Sistema de predicción de enfermedades cardíacas mediante Machine Learning, implementado con arquitectura cliente-servidor distribuida.

## 📋 Descripción del Sistema

Sistema completo de Inteligencia Artificial que consta de:
- **Aplicación móvil Flutter** (Cliente)
- **Servidor Flask con Python** (Backend)
- **Base de datos PostgreSQL** (Persistencia)
- **Modelo de Machine Learning** pre-entrenado

### Funcionalidades Principales

✅ Ingreso de datos médicos del paciente  
✅ Predicción de presencia/ausencia de enfermedad cardíaca  
✅ Visualización del nivel de confianza  
✅ Consulta de historial de las últimas 10 predicciones  
✅ Almacenamiento persistente en PostgreSQL  

---

## 🏗️ Arquitectura del Sistema

```
┌─────────────────┐         HTTP REST          ┌─────────────────┐
│  Flutter App    │ ◄─────────────────────────► │   Flask Server  │
│  (Cliente)      │   JSON (Datos médicos)      │   (Backend)     │
│                 │   ◄─── Predicción ───       │   + ML Model    │
└─────────────────┘                             └─────────────────┘
                                                         │
                                                         │ SQL
                                                         ▼
                                                ┌─────────────────┐
                                                │   PostgreSQL    │
                                                │   (Base Datos)  │
                                                └─────────────────┘
```

---

## 📁 Estructura del Proyecto

```
proyecto/
│
├── mobile/                          # Aplicación Flutter
│   ├── lib/
│   │   ├── main.dart               # Punto de entrada
│   │   ├── models/
│   │   │   └── prediction.dart     # Modelo de datos
│   │   ├── services/
│   │   │   └── api_service.dart    # Cliente HTTP
│   │   └── screens/
│   │       ├── home_screen.dart    # Pantalla de predicción
│   │       └── history_screen.dart # Pantalla de historial
│   └── pubspec.yaml
│
├── server/                          # Servidor Flask
│   ├── app.py                      # API REST
│   ├── requirements.txt            # Dependencias Python
│   └── .env                        # Variables de entorno
│
├── models/                          # Modelos ML pre-entrenados
│   ├── heart_disease_model.pkl
│   ├── scaler.pkl
│   └── column_names.pkl
│
├── database/
│   └── database_setup.sql          # Script de creación BD
│
└── README.md                        # Este archivo
```

---

## 🚀 Instalación y Configuración

### 1️⃣ Requisitos Previos

- Python 3.8+
- Flutter 3.0+
- PostgreSQL 12+
- Git

### 2️⃣ Configuración de la Base de Datos

```bash
# Instalar PostgreSQL (si no está instalado)
# En Ubuntu/Debian:
sudo apt-get install postgresql postgresql-contrib

# Iniciar PostgreSQL
sudo service postgresql start

# Crear la base de datos
psql -U postgres -f database/database_setup.sql

# Ingresar contraseña cuando se solicite
```

### 3️⃣ Configuración del Servidor Flask

```bash
# Navegar a la carpeta del servidor
cd server

# Crear entorno virtual
python3 -m venv venv

# Activar entorno virtual
# En Linux/Mac:
source venv/bin/activate
# En Windows:
venv\Scripts\activate

# Instalar dependencias
pip install -r requirements.txt

# Configurar variables de entorno
cp .env.example .env
# Editar .env con tus credenciales de PostgreSQL

# Ejecutar el servidor
python app.py
```

El servidor estará disponible en `http://localhost:5000`

### 4️⃣ Configuración de la Aplicación Flutter

```bash
# Navegar a la carpeta móvil
cd mobile

# Instalar dependencias
flutter pub get

# IMPORTANTE: Configurar la URL del servidor
# Editar lib/services/api_service.dart:
# - Android Emulator: 'http://10.0.2.2:5000'
# - iOS Simulator: 'http://localhost:5000'
# - Dispositivo físico: 'http://TU_IP_LOCAL:5000'

# Ejecutar la aplicación
flutter run
```

---

## 📡 API REST Endpoints

### 1. Verificar Estado del Servidor

```http
GET /
```

**Respuesta:**
```json
{
  "status": "online",
  "api": "Heart Disease Prediction API",
  "version": "1.0"
}
```

### 2. Realizar Predicción

```http
POST /predict
Content-Type: application/json
```

**Body:**
```json
{
  "Age": 63,
  "Sex": 1,
  "Chest pain type": 1,
  "BP": 145,
  "Cholesterol": 233,
  "FBS over 120": 1,
  "EKG results": 2,
  "Max HR": 150,
  "Exercise angina": 0,
  "ST depression": 2.3,
  "Slope of ST": 3,
  "Number of vessels fluro": 0,
  "Thallium": 2
}
```

**Respuesta:**
```json
{
  "id": 1,
  "prediction": 0,
  "label": "Absence",
  "confidence": 0.8523,
  "timestamp": "2025-01-28T10:30:45.123456"
}
```

### 3. Consultar Historial

```http
GET /history?limit=10
```

**Respuesta:**
```json
{
  "count": 3,
  "predictions": [
    {
      "id": 3,
      "age": 67,
      "sex": 1,
      "prediction": 1,
      "label": "Presence",
      "probability": 0.92,
      "created_at": "2025-01-28T10:35:00"
    },
    ...
  ]
}
```

---

## 🧪 Pruebas

### Probar el Servidor con cURL

```bash
# Verificar estado
curl http://localhost:5000/

# Realizar predicción
curl -X POST http://localhost:5000/predict \
  -H "Content-Type: application/json" \
  -d '{
    "Age": 63,
    "Sex": 1,
    "Chest pain type": 1,
    "BP": 145,
    "Cholesterol": 233,
    "FBS over 120": 1,
    "EKG results": 2,
    "Max HR": 150,
    "Exercise angina": 0,
    "ST depression": 2.3,
    "Slope of ST": 3,
    "Number of vessels fluro": 0,
    "Thallium": 2
  }'

# Consultar historial
curl http://localhost:5000/history?limit=5
```

---

## 📊 Modelo de Machine Learning

### Características del Modelo

- **Algoritmo:** Random Forest Classifier
- **Características de entrada:** 13 atributos médicos
- **Salida:** Clasificación binaria (Presence/Absence)
- **Precisión:** ~85% (según dataset de entrenamiento)

### Atributos del Modelo

| Atributo | Descripción | Valores |
|----------|-------------|---------|
| Age | Edad del paciente | 29-77 años |
| Sex | Sexo | 0: Femenino, 1: Masculino |
| Chest pain type | Tipo de dolor torácico | 1-4 |
| BP | Presión arterial | mmHg |
| Cholesterol | Nivel de colesterol | mg/dl |
| FBS over 120 | Glucosa > 120 | 0: No, 1: Sí |
| EKG results | Resultados ECG | 0-2 |
| Max HR | Frecuencia cardíaca máxima | latidos/min |
| Exercise angina | Angina por ejercicio | 0: No, 1: Sí |
| ST depression | Depresión ST | valor numérico |
| Slope of ST | Pendiente ST | 0-2 |
| Number of vessels fluro | Vasos fluoro | 0-3 |
| Thallium | Resultado Thallium | 1-3 |

---

## 🔒 Seguridad

- ✅ Variables de entorno para credenciales sensibles
- ✅ Validación de datos de entrada
- ✅ Manejo de errores robusto
- ✅ CORS configurado para desarrollo

### Recomendaciones para Producción:
- Usar HTTPS
- Implementar autenticación JWT
- Limitar rate limiting
- Configurar CORS restrictivo

---

## 🐛 Solución de Problemas

### Error: "Error de conexión" en la app móvil

**Solución:**
1. Verificar que el servidor Flask esté corriendo
2. Confirmar la URL correcta en `api_service.dart`:
   - Android Emulator: `http://10.0.2.2:5000`
   - iOS Simulator: `http://localhost:5000`
   - Dispositivo físico: `http://[TU_IP_LOCAL]:5000`

### Error: "Error BD" en el servidor

**Solución:**
1. Verificar que PostgreSQL esté corriendo: `sudo service postgresql status`
2. Confirmar credenciales en `.env`
3. Verificar que la base de datos existe: `psql -U postgres -l`

### Error: "Faltan características"

**Solución:**
Verificar que se envíen todos los 13 atributos requeridos en el JSON

---

## 📝 Criterios de Evaluación

### Puntajes (Total: 100 puntos)

| Criterio | Puntaje | Estado |
|----------|---------|--------|
| Interfaz y Formulario en Flutter | 20 | ✅ |
| API Flask e Integración del Modelo | 25 | ✅ |
| Integración con PostgreSQL | 15 | ✅ |
| Comunicación Cliente-Servidor | 15 | ✅ |
| Pantalla de Historial | 10 | ✅ |
| Documentación e Informe en GitHub | 10 | ✅ |
| Calidad del Código | 5 | ✅ |

---

## 👨‍💻 Autora

**Jessenia Zambrano**  
Carrera: Tecnologías de la Información  
Materia: Inteligencia Artificial  
Universidad: ULEAM

---

## 📄 Licencia

Este proyecto fue desarrollado con fines académicos.

---

## 📧 Contacto

Para consultas sobre el proyecto:
- Email: jesizambrano13@gmail.com
- GitHub: [@Jessenia12](https://github.com/Jessenia12)

---

## 🙏 Agradecimientos

- Dataset: UCI Machine Learning Repository
- Frameworks: Flutter, Flask, PostgreSQL
- Profesor: Ing. César Sinchiguano, MSc.