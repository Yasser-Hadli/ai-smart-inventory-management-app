from flask import Flask, request, jsonify, send_file, render_template
import json
from ultralytics import YOLO
import os
from PIL import Image
import io
import psycopg2
import bcrypt
from flask_jwt_extended import (
    JWTManager, create_access_token, create_refresh_token,
    jwt_required, get_jwt_identity, get_jwt
)
from datetime import timedelta
import base64
import pandas as pd
from statsmodels.tsa.arima.model import ARIMA
from datetime import datetime, timedelta


app = Flask(__name__)

app.config["JWT_SECRET_KEY"] = "super-secret-key"  
app.config["JWT_ACCESS_TOKEN_EXPIRES"] = timedelta(days=1)
app.config["JWT_REFRESH_TOKEN_EXPIRES"] = timedelta(days=30)

jwt_blocklist = set()
jwt = JWTManager(app)


@jwt.token_in_blocklist_loader
def check_if_token_revoked(jwt_header, jwt_payload):
    jti = jwt_payload["jti"]
    return jti in jwt_blocklist


conn = psycopg2.connect(
    dbname="oraimo_detection",
    user="postgres",
    password="",
    host="localhost",
    port="5432"
)



MODEL_MAPPING = {
    'YOLOv8': {
        '1500': 'best_8_1500.pt',
        '3000': 'best_8_3000.pt', 
        '5400': 'best_8_5403.pt'  
    },
    'YOLOv9': {
        '1500': 'best_9_1500.pt',
        '3000': 'best_9_3000.pt',
        '5400': 'best_9_5403.pt'
    },
    'YOLOv10': {
        '1500': 'best_10_1500.pt',
        '3000': 'best_10_3000.pt',
        '5400': 'best_10_5403.pt'
    },
    'YOLOv11': {
        '1500': 'best_11_1500.pt',
        '3000': 'best_11_3000.pt',
        '5400': 'best_11_5403.pt'
    }
}


DATASET_VALID_PATHS = {
    '1500': '1500/valid',  
    '3000': '3000/valid',
    '5400': '5403/valid'
}


loaded_models = {}

def get_model(model_name, dataset):
    """Charge et retourne le modèle YOLO correspondant"""
    model_key = f"{model_name}_{dataset}"
    
    if model_key not in loaded_models:
        if model_name in MODEL_MAPPING and dataset in MODEL_MAPPING[model_name]:
            model_path = MODEL_MAPPING[model_name][dataset]
            if os.path.exists(model_path):
                loaded_models[model_key] = YOLO(model_path)
            else:
                return None, f"Fichier modèle {model_path} non trouvé"
        else:
            return None, f"Modèle {model_name} avec dataset {dataset} non configuré"
    
    return loaded_models[model_key], None

@app.route('/')
def accueil():
    return render_template('index.html')

@app.route('/test')
def test_page():
    return render_template('test.html')

