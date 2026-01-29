import pandas as pd
import numpy as np
from sklearn.model_selection import train_test_split
from sklearn.preprocessing import StandardScaler
from sklearn.ensemble import RandomForestClassifier
from sklearn.metrics import accuracy_score, classification_report
import joblib

print("="*60)
print("HEART DISEASE PREDICTION - ENTRENAMIENTO")
print("="*60)

# Cargar datos desde data/
print("\n1. Cargando datos...")
df = pd.read_csv('../data/Heart_Disease_Prediction.csv')
print(f"   ✓ {df.shape[0]} registros, {df.shape[1]} columnas")
print(f"   Columnas: {list(df.columns)}")

# Preparar
print("\n2. Preparando datos...")
X = df.drop('Heart Disease', axis=1)
y = df['Heart Disease'].apply(lambda x: 1 if x == 'Presence' else 0)
print(f"   ✓ {X.shape[1]} características")
print(f"   Distribución: Presence={sum(y==1)}, Absence={sum(y==0)}")

# Dividir
print("\n3. Dividiendo datos (80/20)...")
X_train, X_test, y_train, y_test = train_test_split(
    X, y, test_size=0.2, random_state=42, stratify=y
)
print(f"   ✓ Train: {len(X_train)} | Test: {len(X_test)}")

# Escalar
print("\n4. Escalando características...")
scaler = StandardScaler()
X_train_scaled = scaler.fit_transform(X_train)
X_test_scaled = scaler.transform(X_test)
print("   ✓ Escalado completado")

# Entrenar
print("\n5. Entrenando Random Forest...")
model = RandomForestClassifier(
    n_estimators=100,
    max_depth=10,
    random_state=42,
    class_weight='balanced'
)
model.fit(X_train_scaled, y_train)
print("   ✓ Entrenamiento completado")

# Evaluar
print("\n6. Evaluando modelo...")
y_pred = model.predict(X_test_scaled)
accuracy = accuracy_score(y_test, y_pred)
print(f"   ✓ Accuracy: {accuracy*100:.2f}%")

print("\nReporte detallado:")
print(classification_report(y_test, y_pred, target_names=['Absence', 'Presence']))

# Guardar
print("\n7. Guardando archivos...")
joblib.dump(model, 'heart_disease_model.pkl')
joblib.dump(scaler, 'scaler.pkl')
joblib.dump(X.columns.tolist(), 'column_names.pkl')
print("   ✓ heart_disease_model.pkl")
print("   ✓ scaler.pkl")
print("   ✓ column_names.pkl")

print("\n" + "="*60)
print("✓ ENTRENAMIENTO COMPLETADO EXITOSAMENTE")
print("="*60 + "\n")