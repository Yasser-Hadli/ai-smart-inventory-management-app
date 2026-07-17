# Utiliser une image Python avec CUDA pour YOLO
FROM python:3.9

# Installer les dépendances système nécessaires
RUN apt-get update && apt-get install -y \
    libgl1-mesa-glx \
    libglib2.0-0 \
    libsm6 \
    libxext6 \
    libxrender-dev \
    libgomp1 \
    libgcc-s1 \
    && rm -rf /var/lib/apt/lists/*

# Définir le répertoire de travail
WORKDIR /app

# Copier les fichiers de dépendances
COPY requirements.txt .

# Installer les dépendances Python
RUN pip install --no-cache-dir -r requirements.txt

# Copier l'application
COPY mon_app.py .
COPY templates/ templates/


COPY 1500/ 1500/
COPY 3000/ 3000/
COPY 5403/ 5403/

COPY best_8_1500.pt best_9_1500.pt best_10_1500.pt best_11_1500.pt ./
COPY best_8_3000.pt best_9_3000.pt best_10_3000.pt best_11_3000.pt ./
COPY best_8_5403.pt best_9_5403.pt best_10_5403.pt best_11_5403.pt ./




# Exposer le port
EXPOSE 5000

# Variables d'environnement
ENV FLASK_APP=mon_app.py
ENV FLASK_ENV=production

# Commande de démarrage
CMD ["python", "mon_app.py"]
