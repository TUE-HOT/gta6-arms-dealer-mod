# 🔫 Underground Arms Dealer Mod (GTA 6 / VODKA)

An immersive illegal arms dealing and black-market progression mod for **GTA 6 (VODKA Launcher)**. Start from selling a couple of pieces on the street and work your way up to supplying major gangs with bulk weapon shipments.

🌍 **Languages:** English, Français, Español (follows the game's language, or pick one in the phone's Settings).

*[Version française plus bas / French version below](#-version-française)*

---

## ✨ Features

* **📱 Custom Burner Phone:** A brand-new, customizable in-game burner phone (cases, wallpapers, volume, language) to run your black-market operations, contacts, and contracts.
* **🛒 Buy your burner phone:** get one ($500) in an electronics store: press **E** inside. Stores are marked on the map until you have a phone. Get arrested and the cops seize it (your cases, reputation, safe and stashes are kept).
* **📦 Supply & Heists:** Source your inventory through an underground supplier (big orders come in a crate you carry to your trunk), or pull off **Ammu-Nation heists**: hold the clerk at gunpoint, empty the display cases, lose the cops to keep the loot.
* **📈 Reputation & Heat System:** 4 levels (Rookie, Dealer, Trafficker, Arms Dealer). Build your street cred to unlock bigger orders and bulk deals with local gangs. Stats page and a gold phone to unlock.
* **⚠️ Dynamic Risks & Setups:** Buyers can be undercover snitches, thieves, or set you up in an ambush. Cops nearby can spot the deal.
* **🏠 Stashes:** Buy a trailer, storage unit, house or warehouse where you stand and keep your weapons there. Get arrested and you lose everything you carry; get killed and you lose half. What's in a stash is safe.
* **🚓 Dirty Cop:** Pay a crooked cop to clear your wanted stars. The price goes up every time you use him.
* **💰 Safe:** The game only keeps $20,000 on you; the mod keeps the rest for you.

---

## 📋 Requirements

* GTA 6 **1.0.2.1** with the **VODKA Launcher** and **VISE 0.5.0** (Luau scripts).
* Recommended: the `drug-inv.asi` plugin from **ViceHustling** (by sylvester). Without it the mod still works, but with no crate to carry and no real heist bag.

## 📥 Installation

1. Make sure the **VODKA Launcher** and VISE are installed and working.
2. Download the latest `.zip` from the **[Releases](../../releases)** section on the right.
3. Copy the `scripts` folder from the zip into your **VODKA folder** (next to `vodka.exe`) and merge it. You should get:
   * `VODKA\scripts\vente_armes.luau`
   * `VODKA\scripts\vente_armes\` (pictures and sounds)
4. Launch the game via `vodka-launcher.exe`.

**Uninstall:** delete both, and `VODKA\scripts\.data\vente_armes.json` (your progress).

## 🎮 Controls

| Key | Action |
| --- | --- |
| **B** | Take out / put away the phone |
| **Arrows** | Move in the menu; left / right for settings and quantities |
| **Enter** | Select |
| **Backspace** | Back / close (also closes text messages) |
| **E** | Talk to the supplier, sell, search a body, open a stash, buy a burner phone |

🎮 **Controller (Xbox / XInput)**

| Button | Action |
| --- | --- |
| **R3 + D-pad left** | Take out / put away the phone |
| **R3 + D-pad right** | Act (like E) |
| **D-pad** | Move in the menu |
| **A** / **B** | Select / back |

On-screen hints switch to the controller buttons when you use it. R3 = click the right stick. To hold another button instead (RB, LB, View, or none): phone → Settings → Controller.

Every number (prices, levels, limits, timers...) can be changed at the top of `vente_armes.luau` (`REGLAGES`, `ARMES`, `NIVEAUX`). VISE reloads the file as soon as it's saved.

## 🐞 Known issues

* The bag shown on your back during a heist is a rigid object: it doesn't have the game's animated strap.

---

## 📋 Changelog

### v2.36
* **Fix:** the burner phone could be impossible to buy, because the store clerk wasn't recognized. You can now buy it anywhere inside 19 known electronics and phone stores.
* Without a phone, those stores are marked on the map, and pressing the phone key sets a waypoint to the nearest one.
* On-screen hints moved lower so VODKA's VRAM warning no longer covers them (`aide_hauteur` changes the height).

### v2.35
* **Fix:** gangs could order on your very first order (a test setting was left on). Gangs now only call from level 3 (Trafficker).

### v2.34
* **Burner phone to buy:** a new game starts without a phone; buy one ($500) from the clerk of an electronics store. The cops seize it when you get arrested. Saves from before 2.34 keep their phone. Set `telephone_a_acheter = false` to turn this off.

### v2.33
* **Bank deposit no longer needs the drug mod:** Safe → Send to the bank now deposits straight into your BuckMe account. The ViceHustling plugin is only used as a backup if the game refuses.

### v2.32
* **Controller:** the default button is now **R3** + D-pad, because RB + D-pad left is already used by the popular Vice Mod menu. You can pick RB, LB, View or none in Settings → Controller.

### v2.31
* **Controller support** (Xbox / XInput): RB + D-pad left opens the phone, RB + D-pad right acts, D-pad / A / B in the menu. Hints show controller buttons when you use one. Thanks Soomy345 for the idea!

### v2.30
* **Stashes:** trailer, storage unit, house, warehouse; deposit and take back weapons; sell them back at half price.
* **New losses:** arrested = you lose all the weapons you carry, killed = half. Carry limit by level: 50, 75, 100, 125.
* **Dirty cop** to clear your wanted stars.
* **Languages:** English and Spanish added (auto from the game, or Settings → Language).
* Heist bag now worn like the game's own bag.
* New weapon prices, rebalanced heists (15–25 weapons, 25–35 in big stores).

### v1.0.0
* Initial release: Street deals, gang bulk orders, supplier system, Ammu-Nation heists, custom animations, and full Burner Phone UI/customization.

---

## 🙏 Credits & License

* Gang and gang member list, and the way to talk to the `drug-inv.asi` plugin: from **ViceHustling** by sylvester (CC BY-NC 4.0).
* Ammu-Nation and meeting spot positions, and object posing math: from the **VISE** menu and examples (MIT).
* Phone pictures and sounds: made for this mod.

Because it uses data under **CC BY-NC 4.0**, this mod is **free and for non-commercial use only**. Don't sell it or put it behind a paywall.

---

## 🇫🇷 Version française

Un mod de trafic d'armes pour **GTA 6 (VODKA)**, en mode histoire. Achète à un fournisseur, revends à des clients et à des gangs, braque les Ammu-Nation, cache ton stock dans des planques et monte ta réputation, le tout depuis un téléphone jetable.

**Installation :** copier le dossier `scripts` du zip dans le dossier de VODKA (à côté de `vodka.exe`), en fusionnant. **Téléphone :** il s'achète (500 $) dans une boutique d'électronique (touche E, repères sur la carte), et la police le saisit si tu es arrêté. **Touches :** B téléphone (manette : R3 + gauche, à changer dans Paramètres → Manette), flèches et Entrée dans le menu, Retour arrière pour revenir, E pour agir. **Langue :** Téléphone → Paramètres → Langue.

Le mode d'emploi complet en français est dans `LISEZMOI.txt`, dans le zip.
