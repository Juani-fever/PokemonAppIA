import tensorflow as tf
import numpy as np
from PIL import Image
import pickle

MODEL_PATH = "models/mobilenetv2_fp16.tflite"
EMBEDDINGS_PATH = "models/embeddings.pkl"

interpreter = tf.lite.Interpreter(model_path=MODEL_PATH)
interpreter.allocate_tensors()

input_details = interpreter.get_input_details()
output_details = interpreter.get_output_details()

with open(EMBEDDINGS_PATH, "rb") as f:
    database = pickle.load(f)
    print(database.keys())

def get_embedding(image_path):

    img = Image.open(image_path).convert("RGB")
    img = img.resize((224,224))

    img = np.array(img, dtype=np.float32)

    img = tf.keras.applications.mobilenet_v2.preprocess_input(img)

    img = np.expand_dims(img, axis=0)

    interpreter.set_tensor(
        input_details[0]['index'],
        img
    )

    interpreter.invoke()

    embedding = interpreter.get_tensor(
        output_details[0]['index']
    )

    return embedding.flatten()