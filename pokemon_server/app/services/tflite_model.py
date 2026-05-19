import tensorflow as tf
import numpy as np

MODEL_PATH = "models/mobilenetv2_fp16.tflite"

interpreter = tf.lite.Interpreter(
    model_path=MODEL_PATH
)

input_details = interpreter.get_input_details()

interpreter.resize_tensor_input(
    input_details[0]['index'],
    [1, 224, 224, 3]
)

interpreter.allocate_tensors()

input_details = interpreter.get_input_details()
output_details = interpreter.get_output_details()

print(input_details)


def generar_embedding(img_array):

    interpreter.set_tensor(
        input_details[0]['index'],
        img_array.astype(np.float32)
    )

    interpreter.invoke()

    embedding = interpreter.get_tensor(
        output_details[0]['index']
    )

    return embedding[0]