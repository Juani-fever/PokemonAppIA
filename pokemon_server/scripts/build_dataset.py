import os
import requests
from bs4 import BeautifulSoup
import time

BASE_URL = "https://pokemondb.net"
LIST_URL = "https://pokemondb.net/pokedex/game/red-blue-yellow"

HEADERS = {
    "User-Agent": "Mozilla/5.0"
}

DATASET_DIR = "dataset"
os.makedirs(DATASET_DIR, exist_ok=True)


def limpiar_nombre(nombre):
    return nombre.lower().replace(" ", "_").replace(".", "")


def descargar():
    print("Obteniendo lista Gen 1...")
    res = requests.get(LIST_URL, headers=HEADERS)
    soup = BeautifulSoup(res.text, "html.parser")

    links = soup.select("a.ent-name")

    vistos = set()

    for link in links:
        nombre = limpiar_nombre(link.text)

        if nombre in vistos:
            continue

        vistos.add(nombre)

        carpeta = os.path.join(DATASET_DIR, nombre)
        os.makedirs(carpeta, exist_ok=True)

        url_pokemon = BASE_URL + link["href"]

        try:
            res_poke = requests.get(url_pokemon, headers=HEADERS)
            soup_poke = BeautifulSoup(res_poke.text, "html.parser")

            # 🔥 BUSCAR SOLO ARTWORK OFICIAL
            img_tag = soup_poke.select_one("a[href*='/artwork/'], a[href*='official-artwork']")

            if not img_tag:
                print(f"{nombre}: no se encontró imagen")
                continue

            img_url = img_tag.get("href")

            if not img_url.startswith("http"):
                img_url = "https:" + img_url

            try:
                img_data = requests.get(img_url, headers=HEADERS, timeout=10).content

                filename = os.path.join(carpeta, "0.jpg")

                with open(filename, "wb") as f:
                    f.write(img_data)

                print(f"{nombre}: OK")

            except Exception as e:
                print(f"{nombre}: error descargando ({e})")

            time.sleep(0.3)

        except Exception as e:
            print(f"Error en {nombre}: {e}")


if __name__ == "__main__":
    descargar()