# 🌸 Flora - iOS 15-18 Color Customizer

A modern, native iOS tweak to customize all of your iOS system and application colors. Flora is designed to be the successor to older color customizers like Kaleidoscope or Spectrum, but rewritten for modern jailbreaks (iOS 15.0 through 18.x+ on Dopamine & Relaxin) with a premium feel and extensive options.

---

### ₊˚♡︎ Created with ₊˚♡︎ by Rosie
### ✦ Modified by: GusToughSon

---

## ✦ Features

### 🌸 Simple Mode
* **Two-Color System:** Easily theme the entirety of iOS using a **Primary** and a **Secondary** color selection.
* **Smart Color Influence:**
  * **Saturation Influence:** Tune how much the custom color alters the original color's saturation (default is 40%).
  * **Lightness Influence:** Tune how much the custom color alters the original color's lightness (default is 20%).
  * Set it to `0` to keep original saturation/lightness, or `1` to apply custom values fully.

### ⚙️ Advanced Mode
* **Component-Level Customization:** Select and customize color palettes for base UI elements individually:
  * **Base Colors:** Standard core hues (black, white, gray, bubbles, separator colors).
  * **System Colors:** Core iOS system colors (red, orange, yellow, green, blue, purple, pink, teal, indigo).
  * **Dynamic Colors:** Backgrounds, labels, placeholders, and interactive elements.
  * **Table Colors:** Table cells, backgrounds, headers, footers, and separators.
  * **Other Colors:** Music tint color, etc.
* **Alpha Support:** Alpha transparency on your chosen colors behaves natively and affects the final rendered elements.

### 🗑️ Reset to Default (New!)
* **Individual Color Reset:** Long-press on any color picker cell in the settings to open a context menu with a **"Reset to Default"** action. This clears the custom color key and reverts it instantly to the system default.
* **Reset Tweak Colors:** Under the **Manage** section, click **"Reset Colors"** to delete all custom color selections. This preserves your tweak settings (`enabled`, `mode`, etc.).
* **List-Specific Reset:** When in submenus (like System Colors or Base Colors), tap the **Trash** icon in the navigation bar to reset only the colors listed in that specific section.

### 🚫 Disable in Apps / App Blacklist (New!)
* **Custom App Selection:** Click **"Disable in Apps"** to view a dynamically loaded list of all installed user and system applications.
* **Selective Bypass:** Toggle switches next to individual apps to prevent Flora from loading inside those processes.
* **Smart Respring:** Selecting or deselecting blacklisted apps will automatically prompt for a respring **only after exiting the page**, ensuring a smooth configuration workflow.

### 💾 Backup & Sync
* **Export Data:** Compress and copy your entire custom color theme setup to your clipboard.
* **Import Data:** Instantly restore shared or saved themes.

---

## 🛠️ Compilation & Build Guide

### Prerequisites
1. **[Theos Development Suite](https://theos.dev/docs/installation)**
2. **[LibGcUniversal](https://github.com/MrGcGamer/LibGcUniversalDocumentation)** (Install the SDK headers in Theos and the library on your device from Havoc)
3. **[libSandy](https://github.com/opa334/libSandy)** (Install headers in Theos and library on your device from BigBoss repofiles)
4. **GNU Make** (via `brew install make` on macOS)

### Building the Tweak
To compile and package the tweak for release:
```bash
THEOS=/Users/kylebishop/theos FINALPACKAGE=1 make package
```
The compiled release package will be located in the `./packages/` directory as `com.rosiepie.flora_1.1.5-4_iphoneos-arm64.deb`.

---

## 📄 Licensing & Copyright
* **Original Tweak:** Copyright © 2023 Rosie ([acquitelol](https://github.com/acquitelol))
* **Modifications & Updates:** GusToughSon
* For licensing details, please view the [LICENSE](https://github.com/acquitelol/flora/blob/main/LICENSE) file.
