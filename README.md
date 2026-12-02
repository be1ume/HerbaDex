# HerbaDex

Offline Android app that identifies 40 Philippine medicinal plants from a leaf photo, using a fine-tuned MobileNetV3-Large CNN that runs on-device (TFLite).

- **Test accuracy:** 99.6% (macro F1 0.996)
- **Not recognized:** an `unknown` class plus a confidence cutoff reject leaves the app doesn't know

## Contents

| Path | What |
|---|---|
| `leaf_classifier.ipynb` | Training pipeline: preprocessing, training, evaluation, Grad-CAM, TFLite export |
| `herbadex/` | Flutter app |
| `outputs/app/` | Exported model (`leaf_classifier.tflite`), labels, charts |
| `outputs/results/` | Metrics and evaluation charts |

## Dataset

- PhilMedic: Philippine Medicinal Plant Leaf Dataset (Custodio), [Mendeley](https://data.mendeley.com/datasets/tsvdyhbphs/1) / [Kaggle](https://www.kaggle.com/datasets/jaydepaolomirandilla/philippine-medicinal-plant-leaf-dataset)
- `unknown` class: [Flavia](https://flavia.sourceforge.net/) leaf dataset (Wu et al., 2007)

## Run the app

```
cd herbadex
flutter pub get
flutter run
```

> For education only. Not medical advice.