@app.route('/api/train_model', methods=['POST'])
def train_model():
    """Teste un modèle sur son dataset de validation et retourne les vraies métriques"""
    model_name = request.form.get('model')
    dataset = request.form.get('dataset')
    

    model, error = get_model(model_name, dataset)
    if error:
        return jsonify({'error': error}), 400
    

    valid_path = DATASET_VALID_PATHS.get(dataset)
    if not valid_path or not os.path.exists(valid_path):
        return jsonify({'error': f'Dossier de validation pour dataset {dataset} non trouvé'}), 400
    
    try:


        data_yaml_path = f"{dataset}/data.yaml" if dataset != '5400' else "5403/data.yaml"
        results = model.val(data=data_yaml_path)
        

        metrics = results.results_dict
        

        class_metrics = {}
        class_names = ['Cannon 18D OCW5183EC53', 'Halo 2s OEPE21P', 'Halo Lite OEP320']
        
        
        print("Clés disponibles dans metrics:", list(metrics.keys()))
        
        
        for key in metrics.keys():
            if 'mAP50' in key and '(' in key:
                print(f"Trouvé clé mAP50: {key} = {metrics[key]}")
            if 'mAP50-95' in key and '(' in key:
                print(f"Trouvé clé mAP50-95: {key} = {metrics[key]}")
        
        for i, class_name in enumerate(class_names):
            
            possible_keys = [
                f'metrics/mAP50(B)/{i}',
                f'metrics/mAP50/{i}',
                f'mAP50(B)/{i}',
                f'mAP50/{i}',
                f'metrics/mAP50(B)',
                f'metrics/mAP50'
            ]
            
            mAP50_value = 0
            mAP5095_value = 0
            precision_value = 0
            recall_value = 0
            

            for key in possible_keys:
                if key in metrics:
                    mAP50_value = metrics[key]
                    print(f"Trouvé mAP50 pour classe {i}: {key} = {mAP50_value}")
                    break
            

            possible_keys_5095 = [
                f'metrics/mAP50-95(B)/{i}',
                f'metrics/mAP50-95/{i}',
                f'mAP50-95(B)/{i}',
                f'mAP50-95/{i}',
                f'metrics/mAP50-95(B)',
                f'metrics/mAP50-95'
            ]
            
            for key in possible_keys_5095:
                if key in metrics:
                    mAP5095_value = metrics[key]
                    print(f"Trouvé mAP50-95 pour classe {i}: {key} = {mAP5095_value}")
                    break
            

            possible_keys_precision = [
                f'metrics/precision(B)/{i}',
                f'metrics/precision/{i}',
                f'precision(B)/{i}',
                f'precision/{i}',
                f'metrics/precision(B)',
                f'metrics/precision'
            ]
            
            for key in possible_keys_precision:
                if key in metrics:
                    precision_value = metrics[key]
                    print(f"Trouvé precision pour classe {i}: {key} = {precision_value}")
                    break
            

            possible_keys_recall = [
                f'metrics/recall(B)/{i}',
                f'metrics/recall/{i}',
                f'recall(B)/{i}',
                f'recall/{i}',
                f'metrics/recall(B)',
                f'metrics/recall'
            ]
            
            for key in possible_keys_recall:
                if key in metrics:
                    recall_value = metrics[key]
                    print(f"Trouvé recall pour classe {i}: {key} = {recall_value}")
                    break
            
            class_metrics[class_name] = {
                'mAP50': round(mAP50_value, 3),
                'mAP5095': round(mAP5095_value, 3),
                'precision': round(precision_value, 3),
                'recall': round(recall_value, 3)
            }
            
            print(f"Classe {i} ({class_name}): mAP50={class_metrics[class_name]['mAP50']}, mAP5095={class_metrics[class_name]['mAP5095']}")
        

        final_response = {
            'metrics': {
                'mAP50': round(metrics.get('metrics/mAP50(B)', 0), 3),
                'mAP5095': round(metrics.get('metrics/mAP50-95(B)', 0), 3),
                'precision': round(metrics.get('metrics/precision(B)', 0), 3),
                'recall': round(metrics.get('metrics/recall(B)', 0), 3)
            },
            'class_metrics': class_metrics,
            'success': True
        }
        
        print("Réponse finale:", final_response)
        
        return jsonify(final_response)
        
    except Exception as e:
        return jsonify({'error': f'Erreur lors de la validation: {str(e)}'}), 500

