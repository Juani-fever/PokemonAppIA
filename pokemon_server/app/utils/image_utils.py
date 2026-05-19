from PIL import Image
import numpy as np

def cargar_imagen(path):

    img = Image.open(path).convert("RGB")

    img = img.resize((224, 224))

    img_array = np.array(img, dtype=np.float32)

    img_array = (img_array / 127.5) - 1.0

    img_array = np.expand_dims(img_array, axis=0)

    return img_array