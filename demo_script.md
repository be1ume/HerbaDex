# Demo Video Script: Philippine Medicinal Plant Classification Using Fine-Tuned CNN

**Target length:** about 14 minutes (the requirement is 12–15). **Format:** MP4, 1080p.
**Slides:** [HerbaDex Demo Slides](https://claude.ai/artifact/Pemsz4UhZjqXyCMJjZr36T) (22 slides; speaker notes match this script).
**Speakers:** 3 members. Replace [Member 1–3] with your names.
- **[Member 1]:** introduction, problem, dataset and preprocessing, plus limitations and conclusion (about 5:00).
- **[Member 2]:** model, system overview, execution, results and evaluation (about 6:15).
- **[Member 3]:** the live app demo, section 7 (about 3:00).

To balance the speaking time, you can move section 9 (Results) to [Member 1].
**Numbers:** these come from the full run on 23 Nov 2026. If you re-run the notebook, update them from `outputs/results/summary.csv`, and update the slides too.

| # | Section | Rubric points | Slides | Time | Speaker |
|---|---|---|---|---|---|
| 1 | Project Introduction | 5 (with #2) | 1–2 | 0:45 | [Member 1] |
| 2 | Problem Background | – | 3 | 0:45 | [Member 1] |
| 3 | Dataset Presentation | 5 | 4–6 + notebook clip | 1:00 | [Member 1] |
| 4 | Data Preprocessing | 10 | 7–8 + notebook clips | 1:15 | [Member 1] |
| 5 | Data Mining Methodology | 10 | 9–11 + notebook clip | 1:15 | [Member 2] |
| 6 | System Overview | 5 | 12 | 0:45 | [Member 2] |
| 7 | System Demonstration | 20 | 13 + phone recording | 3:00 | [Member 3] |
| 8 | Data Mining Execution | 10 | 14 + notebook recording, 15 | 1:15 | [Member 2] |
| 9 | Results and Visualization | 10 | 16–17 + notebook clips | 1:00 | [Member 2] |
| 10 | Performance Evaluation | 10 | 18–19 + notebook clips | 1:45 | [Member 2] |
| 11 | Limitations and Conclusion | 5 | 20–22 | 1:15 | [Member 1] |
| | **Total** | | | **≈ 14:00** | |

---

## 1. Project Introduction (0:45) · [Member 1]
**On screen:** slide 1 (title), then slide 2 (objectives).

**Say:**
> "Good day. We are [group name]: [Member 1], [Member 2] and [Member 3].
> Our project is *Philippine Medicinal Plant Classification Using a Fine-Tuned Convolutional Neural Network*.
> *(slide 2)* Our objectives are: first, to train a CNN that identifies 40 Philippine medicinal plants from a photo of a single leaf; second, to reject leaves that are not in our dataset by showing 'Not recognized'; and third, to run the model offline in a mobile app.
> In this video we show our dataset, preprocessing, model, the working system, and our results."

---

## 2. Problem Background (0:45) · [Member 1]
**On screen:** slide 3 (problem and users, with oregano, mayana, adelfa and tuba-tuba photos).

**Say:**
> "Herbal medicine is widely used in the Philippines, and the Department of Health promotes several medicinal plants such as lagundi and sambong. But many leaves look alike, like oregano and mayana, and some plants, like adelfa and tuba-tuba, are poisonous. Wrong identification can be dangerous.
> Our intended users are households, students and herbal-medicine practitioners who want a quick way to identify a leaf, even without internet. The app is a learning aid, not medical advice."

---

## 3. Dataset Presentation (1:00) · [Member 1]
**On screen:** slide 4 (chapter 01 · Data), slide 5 (dataset), then slide 6 (unknown class).
**Notebook clip (after slide 5):** cell **[3]** running and printing the image counts, then **[4]** (images-per-class chart) and **[5]** (one sample per class).
**Say:**
> "*(slide 5)* We used the PhilMedic Philippine Medicinal Plant Leaf Dataset by Epie Custodio, published on Mendeley Data under a CC BY 4.0 licence and mirrored on Kaggle.
> It has **40 species** and **4,971 images**, between 100 and 171 per class. Each record is one phone photo of a single leaf, front or back, on a plain background. The attributes are the image pixels and the label, which is the species folder.
> The classes are fairly balanced, and here is one sample per species.
> *(slide 6)* For the 'Not recognized' feature we added an **unknown** class: 160 leaves of 8 other species from the Flavia leaf dataset by Wu and colleagues, plus 45 images of 3 more species that we kept completely separate for testing. We excluded Flavia species that overlap with our 40, such as oleander."

---

## 4. Data Preprocessing (1:15) · [Member 1]
**On screen:** slide 7 (five preprocessing steps and before/after picture), then slide 8 (augmentation).
**Notebook clip (after slide 7):** cell **[7]** running class by class (speed up if needed), then **[8]** (2 duplicates removed, 260 backgrounds fixed, split table) and **[9]** (before/after picture).
**Notebook clip (after slide 8):** cell **[11]** (augmentation examples).
**Say:**
> "*(slide 7)* Preprocessing was done in five steps.
> **Cleaning:** we compared a fingerprint of every file and found **2 exact duplicates** in sweet potato, which we removed. We also checked for unreadable files. For image data, this replaces handling missing values, and we found none.
> **Orientation:** photos were rotated upright using the phone's rotation tag.
> **Background fix:** two classes, Impatiens and peanut, had a pure white background while all others were grey. The model could cheat by learning the background, so we replaced the white with grey in **260 images**.
> **Transformation:** every image was cropped to the centre square and resized to **224×224 pixels**, which reduced 8 GB to about 100 MB.
> **Split:** 70% training, 15% validation and 15% test, stratified per class: **3,591 / 771 / 767 images**.
> **Encoding and normalization:** each class gets a number from 0 to 40, and the pixels are scaled inside the model.
> *(slide 8)* During training, every image is changed at random each epoch: flipped, rotated up to 90 degrees, zoomed up to 15%, shifted up to 10%, and changed in brightness, contrast and colour. This helps the model learn the leaf, not one exact photo. Validation and test images are never augmented."

---

## 5. Data Mining Methodology (1:15) · [Member 2]
**On screen:** slide 9 (chapter 02 · Methodology), slide 10 (CNN with transfer learning), then slide 11 (parameters).
**Notebook clip (after slide 10):** cell **[12]** building the model and printing `model.summary()`.
**Say:**
> "*(slide 10)* Our algorithm is a **Convolutional Neural Network**. A CNN uses layers of small filters that learn edges, then textures, then shapes, like leaf outlines and vein patterns.
> We used **transfer learning** with **MobileNetV3-Large**, a CNN already trained on ImageNet's 1.2 million photos. We removed its original classifier and added a new one for our 41 classes.
> Training has two stages. Stage 1 trains only the new head. Stage 2 **fine-tunes** the top 30% of MobileNetV3 with a 10 times smaller learning rate.
> We chose MobileNetV3-Large because it is designed for phones: it is about 3% more accurate on ImageNet and about 20% faster than MobileNetV2, and far smaller than the VGG19 used in the original PhilMedic study.
> *(slide 11)* These are our parameters: 224 by 224 input, Adam optimizer, learning rates of 0.001 and then 0.0001, batch size 32, and early stopping. A leaf is shown as 'Not recognized' when the top class is unknown or its confidence is below 0.88."

---

## 6. System Overview (0:45) · [Member 2]
**On screen:** slide 12 (system architecture with the phone screenshot).

**Say:**
> "Our system has two modules. The **training module** is a Jupyter notebook that imports the dataset, preprocesses it, trains and evaluates the model, and exports it as a 6.1 MB TensorFlow Lite file.
> The **mobile app module** is **HerbaDex**, an Android app built with Flutter that runs the model offline. Its **Scan** module takes a camera or gallery photo, preprocesses it the same way as the notebook, and shows the top 3 matches with plant information and safety warnings. **Plants** lists all 40 species, **History** saves every scan and exports it as CSV, and **Model** shows our evaluation results. My groupmate will demonstrate it next."

---

## 7. System Demonstration (3:00) · [Member 3]
**On screen:** slide 13 (Live system demonstration) for a few seconds, then cut to the phone recording.

**Recording setup**
- **Phone screen:** the phone's built-in screen recorder (on Xiaomi: Control Centre → Screen recorder).
- **Real leaf:** a second phone filming the leaf and the hand from the side. In editing, show it **picture-in-picture** or switch between the two.
- **Before recording:** clear HerbaDex's History, turn on Do Not Disturb, set brightness to maximum, put white paper on the table, and have fresh malunggay, ipil-ipil and caladium leaves ready.

| Time | Action on the phone | Checklist item covered |
|---|---|---|
| 0:00–0:15 | Tap the HerbaDex icon, wait for the loading screen, Home appears | Launching and initialization |
| 0:15–0:35 | Tap Plants, History, Model, then back to Home | User interface and navigation |
| 0:35–1:20 | **Live scan: malunggay.** Scan a leaf → tips → Take photo → result | Data entry, preprocessing, running the algorithm, results |
| 1:20–1:40 | **Live scan: ipil-ipil** (quick) | Real-world use case |
| 1:40–2:05 | **Live scan: caladium** → Not recognized | Results (rejection of unknown leaves) |
| 2:05–2:20 | Plants → search "adelfa" → toxic warning | Data inspection, safety |
| 2:20–2:40 | History → Export CSV → share sheet; share one result | Saving and exporting results |
| 2:40–3:00 | Model tab → metrics → tap the confusion matrix to zoom | Visualizations and analytical outputs |

**Say:**

*(0:00, tap the icon)*
> "This is HerbaDex, our mobile app. The icon is a malunggay leaf. When it opens, it loads our 6-megabyte TensorFlow Lite model, so everything works offline, with no internet needed."

*(0:15, tap each tab)*
> "There are four tabs. **Home** to scan, **Plants** to browse all 40 species, **History** for past scans, and **Model** for our evaluation results."

*(0:35, tap Scan a leaf)*
> "Let's identify a real leaf from our yard. Before the camera opens, the app shows tips: one leaf, plain paper, daylight, and close enough to fill the frame. This matters because the model learned from photos taken like this."
> *(take the photo of malunggay, "Identifying leaf…" appears)*
> "The app now preprocesses the photo exactly like our notebook did: it rotates it upright, crops the centre square, and resizes it to 224 by 224 pixels. Then the CNN runs on the phone."
> *(result appears)*
> "It's **Malunggay**, *Moringa oleifera*, with about 100% confidence. This square is what the model actually saw. Here are the **top 3 matches** with confidence bars, so you can see how sure the model is. Below are the traditional uses, preparation, and cautions."

*(1:20, scan ipil-ipil)*
> "Another plant: ipil-ipil. Identified correctly, again with high confidence."

*(1:40, scan caladium)*
> "Now a leaf that is **not** in our dataset: caladium, an ornamental plant. HerbaDex shows **Not recognized**. Its closest guess was only about 55%, below our 88% cutoff, so instead of giving a wrong name, the app asks the user to try again. This is the unknown class and cutoff from our methodology."

*(2:05, Plants tab, search "adelfa")*
> "In the Plants tab you can look up any of the 40 species. Adelfa is marked **toxic**, with a red warning. The app also warns whenever a toxic plant appears anywhere in the top 3 matches, because a wrong identification could be dangerous."

*(2:20, History tab, Export CSV)*
> "Every scan is saved in History with its photo, result, and confidence. We can **export the history as a CSV file** or share a single result with others."

*(2:40, Model tab, tap the confusion matrix)*
> "Finally, the Model tab shows our evaluation inside the app: 99.6% test accuracy, an F1-score of 0.996, the cutoff, and charts from our notebook, like this confusion matrix. HerbaDex turns our data mining results into a practical tool that anyone can use in their own backyard."

**Tips**
- Rehearse each leaf first. If a scan fails on camera, re-shoot it rather than cutting the failure silently, and say what happened if you keep it.
- Speak while the phone is "Identifying leaf…". It only takes about a second, so the narration carries the moment.
- Keep the results on screen long enough to read: about 3 seconds per screen.

---

## 8. Data Mining Execution (1:15) · [Member 2]
**On screen:** slide 14 (chapter 03 · Results and evaluation), then the screen recording of **Run All**: cell **[1]** (setup: libraries and settings load), cell **[13]** (epoch progress bars, sped up 8× with a caption) and cell **[14]** (training curves), then slide 15 (training curves).

**Say:**
> "Here we run the algorithm on the actual dataset, using **Run All** in our notebook.
> *(progress bars, sped up)* In stage 1, only the new head learns. In stage 2, fine-tuning starts. Training the final model took about **4 minutes**.
> *(slide 15)* Training and validation accuracy rise together and the loss falls together, which means the model is learning without overfitting. The dashed line marks where fine-tuning begins.
> We also train a second model for Test B, which we explain in the evaluation."

---

## 9. Results and Visualization (1:00) · [Member 2]
**On screen:** slide 16 (confusion matrix with the citrus zoom), then slide 17 (Grad-CAM).
**Notebook clip (before slide 16):** cell **[15]** printing the test accuracy and classification report, then **[16]** (confusion matrix and top mistakes) and **[17]** (citrus zoom).
**Notebook clip (before slide 17):** cell **[19]** drawing the Grad-CAM heat maps.
**Say:**
> "*(slide 16)* Each row is the true plant and each column the prediction. Almost everything is on the diagonal, so the predictions are correct. Out of 767 test images only **3 were wrong**: dayap as luyang dilaw, guyabano as kalamansi, and balanoy as siling labuyo.
> We expected the four citrus species to be the hardest because their leaves look alike.
> *(slide 17)* Grad-CAM shows where the model looked, with red being most important. Mostly it focuses on the leaf, but sometimes on the stem or background."

---

## 10. Performance Evaluation (1:45) · [Member 2]
**On screen:** slide 18 (metrics, cutoff chart and Test B chart), then slide 19 (real-world test).
**Notebook clip (during slide 18):** cell **[18]** (cutoff chart, "Chosen cutoff: 0.88", Test A result), then **[24]** (Test B model training, sped up), **[25]** (Test B table) and **[26]** (Test B cutoff chart).
**Notebook clip (during slide 19):** cells **[22]–[23]** (your yard photos with results and heat maps), then **[20]** (TFLite export: size and speed) and **[27]** (summary table).
**Say:**
> "*(slide 18)* We evaluated with accuracy, precision, recall and F1-score.
> **Test accuracy is 99.61%**, and macro precision, recall and F1 are all **0.996**, so every class performs well, not just the large ones. For comparison, the original study reported 92.67% with VGG19, although they used a different data split.
> For 'Not recognized', the notebook chose a confidence cutoff of **0.88**. At that value we keep **97.3%** of correct plant predictions, and reject **82%** of the leaves of species the model never saw. That is Test A.
> Test B is stricter. We trained a separate model without mayana, kalamansi and ipil-ipil and checked whether it rejects them. It rejected only **3% of mayana**, which it mostly called oregano, **57% of kalamansi** and **52% of ipil-ipil**. This shows the model is often **overconfident** on unknown plants that look like a known one.
> *(slide 19)* We also tested our own photos from our yards, which the model never saw. **Malunggay, oregano, ipil-ipil and purple mayana** were all identified correctly, and **caladium, croton and dracaena** were correctly shown as **Not recognized**. But green mayana was called oregano, because the dataset only has purple mayana, and pandan was mistaken for adelfa, a toxic plant.
> The final model is only **6.1 MB** and takes under 10 milliseconds per image."

---

## 11. Limitations and Conclusion (1:15) · [Member 1]
**On screen:** slide 20 (limitations), slide 21 (conclusion), then slide 22 (thank you and references).

**Say:**
> "*(slide 20)* Our project has four main limitations. First, the dataset has little variety: each species comes from one variety and photo session, so our green mayana was called oregano. Second, the model is overconfident on look-alike plants it has never seen; for example, pandan was mistaken for adelfa, which is toxic. Third, it works best with controlled photos: one fresh leaf on plain paper, close up, in daylight. Fourth, real-world accuracy is lower than our 99.61% test accuracy, because the test photos come from the same photo sessions as the training photos.
> *(slide 21)* **Findings:** a fine-tuned MobileNetV3-Large classifies 40 Philippine medicinal plants with 99.6% test accuracy, and it runs offline on a phone.
> **Contribution:** HerbaDex, a free, offline tool to identify medicinal leaves, with a 'Not recognized' safety feature and toxicity warnings.
> **Recommendations:** collect more varied real-world photos of each species, from different plants, places and backgrounds; add more unknown plants; and always consult an expert before using any plant as medicine.
> *(slide 22)* Thank you. Our references are on screen."

**References (slide 22)**
- E. Custodio, *PhilMedic: Philippine Medicinal Plant Leaf Dataset*, Mendeley Data, 2024. DOI 10.17632/tsvdyhbphs.1
- S. G. Wu et al., *A Leaf Recognition Algorithm for Plant Classification Using Probabilistic Neural Network*, IEEE ISSPIT, 2007 (Flavia dataset)
- A. Howard et al., *Searching for MobileNetV3*, ICCV, 2019
- R. R. Selvaraju et al., *Grad-CAM: Visual Explanations from Deep Networks*, ICCV, 2017

---

## Notebook clips to record
Record **one full Run All** from top to bottom, then cut these clips out of it and place each in its section. Cell numbers are the `In [n]` labels on the left after **Kernel → Restart Kernel and Clear Outputs**, then **Run All**. Show each cell's output appearing, so viewers see it running on the real data.

| Section | Cells | Shows |
|---|---|---|
| 3 Dataset | [3] [4] [5] | Image counts, images-per-class chart, one sample per class |
| 4 Preprocessing | [7] [8] [9] | Preprocessing running, cleaning summary and split, before/after picture |
| 4 Preprocessing | [11] | Augmentation examples |
| 5 Methodology | [12] | `model.summary()` |
| 8 Execution | [1] | Setup: libraries and settings load |
| 8 Execution | [13] [14] | Training progress (sped up 8×), training curves |
| 9 Results | [15] [16] [17] | Accuracy and report, confusion matrix and top mistakes, citrus zoom |
| 9 Results | [19] | Grad-CAM |
| 10 Evaluation | [18] | Cutoff chart and Test A |
| 10 Evaluation | [24] [25] [26] | Test B training (sped up), table, cutoff chart |
| 10 Evaluation | [22] [23] | Your yard photos |
| 10 Evaluation | [20] [27] | TFLite export, summary table |

Speed up long-running cells (7, 13, 24) in editing and add a caption such as "sped up 8×". Keep the clips short: 5–15 seconds each, while the narration continues.

## Recording checklist
- [ ] Fill in `[Member 1–3]`, `[Course]` and `[Date]` on slides 1, 13 and 22.
- [ ] Delete `data/` and `outputs/` before recording, so preprocessing visibly runs.
- [ ] Browser zoom at about 125%, notifications off, laptop plugged in.
- [ ] Record the full **Run All**, and speed up training in editing with a caption.
- [ ] If the recorded run's numbers differ, update them in this script **and** on slides 8–19 (from `summary.csv`).
- [ ] Record the phone demo (section 7) separately and cut it in after slide 13.
- [ ] Every member appears or speaks.
- [ ] Export as MP4, 1080p, 12–15 minutes.