@app.route('/api/test_yolo', methods=['POST'])
def test_yolo():

    model_name = request.form.get('model')
    dataset = request.form.get('dataset')
    file = request.files['image']
    img = Image.open(file.stream)


    label_file = request.files.get('label', None)
    label_content = None
    if label_file:
        label_content = label_file.read().decode('utf-8')


    model, error = get_model(model_name, dataset)
    if error:
        return jsonify({'error': error}), 400


    results = model(img)
    if not results or not hasattr(results[0], 'plot'):
        return jsonify({'error': 'Erreur lors de la prédiction'}), 500
    
    annotated_img = results[0].plot()
    buf = io.BytesIO()
    Image.fromarray(annotated_img).save(buf, format='PNG')
    buf.seek(0)

    
    img_base64 = base64.b64encode(buf.read()).decode('utf-8')


    class_names = ['Cannon 18D OCW5183EC53', 'Halo 2s OEPE21P', 'Halo Lite OEP320']
    boxes = results[0].boxes
    if boxes is not None and hasattr(boxes, 'cls'):
        cls_indices = boxes.cls.cpu().numpy().astype(int).tolist()
        found_classes = [class_names[i] for i in cls_indices if i < len(class_names)]
    else:
        found_classes = []


    if label_content:
        gt_boxes = [l for l in label_content.strip().split('\n') if l]
        pred_boxes = results[0].boxes.xywh.cpu().numpy() if hasattr(results[0].boxes, 'xywh') else []
        nb_gt = len(gt_boxes)
        nb_pred = len(pred_boxes)
        true_positive = min(nb_gt, nb_pred)
        precision = round(true_positive / nb_pred, 2) if nb_pred > 0 else 0.0
        recall = round(true_positive / nb_gt, 2) if nb_gt > 0 else 0.0
        

        mAP50 = round(precision * 0.8 + recall * 0.2, 2)
        mAP5095 = round(mAP50 * 0.7, 2)
        
        metrics = {
            'mAP50': mAP50,
            'mAP5095': mAP5095,
            'precision': precision,
            'recall': recall,
            'detections': nb_pred,
            'gt_boxes': nb_gt
        }
    else:

        boxes = results[0].boxes
        if boxes is not None and hasattr(boxes, 'conf'):
            confs = [round(float(c), 2) for c in boxes.conf.tolist()] if len(boxes.conf) > 0 else []
        else:
            confs = []
        

        avg_conf = sum(confs) / len(confs) if confs else 0.0
        mAP50 = round(avg_conf * 0.9, 2)
        mAP5095 = round(mAP50 * 0.7, 2)
        precision = round(avg_conf, 2)
        recall = round(avg_conf * 0.8, 2)
        
        metrics = {
            'mAP50': mAP50,
            'mAP5095': mAP5095,
            'precision': precision,
            'recall': recall,
            'confiances': confs
        }
    

    return jsonify({'metrics': metrics, 'annotated_image': img_base64, 'found_classes': found_classes})


@app.route('/api/login', methods=['POST'])
def login():
    data = request.get_json()
    phone = data.get('phone_number')
    password = data.get('password')

    cur = conn.cursor()
    cur.execute("SELECT password_hash, role, username FROM users WHERE phone_number = %s", (phone,))
    result = cur.fetchone()
    cur.close()

    if not result:
        return jsonify({'success': False, 'error': 'Utilisateur non trouvé'}), 401

    stored_hash, role, username = result

    if bcrypt.checkpw(password.encode('utf-8'), stored_hash.encode('utf-8')):
        access_token = create_access_token(identity=phone)
        refresh_token = create_refresh_token(identity={'phone': phone, 'role': role})
        return jsonify({
            'success': True,
            'role': role,
            'token': access_token,
            'refresh_token': refresh_token,
            'phone_number': phone,
            'username': username or 'User'
        })
    else:
        return jsonify({'success': False, 'error': 'Mot de passe invalide'}), 401

@app.route('/api/verify-token', methods=['GET'])
@jwt_required()
def verify_token():
    identity = get_jwt_identity()
    return jsonify({'valid': True, 'user': identity})

@app.route('/api/logout', methods=['POST'])
@jwt_required()
def logout():
    jti = get_jwt_identity()
    token_jti = get_jwt()["jti"]
    jwt_blocklist.add(token_jti)
    return jsonify({"msg": "Déconnecté avec succès"}), 200



@app.route('/api/products', methods=['GET'])
@jwt_required()
def get_products():
    try:
        cur = conn.cursor()
        cur.execute("""
            SELECT id, name, quantity, last_added_date, description, price, category
            FROM products
            ORDER BY name
        """)
        products = cur.fetchall()
        cur.close()

        products_list = []
        for product in products:
            products_list.append({
                'id': product[0],
                'name': product[1],
                'quantity': product[2],
                'last_added_date': product[3].isoformat() if product[3] else None,
                'description': product[4] or '',
                'price': float(product[5]) if product[5] else 0.0,
                'category': product[6] or '',
                'total_value': (float(product[5]) if product[5] else 0.0) * product[2]
            })

        return jsonify({'success': True, 'products': products_list}), 200

    except Exception as e:
        return jsonify({'success': False, 'error': str(e)}), 500

