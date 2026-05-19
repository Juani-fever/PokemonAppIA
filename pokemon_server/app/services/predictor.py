import pickle
import numpy as np

from app.services.tflite_model import generar_embedding
from app.utils.image_utils import cargar_imagen

EMBEDDINGS_PATH = "embeddings/embeddings.pkl"

with open(EMBEDDINGS_PATH, "rb") as f:
    database = pickle.load(f)


def cosine_sim(a, b):
    return np.dot(a, b) / (
        np.linalg.norm(a) * np.linalg.norm(b)
    )


def get_embedding(img_path):

    img = cargar_imagen(img_path)

    return generar_embedding(img)


def predecir(img_path):

    emb = get_embedding(img_path)

    resultados = []

    for nombre, emb_db in database.items():

        sim = cosine_sim(emb, emb_db)

        resultados.append((nombre, float(sim)))

    resultados.sort(
        key=lambda x: x[1],
        reverse=True
    )

    return resultados[:3]