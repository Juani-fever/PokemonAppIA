import os
import pickle
import numpy as np

from app.services.ia_model import model
from app.utils.image_utils import cargar_imagen

DATASET_DIR = "dataset"
OUTPUT_PATH = "embeddings/embeddings.pkl"

database = {}

for pokemon in os.listdir(DATASET_DIR):
    carpeta = os.path.join(DATASET_DIR, pokemon)
    if not os.path.isdir(carpeta):
        continue

    embeddings = []

    for img_name in os.listdir(carpeta):
        path = os.path.join(carpeta, img_name)

        try:
            img = cargar_imagen(path)
            emb = model.predict(img)[0]
            embeddings.append(emb)
        except:
            continue

    if embeddings:
        database[pokemon] = np.mean(embeddings, axis=0)

# guardar
os.makedirs("embeddings", exist_ok=True)

with open(OUTPUT_PATH, "wb") as f:
    pickle.dump(database, f)

print("Embeddings generados")