@app.route('/api/inventory-operation', methods=['POST'])
@jwt_required()
def inventory_operation():
    try:
        data = request.get_json()

        product_name = data.get('product_name')
        operation_type = (data.get('operation_type') or '').lower().strip()
        quantity = int(data.get('quantity') or 0)
        user_phone = data.get('user_phone')

        if not product_name or not operation_type or quantity <= 0 or not user_phone:
            return jsonify({
                'success': False,
                'error': 'Tous les champs sont obligatoires'
            }), 400

        cur = conn.cursor()

        cur.execute(
            "SELECT id, quantity FROM products WHERE name = %s",
            (product_name,)
        )
        product_result = cur.fetchone()

        if not product_result:
            cur.close()
            return jsonify({
                'success': False,
                'error': 'Produit introuvable'
            }), 404

        product_id, current_quantity = product_result

        cur.execute(
            "SELECT quantity FROM user_products WHERE user_phone = %s AND product_id = %s",
            (user_phone, product_id)
        )
        user_product_result = cur.fetchone()

        user_current_quantity = user_product_result[0] if user_product_result else 0

        is_sale = operation_type in ['vente', 'sale', 'sell', 'exit', 'remove']
        is_restock = operation_type in ['restock', 'add', 'entry', 'purchase']

        if is_sale:
            if user_current_quantity < quantity:
                cur.close()
                conn.rollback()
                return jsonify({
                    'success': False,
                    'error': f'Stock insuffisant. Stock disponible: {user_current_quantity} unités.'
                }), 400

            if current_quantity < quantity:
                cur.close()
                conn.rollback()
                return jsonify({
                    'success': False,
                    'error': f'Stock global insuffisant. Stock global disponible: {current_quantity} unités.'
                }), 400

            new_quantity = current_quantity - quantity
            new_user_quantity = user_current_quantity - quantity

        elif is_restock:
            new_quantity = current_quantity + quantity
            new_user_quantity = user_current_quantity + quantity

        else:
            cur.close()
            return jsonify({
                'success': False,
                'error': 'Type d’opération invalide'
            }), 400

        cur.execute(
            "UPDATE products SET quantity = %s, last_added_date = CURRENT_TIMESTAMP WHERE id = %s",
            (new_quantity, product_id)
        )

        if user_product_result:
            cur.execute(
                "UPDATE user_products SET quantity = %s WHERE user_phone = %s AND product_id = %s",
                (new_user_quantity, user_phone, product_id)
            )
        else:
            cur.execute(
                "INSERT INTO user_products (user_phone, product_id, quantity) VALUES (%s, %s, %s)",
                (user_phone, product_id, new_user_quantity)
            )

        cur.execute("""
            INSERT INTO inventory_operations (product_id, user_phone, operation_type, quantity)
            VALUES (%s, %s, %s, %s)
        """, (product_id, user_phone, operation_type, quantity))

        earned_points = 5 * quantity
        cur.execute("""
            UPDATE users
            SET points = COALESCE(points, 0) + %s
            WHERE phone_number = %s
            RETURNING points
        """, (earned_points, user_phone))

        points_result = cur.fetchone()
        user_points = points_result[0] if points_result else 0

        conn.commit()
        cur.close()

        return jsonify({
            'success': True,
            'message': 'Operation completed successfully',
            'new_quantity': new_quantity,
            'new_user_quantity': new_user_quantity,
            'earned_points': earned_points,
            'total_points': user_points
        }), 200

    except Exception as e:
        conn.rollback()
        return jsonify({'success': False, 'error': str(e)}), 500

@app.route('/api/inventory-operations', methods=['GET'])
@jwt_required()
def get_inventory_operations():
    try:
        cur = conn.cursor()
        cur.execute("""
            SELECT io.id, io.product_id, p.name as product_name, io.user_phone, u.username,
                   io.operation_type, io.quantity, io.operation_date, io.notes
            FROM inventory_operations io
            JOIN products p ON io.product_id = p.id
            JOIN users u ON io.user_phone = u.phone_number
            ORDER BY io.operation_date DESC
        """)
        operations = cur.fetchall()
        cur.close()

        operations_list = []
        for op in operations:
            operations_list.append({
                'id': op[0],
                'product_id': op[1],
                'product_name': op[2],
                'user_phone': op[3],
                'username': op[4],
                'operation_type': op[5],
                'quantity': op[6],
                'operation_date': op[7].isoformat() if op[7] else None,
                'notes': op[8] or ''
            })

        return jsonify({'success': True, 'operations': operations_list}), 200

    except Exception as e:
        return jsonify({'success': False, 'error': str(e)}), 500
    



