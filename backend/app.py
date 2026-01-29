from flask import Flask, request, jsonify
from flask_cors import CORS
import joblib
import numpy as np
import psycopg2
from psycopg2.extras import RealDictCursor
from datetime import datetime
import os
from dotenv import load_dotenv

load_dotenv()
app = Flask(__name__)
CORS(app)

print("Cargando modelo...")
model = joblib.load('../models/heart_disease_model.pkl')
scaler = joblib.load('../models/scaler.pkl')
columns = joblib.load('../models/column_names.pkl')
print(f"✓ Modelo cargado con {len(columns)} características")

DB_CONFIG = {
    'host': os.getenv('DB_HOST', 'localhost'),
    'database': os.getenv('DB_NAME', 'heart_disease_db'),
    'user': os.getenv('DB_USER', 'postgres'),
    'password': os.getenv('DB_PASSWORD', 'postgres')
}

def get_db():
    try:
        return psycopg2.connect(**DB_CONFIG)
    except Exception as e:
        print(f"Error BD: {e}")
        return None

@app.route('/')
def home():
    return jsonify({
        'status': 'online',
        'api': 'Heart Disease Prediction API',
        'version': '1.0'
    })

@app.route('/predict', methods=['POST'])
def predict():
    try:
        data = request.get_json()
        print(f"\nPredicción: {data}")
        
        missing = [c for c in columns if c not in data]
        if missing:
            return jsonify({'error': f'Faltan: {missing}'}), 400
        
        features = np.array([data[c] for c in columns]).reshape(1, -1)
        features_scaled = scaler.transform(features)
        
        pred = int(model.predict(features_scaled)[0])
        proba = model.predict_proba(features_scaled)[0]
        confidence = float(max(proba))  # 🔥 CLAVE
        
        result = {
            'prediction': pred,
            'label': 'Presence' if pred == 1 else 'Absence',
            'confidence': confidence,
            'timestamp': datetime.now().isoformat()
        }
        
        print(f"Resultado: {result['label']} ({confidence:.2%})")
        
        conn = get_db()
        if conn:
            try:
                cur = conn.cursor()
                cur.execute("""
                    INSERT INTO predictions (
                        age, sex, chest_pain_type, bp, cholesterol,
                        fbs_over_120, ekg_results, max_hr, exercise_angina,
                        st_depression, slope_of_st, number_of_vessels_fluro,
                        thallium, prediction, probability
                    ) VALUES (%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s)
                    RETURNING id
                """, (
                    data['Age'], data['Sex'], data['Chest pain type'],
                    data['BP'], data['Cholesterol'], data['FBS over 120'],
                    data['EKG results'], data['Max HR'], data['Exercise angina'],
                    data['ST depression'], data['Slope of ST'],
                    data['Number of vessels fluro'], data['Thallium'],
                    pred, confidence   # 🔥 MISMO VALOR
                ))
                result['id'] = cur.fetchone()[0]
                conn.commit()
                cur.close()
                conn.close()
            except Exception as e:
                print(f"Error BD: {e}")
        
        return jsonify(result), 200
        
    except Exception as e:
        return jsonify({'error': str(e)}), 500

@app.route('/history', methods=['GET'])
def history():
    try:
        limit = request.args.get('limit', 10, type=int)
        conn = get_db()
        
        if not conn:
            return jsonify({'predictions': []}), 200
        
        cur = conn.cursor(cursor_factory=RealDictCursor)
        cur.execute("""
            SELECT *, 
                   CASE WHEN prediction = 1 THEN 'Presence' ELSE 'Absence' END AS label
            FROM predictions
            ORDER BY created_at DESC
            LIMIT %s
        """, (limit,))
        
        records = cur.fetchall()
        
        for r in records:
            r['created_at'] = r['created_at'].isoformat()
        
        cur.close()
        conn.close()
        
        return jsonify({'count': len(records), 'predictions': records}), 200
        
    except Exception as e:
        return jsonify({'predictions': []}), 200

if __name__ == '__main__':
    print("\n" + "="*60)
    print("🚀 Heart Disease Prediction API")
    print("="*60)
    print("URL: http://localhost:5000")
    print("="*60 + "\n")
    app.run(host='0.0.0.0', port=5000, debug=True)
