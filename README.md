# ⌚ Iron Man Watch Face — Garmin Vivoactive 5

Watch face personnalisée **Iron Man** pour Garmin Vivoactive 5 (AMOLED 390×390 rond).

![Aperçu de la watch face Iron Man](docs/preview.png)

## 🎨 Design

- ⚡ **Arc reactor** central animé avec pulse cyan
- 🔴 Rouge / 🟡 Or / 🔵 Cyan arc-reactor
- 📊 **Data-dense** : heure, date, pas, fréquence cardiaque, calories, batterie, distance
- Fond sombre style HUD de costume

## 📁 Structure

```
ironman-watchface/
├── manifest.xml           # Métadonnées app Connect IQ
├── monkey.jungle          # Config de build
├── docs/
│   └── preview.png        # Aperçu visuel de la watch face
├── resources/
│   └── resources.xml      # Déclaration des ressources
├── source/
│   ├── IronManApp.mc      # Point d'entrée
│   └── IronManView.mc     # Logique d'affichage
└── tools/
    └── generate_preview.py # Générateur d'aperçu (Python + Pillow)
```

## 🔧 Prérequis

1. **Connect IQ SDK** : [developer.garmin.com/connect-iq/sdk](https://developer.garmin.com/connect-iq/sdk/)
2. **VsCode** avec l'extension **Monkey C** (recommandé)
3. **Garmin Express** ou **Connect IQ** sur ton téléphone

## 🏗️ Build

```bash
# Avec le SDK Connect IQ installé :
monkeyc -d vivoactive5 -f monkey.jungle -o ironman.prg
```

Ou via VSCode : `Ctrl+Shift+P` → `Monkey C: Build Project`

## 📲 Installation

### Option A : Garmin Express (USB)
1. Compile le projet en `.prg`
2. Branche ta Vivoactive 5 en USB
3. Ouvre Garmin Express → ton appareil → glisse le `.prg` dans la fenêtre

### Option B : Connect IQ Store (bêta)
1. Crée un compte développeur Garmin
2. Soumets l'app sur le Connect IQ Store
3. Télécharge-la depuis l'app Connect IQ

### Option C : Sideload via téléphone
1. Active le mode développeur sur ta montre (Paramètres → Système → Mode développeur)
2. Connecte-toi au même WiFi que ton téléphone
3. Utilise l'app **Connect IQ** → menu → **Sideload** → sélectionne le `.prg`

## 🎛️ Personnalisation

Modifie les couleurs dans `source/IronManView.mc` :

```javascript
const COLOR_RED       = 0xCC0000;  // Rouge Iron Man
const COLOR_GOLD      = 0xFFD700;  // Or
const COLOR_ARC_CYAN  = 0x00D4FF;  // Cyan arc reactor
```

### Régénérer l'aperçu

L'image `docs/preview.png` est générée par `tools/generate_preview.py` (Python + Pillow,
sans besoin du SDK Garmin) :

```bash
pip install pillow
python3 tools/generate_preview.py docs/preview.png
```

Utile pour itérer sur le design avant de compiler.

## 📝 License

MIT — Fais-toi plaisir ! 🤖