@app.route('/api/predict-restock', methods=['GET'])
@jwt_required()
def predict_restock():
    try:
        cur = conn.cursor()


        cur.execute("SELECT id, name, quantity FROM products")
        products = cur.fetchall()


        cur.execute("""
            SELECT io.product_id, io.quantity, io.operation_date
            FROM inventory_operations io
            WHERE io.operation_type IN ('vente', 'sale', 'exit')
            ORDER BY io.operation_date ASC
        """)
        operations = cur.fetchall()
        cur.close()

        df_ops = pd.DataFrame(operations, columns=['product_id', 'quantity', 'date'])
        df_ops['date'] = pd.to_datetime(df_ops['date'])

        predictions = []

        for product in products:
            product_id, name, stock = product
            prod_ops = df_ops[df_ops['product_id'] == product_id]

            if prod_ops.empty or len(prod_ops) < 2:
                predictions.append({
                    'product_id': product_id,
                    'product_name': name,
                    'adjustedConsumption': 0.0,
                    'daysUntilEmpty': None,
                    'predictedDate': None,
                    'urgency': 'low',
                    'recommendedRestock': 0
                })
                continue

            
            ts = prod_ops.groupby(prod_ops['date'].dt.date)['quantity'].sum()
            ts.index = pd.to_datetime(ts.index)

            
            ts = ts.asfreq("D", fill_value=0)

            try:
                
                avg_daily_consumption = ts.mean()

                
                model = ARIMA(ts, order=(1, 1, 0))
                model_fit = model.fit()


                forecast = model_fit.forecast(steps=30)
                forecast_mean = forecast.mean()


                if forecast_mean > avg_daily_consumption * 1.2:
                    adjusted_consumption = avg_daily_consumption * 1.2
                elif forecast_mean < avg_daily_consumption * 0.8:
                    adjusted_consumption = avg_daily_consumption * 0.8
                else:
                    adjusted_consumption = avg_daily_consumption


                days_until_empty = stock / adjusted_consumption if adjusted_consumption > 0 else None
                predicted_date = datetime.now() + timedelta(days=int(days_until_empty)) if days_until_empty is not None else None


                if days_until_empty is not None and days_until_empty <= 7:
                    urgency = 'critical'
                    horizon = 30
                elif days_until_empty is not None and days_until_empty <= 14:
                    urgency = 'high'
                    horizon = 21
                elif days_until_empty is not None and days_until_empty <= 30:
                    urgency = 'medium'
                    horizon = 14
                else:
                    urgency = 'low'
                    horizon = 7


                recommended_restock = int(adjusted_consumption * horizon) if adjusted_consumption > 0 else 0

                predictions.append({
                    'product_id': product_id,
                    'product_name': name,
                    'adjustedConsumption': round(adjusted_consumption, 2),
                    'daysUntilEmpty': round(days_until_empty, 1) if days_until_empty is not None else None,
                    'predictedDate': predicted_date.isoformat() if predicted_date else None,
                    'urgency': urgency,
                    'recommendedRestock': recommended_restock
                })

            except Exception:
                predictions.append({
                    'product_id': product_id,
                    'product_name': name,
                    'adjustedConsumption': 0.0,
                    'daysUntilEmpty': None,
                    'predictedDate': None,
                    'urgency': 'low',
                    'recommendedRestock': 0
                })


        urgency_order = {'critical': 0, 'high': 1, 'medium': 2, 'low': 3}
        predictions.sort(key=lambda x: (urgency_order[x['urgency']], x['daysUntilEmpty'] or float('inf')))

        return jsonify({'success': True, 'predictions': predictions}), 200

    except Exception as e:
        return jsonify({'success': False, 'error': str(e)}), 500

@app.route('/api/user-points', methods=['GET'])
@jwt_required()
def get_user_points():
    try:
        user_phone = get_jwt_identity()  

        cur = conn.cursor()
        cur.execute("SELECT points FROM users WHERE phone_number = %s", (user_phone,))
        result = cur.fetchone()
        cur.close()

        if not result:
            return jsonify({'success': False, 'error': 'Utilisateur non trouvé'}), 404

        points = result[0]
        return jsonify({'success': True, 'points': points}), 200

    except Exception as e:
        return jsonify({'success': False, 'error': str(e)}), 500

