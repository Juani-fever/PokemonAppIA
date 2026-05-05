import os
import pickle
import numpy as np
from sklearn.metrics.pairwise import cosine_similarity

from app.services.ia_model import model
from app.utils.image_utils import cargar_imagen

EMBEDDINGS_PATH = "embeddings/embeddings.pkl"

# cargar embeddings
with open(EMBEDDINGS_PATH, "rb") as f:
    database = pickle.load(f)


def get_embedding(img_path):
    img = cargar_imagen(img_path)
    emb = model.predict(img)
    return emb[0]

def predecir(img_path):
    emb = get_embedding(img_path)

    resultados = []

    for nombre, emb_db in database.items():
        sim = cosine_similarity([emb], [emb_db])[0][0]
        resultados.append((nombre, sim))

    resultados.sort(key=lambda x: x[1], reverse=True)

    return resultados[:3]
