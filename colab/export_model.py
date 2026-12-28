"""
Ekspor model dari Colab ke format yang dibaca aplikasi.

Cara pakai di Colab (setelah upload file ini):

    from export_model import *

    # 1) Ekstraksi fitur SAAT TRAINING harus memakai fungsi ini
    X = np.array([extract_features(path) for path in daftar_path])
    scaler = StandardScaler().fit(X_train)
    svm = SVC(kernel="rbf", C=10, gamma="scale", probability=True)
    svm.fit(scaler.transform(X_train), y_train)

    # 2) Ekspor
    export_svm(scaler, svm, class_names)      # -> svm_params.json
    export_tflite(model_keras)                # -> mobilenetv2_padi.tflite
    export_evaluation(y_test, pred_svm, pred_cnn,
                      "svm_params.json", "mobilenetv2_padi.tflite")

class_names harus berurutan sesuai label angka (0, 1, 2, ...).
Bila label y berupa teks, urutannya alfabetis (= svm.classes_).
"""
import json
import os

import cv2
import numpy as np
from skimage.feature import graycomatrix, graycoprops

# ---- Samakan dengan penelitian Anda. Nilai ini ikut ditulis ke JSON. ----
IMAGE_SIZE = 128
DISTANCES = [1]
ANGLES = [0, 45, 90, 135]
LEVELS = 256
SYMMETRIC = True
PROPERTIES = ["contrast", "dissimilarity", "homogeneity",
              "energy", "correlation", "ASM"]
AGGREGATION = "per_angle"   # "per_angle" (24 fitur) atau "mean" (6 fitur)
# -------------------------------------------------------------------------


def extract_features(path_or_bgr):
    img = cv2.imread(path_or_bgr) if isinstance(path_or_bgr, str) else path_or_bgr
    img = cv2.resize(img, (IMAGE_SIZE, IMAGE_SIZE), interpolation=cv2.INTER_LINEAR)
    gray = cv2.cvtColor(img, cv2.COLOR_BGR2GRAY)
    if LEVELS != 256:
        gray = (gray.astype(np.uint16) * LEVELS // 256).astype(np.uint8)
    glcm = graycomatrix(gray, distances=DISTANCES,
                        angles=[np.deg2rad(a) for a in ANGLES],
                        levels=LEVELS, symmetric=SYMMETRIC, normed=True)
    features = []
    for prop in PROPERTIES:
        values = graycoprops(glcm, prop).ravel()
        features.extend([values.mean()] if AGGREGATION == "mean" else values)
    return np.array(features, dtype=np.float64)


def export_svm(scaler, svm, class_names, path="svm_params.json"):
    assert len(class_names) == len(svm.classes_), "Jumlah class_names tidak cocok"
    prob_a = np.ravel(getattr(svm, "probA_", [])).tolist()
    prob_b = np.ravel(getattr(svm, "probB_", [])).tolist()
    n = scaler.n_features_in_
    mean = scaler.mean_ if scaler.mean_ is not None else np.zeros(n)
    scale = scaler.scale_ if scaler.scale_ is not None else np.ones(n)
    data = {
        "classes": list(class_names),
        "glcm": {
            "image_size": IMAGE_SIZE, "distances": DISTANCES, "angles": ANGLES,
            "levels": LEVELS, "symmetric": SYMMETRIC,
            "properties": PROPERTIES, "aggregation": AGGREGATION,
        },
        "scaler": {"mean": mean.tolist(), "scale": scale.tolist()},
        "svm": {
            "kernel": svm.kernel,
            "gamma": float(svm._gamma),
            "coef0": float(svm.coef0),
            "degree": int(svm.degree),
            "support_vectors": svm.support_vectors_.tolist(),
            "n_support": svm.n_support_.tolist(),
            # Atribut "_" memakai konvensi tanda LIBSVM (penting untuk 2 kelas).
            "dual_coef": svm._dual_coef_.tolist(),
            "intercept": svm._intercept_.tolist(),
            "prob_a": prob_a,
            "prob_b": prob_b,
        },
    }
    with open(path, "w") as f:
        json.dump(data, f)
    print(f"{path}: {os.path.getsize(path) / 1024:.1f} KB, {n} fitur")


def export_tflite(keras_model, path="mobilenetv2_padi.tflite"):
    import tensorflow as tf
    converter = tf.lite.TFLiteConverter.from_keras_model(keras_model)
    with open(path, "wb") as f:
        f.write(converter.convert())
    print(f"{path}: {os.path.getsize(path) / 1024 / 1024:.2f} MB")


def export_evaluation(y_true, pred_svm, pred_cnn, svm_path, tflite_path,
                      path="evaluation.json"):
    from sklearn.metrics import accuracy_score, precision_recall_fscore_support

    def metrics(pred, model_path):
        p, r, f1, _ = precision_recall_fscore_support(
            y_true, pred, average="macro", zero_division=0)
        return {"accuracy": float(accuracy_score(y_true, pred)),
                "precision": float(p), "recall": float(r), "f1": float(f1),
                "size_kb": os.path.getsize(model_path) / 1024}

    data = {"average": "macro", "test_samples": len(y_true),
            "glcm_svm": metrics(pred_svm, svm_path),
            "mobilenetv2": metrics(pred_cnn, tflite_path)}
    with open(path, "w") as f:
        json.dump(data, f, indent=2)
    print(json.dumps(data, indent=2))