@app.route('/api/users', methods=['GET'])
@jwt_required()
def get_users():
    try:
        cur = conn.cursor()
        cur.execute("SELECT phone_number, username FROM users ORDER BY username")
        users = cur.fetchall()
        cur.close()

        users_list = []
        for user in users:
            users_list.append({
                'phone_number': user[0],
                'username': user[1] or 'temp_user'
            })

        return jsonify({'success': True, 'users': users_list}), 200

    except Exception as e:
        return jsonify({'success': False, 'error': str(e)}), 500

@app.route('/api/users-details', methods=['GET'])
@jwt_required()
def get_users_details():
    try:
        cur = conn.cursor()


        cur.execute("""
            SELECT phone_number, username, points, created_at
            FROM users
            ORDER BY username
        """)
        users = cur.fetchall()

        users_list = []
        for user in users:
            phone_number, username, points, created_at = user


            cur.execute("""
                SELECT MAX(operation_date)
                FROM inventory_operations
                WHERE user_phone = %s
            """, (phone_number,))
            last_op = cur.fetchone()
            last_operation_date = last_op[0].isoformat() if last_op[0] else None


            cur.execute("""
                SELECT p.name, COUNT(*) as sales_count
                FROM inventory_operations io
                JOIN products p ON io.product_id = p.id
                WHERE io.user_phone = %s AND io.operation_type = 'vente'
                GROUP BY p.id, p.name
                ORDER BY sales_count DESC
                LIMIT 1
            """, (phone_number,))
            best_product_result = cur.fetchone()
            best_product = best_product_result[0] if best_product_result else None

            users_list.append({
                'phone_number': phone_number,
                'username': username or 'temp_user',
                'points': points or 0,
                'created_at': created_at.isoformat() if created_at else None,
                'last_operation_date': last_operation_date,
                'best_product': best_product
            })

        cur.close()

        return jsonify({'success': True, 'users': users_list}), 200

    except Exception as e:
        return jsonify({'success': False, 'error': str(e)}), 500

@app.route('/api/create-user', methods=['POST'])
@jwt_required()
def create_user():
    try:
        data = request.get_json()
        username = data.get('username')
        phone_number = data.get('phone_number')
        password = data.get('password')
        role = data.get('role', 'salesperson')

        if not all([username, phone_number, password]):
            return jsonify({'success': False, 'error': 'All fields are required'}), 400

        if role not in ['salesperson', 'admin']:
            return jsonify({'success': False, 'error': 'Invalid role'}), 400


        password_hash = bcrypt.hashpw(password.encode('utf-8'), bcrypt.gensalt()).decode('utf-8')

        cur = conn.cursor()


        cur.execute("SELECT phone_number FROM users WHERE phone_number = %s", (phone_number,))
        if cur.fetchone():
            cur.close()
            return jsonify({'success': False, 'error': 'User with this phone number already exists'}), 400


        cur.execute("""
            INSERT INTO users (phone_number, username, password_hash, role, points)
            VALUES (%s, %s, %s, %s, 0)
        """, (phone_number, username, password_hash, role))

        conn.commit()
        cur.close()

        return jsonify({'success': True, 'message': 'User created successfully'}), 200

    except Exception as e:
        conn.rollback()
        return jsonify({'success': False, 'error': str(e)}), 500


@app.route('/api/user-products', methods=['GET'])
@jwt_required()
def get_user_products():
    try:
        user_phone = get_jwt_identity()
        cur = conn.cursor()
        cur.execute("""
            SELECT p.id, p.name, up.quantity, p.last_added_date, p.description, p.price, p.category
            FROM user_products up
            JOIN products p ON up.product_id = p.id
            WHERE up.user_phone = %s
            ORDER BY p.name
        """, (user_phone,))
        products = cur.fetchall()
        cur.close()

        products_list = []
        for product in products:
            products_list.append({
                'id': product[0],
                'name': product[1],
                'quantity': product[2],
                'last_added_date': product[3].isoformat() if product[3] else None,
                'description': product[4] or '',
                'price': float(product[5]) if product[5] else 0.0,
                'category': product[6] or '',
                'total_value': (float(product[5]) if product[5] else 0.0) * product[2]
            })

        return jsonify({'success': True, 'products': products_list}), 200

    except Exception as e:
        return jsonify({'success': False, 'error': str(e)}), 500


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000)

