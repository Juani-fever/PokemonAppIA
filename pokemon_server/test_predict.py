from app.services.predictor import predecir

# poné acá una imagen que tengas
ruta = "uploads/test.webp"

resultado = predecir(ruta)

for nombre, sim in resultado:
    print(nombre, round(sim, 3))