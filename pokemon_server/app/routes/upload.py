from fastapi import APIRouter, File, UploadFile
import shutil
import os
import uuid

from app.services.predictor import predecir

router = APIRouter()

UPLOAD_DIR = "uploads"
os.makedirs(UPLOAD_DIR, exist_ok=True)


@router.post("/upload")
async def upload_image(file: UploadFile = File(...)):
    filename = f"{uuid.uuid4()}.jpg"
    file_path = os.path.join(UPLOAD_DIR, filename)

    with open(file_path, "wb") as buffer:
        shutil.copyfileobj(file.file, buffer)

    resultados = predecir(file_path)

    return {
        "predicciones": [
            {"nombre": p, "similitud": float(s)}
            for p, s in resultados
        ]
    }
