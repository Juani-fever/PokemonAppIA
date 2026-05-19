import tensorflow as tf

model = tf.keras.applications.MobileNetV2(
    weights='imagenet',
    include_top=False,
    pooling='avg'
)

converter = tf.lite.TFLiteConverter.from_keras_model(model)

converter.optimizations = [tf.lite.Optimize.DEFAULT]
converter.target_spec.supported_types = [tf.float16]

tflite_model = converter.convert()

with open("models/mobilenetv2_fp16.tflite", "wb") as f:
    f.write(tflite_model)

print("Modelo TFLite generado")