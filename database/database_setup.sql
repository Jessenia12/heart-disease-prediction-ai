-- =====================================================
-- Script SQL para Heart Disease Prediction System
-- Base de Datos: PostgreSQL
-- =====================================================

-- 1. CREAR LA BASE DE DATOS (ejecutar como superusuario)
CREATE DATABASE heart_disease_db;

-- 2. CONECTARSE A LA BASE DE DATOS
\c heart_disease_db;

-- 3. CREAR LA TABLA DE PREDICCIONES
CREATE TABLE predictions (
    id SERIAL PRIMARY KEY,
    
    -- Datos del paciente
    age INTEGER NOT NULL,
    sex INTEGER NOT NULL,
    chest_pain_type INTEGER NOT NULL,
    bp INTEGER NOT NULL,
    cholesterol INTEGER NOT NULL,
    fbs_over_120 INTEGER NOT NULL,
    ekg_results INTEGER NOT NULL,
    max_hr INTEGER NOT NULL,
    exercise_angina INTEGER NOT NULL,
    st_depression REAL NOT NULL,
    slope_of_st INTEGER NOT NULL,
    number_of_vessels_fluro INTEGER NOT NULL,
    thallium INTEGER NOT NULL,
    
    -- Resultados de la predicción
    prediction INTEGER NOT NULL,  -- 0: Absence, 1: Presence
    probability REAL NOT NULL,     -- Confianza (0.0 a 1.0)
    
    -- Metadata
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    -- Validaciones
    CHECK (age > 0 AND age < 120),
    CHECK (sex IN (0, 1)),
    CHECK (chest_pain_type IN (1, 2, 3, 4)),
    CHECK (bp > 0),
    CHECK (cholesterol >= 0),
    CHECK (fbs_over_120 IN (0, 1)),
    CHECK (ekg_results IN (0, 1, 2)),
    CHECK (max_hr > 0),
    CHECK (exercise_angina IN (0, 1)),
    CHECK (st_depression >= 0),
    CHECK (slope_of_st IN (0, 1, 2)),
    CHECK (number_of_vessels_fluro IN (0, 1, 2, 3)),
    CHECK (thallium IN (1, 2, 3)),
    CHECK (prediction IN (0, 1)),
    CHECK (probability >= 0 AND probability <= 1)
);

-- 4. CREAR ÍNDICES PARA MEJORAR RENDIMIENTO
CREATE INDEX idx_created_at ON predictions(created_at DESC);
CREATE INDEX idx_prediction ON predictions(prediction);

-- 5. INSERTAR DATOS DE PRUEBA (OPCIONAL)
INSERT INTO predictions (
    age, sex, chest_pain_type, bp, cholesterol, fbs_over_120,
    ekg_results, max_hr, exercise_angina, st_depression,
    slope_of_st, number_of_vessels_fluro, thallium,
    prediction, probability
) VALUES
    (63, 1, 1, 145, 233, 1, 2, 150, 0, 2.3, 3, 0, 2, 0, 0.85),
    (67, 1, 4, 160, 286, 0, 2, 108, 1, 1.5, 2, 3, 3, 1, 0.92),
    (67, 1, 4, 120, 229, 0, 2, 129, 1, 2.6, 2, 2, 7, 1, 0.88);

-- 6. CONSULTAS ÚTILES

-- Ver todas las predicciones recientes
SELECT 
    id,
    age,
    CASE WHEN sex = 1 THEN 'M' ELSE 'F' END as sexo,
    CASE 
        WHEN prediction = 1 THEN 'Presence'
        ELSE 'Absence'
    END as resultado,
    ROUND(probability * 100, 1) as confianza_pct,
    created_at
FROM predictions
ORDER BY created_at DESC
LIMIT 10;

-- Estadísticas generales
SELECT 
    COUNT(*) as total_predicciones,
    SUM(CASE WHEN prediction = 1 THEN 1 ELSE 0 END) as con_enfermedad,
    SUM(CASE WHEN prediction = 0 THEN 1 ELSE 0 END) as sin_enfermedad,
    ROUND(AVG(probability) * 100, 2) as confianza_promedio
FROM predictions;

-- Predicciones por rango de edad
SELECT 
    CASE 
        WHEN age < 40 THEN '< 40'
        WHEN age < 50 THEN '40-49'
        WHEN age < 60 THEN '50-59'
        ELSE '60+'
    END as rango_edad,
    COUNT(*) as total,
    SUM(CASE WHEN prediction = 1 THEN 1 ELSE 0 END) as con_enfermedad
FROM predictions
GROUP BY rango_edad
ORDER BY rango_edad;

-- 7. PERMISOS (OPCIONAL - ajusta según tu usuario)
-- GRANT ALL PRIVILEGES ON DATABASE heart_disease_db TO tu_usuario;
-- GRANT ALL PRIVILEGES ON TABLE predictions TO tu_usuario;
-- GRANT USAGE, SELECT ON SEQUENCE predictions_id_seq TO tu_usuario;

-- =====================================================
-- FIN DEL SCRIPT
-- =====================================================

-- INSTRUCCIONES DE USO:
-- 1. Instalar PostgreSQL si no está instalado
-- 2. Ejecutar: psql -U postgres -f database_setup.sql
-- 3. Configurar las credenciales en el archivo .env del servidor Flask