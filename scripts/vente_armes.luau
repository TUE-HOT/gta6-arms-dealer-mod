-- vente_armes.luau : trafic d'armes (VISE 0.5.0, GTA VI 1.0.2.1, mode histoire)
-- Version 2.36 : fournisseur, livraisons, police, embuscades, reputation et braquage des Ammu-Nation.
--
-- Manette Xbox : R3 + gauche sort le telephone, R3 + droite pour agir ; croix, A et B dans le menu.
-- (R3 = clic du stick droit. Autre bouton : Parametres, Manette.)
-- B sort le telephone jetable. Il s'achete dans une boutique d'electronique (E, reperes sur la carte) ; arrete, il est saisi. Fleches haut / bas, Entree pour choisir, Retour arriere pour sortir.
-- Les messages sont des petits SMS en bas a gauche : Retour arriere ou Echap pour les fermer.
-- E pour parler au fournisseur, vendre a un client ou fouiller un corps.
--
-- Les armes vendues sont un stock a part : tes propres armes ne sont jamais touchees.
-- Pour enlever le mod : supprimer ce fichier (et scripts/.data/vente_armes.json).
--
-- Tu peux changer les nombres de REGLAGES et de ARMES, puis enregistrer : VISE recharge le fichier.

local REGLAGES = {
    touche_menu = "B",
    touche_agir = "E",
    manette = true,              -- jouer aussi a la manette (Xbox, XInput)
    manette_bouton = "RS",       -- le bouton a tenir, puis croix gauche : le telephone, croix droite : agir (comme E)
                                 -- "RS" (R3, clic du stick droit), "RB", "LB" ou "BACK" (View). Aussi dans Parametres.
    telephone_a_acheter = true,  -- le telephone jetable s'achete dans une boutique d'electronique ; arrete = saisi
    prix_telephone = 500,
    aide_hauteur = 150,          -- place de l'aide depuis le haut (ecran = 1080) : sous le bandeau VRAM de VODKA
    attente_min = 25,            -- secondes entre deux commandes
    attente_max = 70,
    offre_duree = 60,            -- secondes pour repondre a une commande
    livraison_duree = 900,       -- secondes pour livrer
    distance_min = 180,          -- metres entre toi et le rendez-vous
    distance_max = 420,
    distance_police = 25,        -- metres : un policier plus pres que ca te voit vendre
    etoiles_police = 2,          -- etoiles si la police te voit, ou si le client est un indic
    butin_min = 2500,            -- le voleur a toujours au moins cette somme sur lui
    butin_facteur_min = 1.5,     -- ou le prix de la commande, multiplie par un nombre entre ces deux
    butin_facteur_max = 2.5,
    portefeuille_max = 20000,    -- le jeu n'en garde pas plus : le reste va dans ton coffre (telephone, Coffre)
    points_max = 200,            -- la reputation ne monte pas plus haut
    butin_max = 50000,           -- sans jamais depasser cette somme
    fournisseur_heures = 12,     -- heures du jeu avant que le fournisseur soit reapprovisionne
    gros = 10,                   -- a partir de ce nombre d'armes : caisse a porter (achat), chargement en vehicule (vente)
    caisse = true,               -- porter une caisse jusqu'au coffre (demande le plugin drug-inv.asi de ViceHustling)
    echange_anime = true,        -- vous vous remettez l'argent et les armes de main a main
    camionnette = true,          -- le fournisseur vient avec sa camionnette, portes arriere ouvertes
    voix = true,                 -- les clients parlent avec leur voix du jeu a la fin de la vente
    essai_indic = true,          -- les clients sont des indics, jusqu'au premier qui te denonce
    essai_gang = false,          -- pour essayer : un gang appelle tout de suite (20 armes sur toi), sans piege,
                                 -- jusqu'a ta premiere vente a un gang. Sinon, les gangs viennent au niveau 3
    gang_gardes = 3,             -- membres qui accompagnent le chef d'un gang
    gang_penalite = 20,          -- reputation perdue si tu attaques un gang venu acheter
    bonus_par_niveau = 0.05,     -- +5 % sur les prix de vente a chaque niveau

    -- Planques, pertes et policier corrompu
    pertes = true,               -- arrete : tout le stock sur toi est saisi ; tue : la moitie. Les planques ne risquent rien
    planques_max = 10,
    pot_de_vin = { 2500, 5000, 15000 }, -- prix pour effacer 1, 2 ou 3 etoiles ; au-dela il refuse
    pot_de_vin_repos = 2880,     -- secondes (un jour du jeu) pour que le prix, double a chaque fois, redescende d'un cran

    -- Braquage des Ammu-Nation
    braquage_petit = { 15, 25 }, -- nombre d'armes dans un magasin normal, entre ces deux nombres
    braquage_grand = { 25, 35 }, -- et dans un grand magasin
    braquage_alarme = 15,        -- secondes avant l'alarme si personne ne surveille le vendeur
    braquage_alarme_vise = 40,   -- et si tu le tiens en joue : quelqu'un finit par voir la scene
    braquage_peur = 8,           -- secondes sans le viser avant qu'il tente d'appuyer sur l'alarme
    braquage_renforts = 30,      -- secondes entre l'alarme et les renforts
    braquage_etoiles = 2,        -- etoiles a l'alarme, une de plus avec les renforts
    braquage_repos = 2700,       -- secondes de jeu avant de pouvoir rebraquer le meme magasin
    braquage_points = 3,         -- reputation gagnee
    braquage_sac = true,         -- le vrai sac du jeu avec la caisse du magasin en billets marques, a vendre
                                 -- chez un receleur (demande le plugin drug-inv.asi de ViceHustling)
}

-- achat = prix chez le fournisseur, vente = prix de base du client, niveau = reputation demandee,
-- part = chances de la trouver pendant un braquage (sur 100)
local ARMES = {
    { id = "pistolet",     nom = "Pistolet",           achat = 350,  vente = 600,   niveau = 1, part = 30 },
    { id = "revolver",     nom = "Revolver",           achat = 500,  vente = 800,   niveau = 1, part = 18 },
    { id = "pompe",        nom = "Fusil à pompe",      achat = 900,  vente = 1500,  niveau = 2, part = 18 },
    { id = "mitraillette", nom = "Mitraillette",       achat = 1500, vente = 2500,  niveau = 2, part = 14 },
    { id = "assaut",       nom = "Fusil d'assaut",     achat = 3500, vente = 5000,  niveau = 3, part = 12 },
    { id = "precision",    nom = "Fusil de précision", achat = 5000, vente = 8000,  niveau = 4, part = 5 },
    { id = "lourde",       nom = "Mitrailleuse",       achat = 7500, vente = 12000, niveau = 4, part = 3 },
}

-- points = reputation pour atteindre le niveau ; indic et vol = chances sur 100 a chaque commande ;
-- stock = armes au maximum sur toi ; fourn = achats au maximum chez le fournisseur, par periode de 12 h ; mini et maxi = armes par commande ; gang = chances sur 100 d'une commande de gang, de gang_mini a gang_maxi
local NIVEAUX = {
    { nom = "Débutant",   points = 0,  stock = 50, fourn = 20, indic = 2, vol = 20, mini = 1, maxi = 3 },
    { nom = "Revendeur",  points = 30, stock = 75, fourn = 50, indic = 4, vol = 15, mini = 2, maxi = 5 },
    { nom = "Trafiquant", points = 75, stock = 100, fourn = 75, indic = 5, vol = 10, mini = 3, maxi = 8, gang = 10, gang_mini = 20, gang_maxi = 25 },
    { nom = "Marchand d'armes", points = 150, stock = 125, fourn = 100, indic = 7, vol = 7, mini = 5, maxi = 12, gang = 15, gang_mini = 40, gang_maxi = 50 },
}

-- Les gangs du jeu et leurs membres (liste relevee dans ViceHustling, par sylvester, CC BY-NC 4.0)
local GANGS = {
    { nom = "Kingfishers",   modeles = { "0xC6781EFA67D2DAE7", "0x9BF5447492AEEFE2", "0x259B29E87849AFEE" } },
    { nom = "Guardia",       modeles = { "0x3A978560BD62CDE3", "0x47A40FB31D871395", "0xAD1E45F84BBCB6C0" } },
    { nom = "PTT",           modeles = { "0x304BA43AF11FFCD4", "0xCD6D751BA0862BF7", "0x7BF0A84891A9A1CD" } },
    { nom = "Final Chapter", modeles = { "0xF409F72CEE49EDE6", "0x760B47539CCB62EF", "0x82CE64EDB982F29B" } },
    { nom = "San 4 San",     modeles = { "0x9F0F8592F1316C90", "0xB878414F80DF5B42", "0xAC15C475079DB8C2" } },
    { nom = "Polilla Negra", modeles = { "0x052C28DD4E645BE0", "0xE3A74C7B8720055E", "0x7905F33CCFC2E4E3" } },
    { nom = "M7 Mara",       modeles = { "0x6EE1534010E24B98", "0x3A9068264B217056" } },
}

-- Les 24 Ammu-Nation : deux points connus par magasin (x, y, z), d'apres la liste du menu VISE (MIT)
local MAGASINS = {
    { nom = "Pawn & Gun (Crosstown)",      -759.8, 651.2, 3.9, -755.3, 655.5, 3.9 },
    { nom = "Pawn & Gun (Port Gellhorn)",  -6346.8, 3364.9, 6.7, -6341.6, 3364.7, 5.8 },
    { nom = "Phil's Ammu-Nation",          -1792.8, -2462.6, 5.8, -1789.6, -2474.0, 5.1, grand = true },
    { nom = "Guns Aplenty!",               -4836.1, -3368.3, 4.0 },
    { nom = "Gellhorn Outfitters",         -6746.8, 4041.3, 3.8, -6746.1, 4040.3, 4.1 },
    { nom = "Barrage Gun Supply",          -6422.8, -6346.1, 2.8, -6420.9, -6345.5, 3.0 },
    { nom = "Chuck's Tackle & Shot",       -2143.3, -5533.0, 5.9 },
    { nom = "Richardson Hunting Supplies", -5566.5, -1448.4, 41.3, -5563.4, -1441.7, 41.6 },
    { nom = "Woodhatch",                   -6761.5, -96.2, 8.6, -6764.3, -105.2, 7.6, grand = true },
    { nom = "Big Shots",                   -2323.9, -3397.3, 10.1, -2315.1, -3403.3, 9.4, grand = true },
    { nom = "Hamlet Traders",              -2573.5, -3050.8, 11.9, -2573.4, -3047.6, 11.3 },
    { nom = "Tequesta Guns & Ammo",        -1178.6, -1194.6, 3.9, -1175.9, -1200.2, 3.2 },
    { nom = "Vice City Firearms",          -1365.1, -597.1, 4.3, -1358.9, -598.5, 3.7 },
    { nom = "Martez Empeños",              -1208.6, 128.6, 0.9, -1211.8, 130.7, 4.4 },
    { nom = "Jackson Firearms",            -1717.6, 426.5, 4.0, -1711.7, 419.7, 4.1 },
    { nom = "Vice City Gun & Pawn",        -1251.5, 641.9, 4.0 },
    { nom = "Quickscope",                  -655.3, 216.8, 4.4 },
    { nom = "Black Eagle",                 -2578.3, 1371.9, 9.4, -2569.1, 1375.3, 8.7, grand = true },
    { nom = "Zenon's Pawn Shop",           -1125.0, 1324.3, 6.3, -1125.1, 1315.3, 5.7 },
    { nom = "Iron & Oak",                  -263.8, 1838.9, 3.5, -265.5, 1846.0, 4.0, grand = true },
    { nom = "Prestige Firearms",           1674.7, 1370.3, 4.3, 1672.7, 1381.3, 5.3, grand = true },
    { nom = "Tactical Outlet Guns",        -2018.4, 2820.0, 22.3, -2015.2, 2811.0, 23.4 },
    { nom = "Biff's Gun Supply",           -3298.3, 4242.7, 32.3, -3298.3, 4247.3, 32.0 },
    { nom = "Rusty Willis Jr.",            -3150.6, 6956.7, 139.8 },
}

-- Modeles de passants du jeu
local CLIENTS = {
    { nom = "Marcus", modele = "0x13BB5F7616899F6D" }, { nom = "Dré",    modele = "0x2A183FEB65E84A8C" },
    { nom = "Tony",   modele = "0x6F4A92E77592F563" }, { nom = "Jay",    modele = "0x2D0764B63AE0CB7E" },
    { nom = "Kyle",   modele = "0xF1B508C8730603AF" }, { nom = "Rico",   modele = "0xCB497456903293DE" },
    { nom = "Eddie",  modele = "0xF77E3D519688C722" }, { nom = "Travis", modele = "0xD224E0DA84676162" },
    { nom = "Nico",   modele = "0xF404154F7CFDECAE" }, { nom = "Benny",  modele = "0xD13B84FEA300D58A" },
}
-- Les rendez-vous du fournisseur : des lieux du jeu avec de la place (x, y, z), d'apres la liste du menu VISE
local REPAIRES = {
    { nom = "Frank's Freight",        -1586.5, 637.0, 4.4 },
    { nom = "Keep Safe Storage",      -2109.6, 346.2, 3.6 },
    { nom = "V. C. Boat Storage",     -1359.4, -193.9, 4.6 },
    { nom = "Southside Storage",      -1410.8, -1281.4, 3.4 },
    { nom = "B. E. Warehouse",        -2595.9, 1396.5, 8.7 },
    { nom = "parking de Stockyard",   -383.9, 1627.0, 3.7 },
    { nom = "Chatfield Storage",      133.6, 332.1, 3.3 },
    { nom = "Leonida Truck Stop",     -3271.6, -2961.4, 8.8 },
    { nom = "Brian's Marina",         -2519.2, -5888.1, 3.7 },
    { nom = "Safe Hands Storage",     -4392.6, -253.0, 13.1 },
    { nom = "Gray Storage",           -4712.4, 1814.3, 9.7 },
    { nom = "June Warehouse",         -6499.6, 3560.6, 4.3 },
    { nom = "A. C. Warehouse",        -2892.5, 3722.2, 18.0 },
    { nom = "Dock Coal Co.",          -3499.4, 7599.4, 73.2 },
}
local CAMIONNETTES = { "speedo", "rumpo", "burrito" }
local FOURNISSEUR = { nom = "Fournisseur", modele = "0xD13B84FEA300D58A" }

-- ---- Langues -------------------------------------------------------------------------------
-- Le mod est ecrit en francais. En anglais ou en espagnol, chaque texte est traduit au moment de l'afficher :
-- ses morceaux connus sont remplaces (les plus longs d'abord), les nombres et les noms restent. Le journal
-- (vise.log) reste en francais. Telephone, Parametres, Langue : Auto suit la langue du jeu.
local Lang = { code = "fr", memo = {}, n = 0, mots = nil, vu = nil }
Lang.liste = { "auto", "fr", "en", "es" }
Lang.noms = { auto = "Auto", fr = "Français", en = "English", es = "Español" }
-- francais, anglais, espagnol
Lang.textes = {
    { "(grand magasin)", "(big store)", "(tienda grande)" },
    { "(stock", "(stock", "(stock" },
    { ", vite.", ", fast.", ", rápido." },
    { ". Je paie", ". I'll pay", ". Pago" },
    { ". Viens avec un véhicule.", ". Come with a vehicle.", ". Ven con un vehículo." },
    { ": c'est vendu.", ": sold.", ": vendido." },
    { ": c'est à toi. Les armes y sont à l'abri.", ": it's yours. Weapons are safe in there.", ": es tuyo. Las armas están a salvo ahí." },
    { ": Coffre", ": Safe", ": Caja fuerte" },
    { ": fouiller", ": search", ": registrar" },
    { ": menu", ": menu", ": menú" },
    { ": ouvrir   Place :", ": open   Room:", ": abrir   Espacio:" },
    { ": ouvrir la planque", ": open the stash", ": abrir el escondite" },
    { ": Paramètres, Couleur", ": Settings, Color", ": Ajustes, Color" },
    { ": répondre", ": answer", ": responder" },
    { ": vider   Sac :", ": empty   Bag:", ": vaciar   Bolsa:" },
    { "? J'ai", "? I've got", "? Tengo" },
    { "Abandonner la caisse", "Drop the crate", "Abandonar la caja" },
    { "Abats le voleur", "Kill the thief", "Mata al ladrón" },
    { "Abats leur chef", "Kill their boss", "Mata a su jefe" },
    { "Accepter", "Accept", "Aceptar" },
    { "Acheter des armes", "Buy weapons", "Comprar armas" },
    { "Acheter ici", "Buy here", "Comprar aquí" },
    { "Acheté :", "Bought:", "Comprado:" },
    { "Alarme dans une armurerie, envoyez une patrouille.", "Alarm at a gun store, send a patrol.", "Alarma en una armería, envíen una patrulla." },
    { "Alarme déclenchée par un vendeur. Patrouille en route.", "Alarm triggered by a clerk. Patrol on the way.", "Un dependiente activó la alarma. Patrulla en camino." },
    { "Ambre", "Amber", "Ámbar" },
    { "Amène", "Bring", "Trae" },
    { "Annuler la livraison", "Cancel the delivery", "Cancelar la entrega" },
    { "Appeler le fournisseur", "Call the supplier", "Llamar al proveedor" },
    { "Approche ton véhicule, on charge pas ça à la main.", "Bring your vehicle closer, we're not carrying this by hand.", "Acerca tu vehículo, esto no se carga a mano." },
    { "arme.", "weapon.", "arma." },
    { "armes", "weapons", "armas" },
    { "Armes achetées", "Weapons bought", "Armas compradas" },
    { "armes déposées.", "weapons stored.", "armas guardadas." },
    { "Armes perdues", "Weapons lost", "Armas perdidas" },
    { "Armes rangées dans ton stock.", "Weapons added to your stock.", "Armas añadidas a tu stock." },
    { "armes reprises.", "weapons taken.", "armas recogidas." },
    { "Armes vendues", "Weapons sold", "Armas vendidas" },
    { "Armes volées", "Weapons stolen", "Armas robadas" },
    { "armes, n'importe lesquelles.", "weapons, any kind.", "armas, de cualquier tipo." },
    { "armes, peu importe lesquelles.", "weapons, whatever kind.", "armas, da igual cuáles." },
    { "armes.", "weapons.", "armas." },
    { "Atteins", "Reach", "Alcanza" },
    { "Au coffre", "In the safe", "En la caja fuerte" },
    { "au coffre", "to the safe", "a la caja fuerte" },
    { "Aucune arme", "No weapons", "Ninguna arma" },
    { "Basculer", "Tilt", "Inclinar" },
    { "Besoin de", "Need", "Necesito" },
    { "Bien reçu. Je passe un coup de fil.", "Got it. I'll make a call.", "Recibido. Hago una llamada." },
    { "Bilan", "Balance", "Balance" },
    { "Billets marqués : receleur", "Marked bills: fence", "Billetes marcados: perista" },
    { "Blanc", "White", "Blanco" },
    { "Bleu", "Blue", "Azul" },
    { "Box", "Storage", "Trastero" },
    { "Braquages", "Robberies", "Atracos" },
    { "Braquer le magasin", "Rob the store", "Atracar la tienda" },
    { "C'est réglé, plus personne te cherche. La prochaine fois, ce sera plus cher.", "Done, nobody's looking for you. Next time it'll cost more.", "Listo, nadie te busca. La próxima vez será más caro." },
    { "C'était un indic, marchandise perdue", "It was a snitch, goods lost", "Era un soplón, mercancía perdida" },
    { "Caisse : passe derrière le véhicule", "Crate: go behind the vehicle", "Caja: ponte detrás del vehículo" },
    { "Caisse : trouve le coffre d'un véhicule", "Crate: find a vehicle's trunk", "Caja: busca el maletero de un vehículo" },
    { "Caisse : viens en véhicule.", "Crate: come with a vehicle.", "Caja: ven con un vehículo." },
    { "Caisse abandonnée. Les armes sont perdues.", "Crate dropped. The weapons are lost.", "Caja abandonada. Las armas se perdieron." },
    { "Caisse rangée dans le coffre.", "Crate loaded in the trunk.", "Caja guardada en el maletero." },
    { "Camouflage", "Camo", "Camuflaje" },
    { "cash.", "cash.", "en efectivo." },
    { "Ce magasin vient d'être braqué.", "This store was just robbed.", "Esta tienda acaba de ser atracada." },
    { "Chargement :", "Loading:", "Cargando:" },
    { "Charger", "Load", "Cargar" },
    { "Cherche une vitrine ou un rayon   Sac :", "Find a display case or a shelf   Bag:", "Busca una vitrina o un estante   Bolsa:" },
    { "Cible", "Target", "Diana" },
    { "Classique", "Classic", "Clásico" },
    { "Client mort. Il a encore l'argent sur lui.", "Buyer's dead. He still has the money on him.", "Cliente muerto. Todavía lleva el dinero encima." },
    { "cm", "cm", "cm" },
    { "Coffre", "Safe", "Caja fuerte" },
    { "Commande de", "Order from", "Pedido de" },
    { "Commandes", "Orders", "Pedidos" },
    { "Couleur", "Color", "Color" },
    { "Coups de feu dans une armurerie, envoyez une patrouille.", "Shots fired at a gun store, send a patrol.", "Disparos en una armería, envíen una patrulla." },
    { "Dans ton sac", "In your bag", "En tu bolsa" },
    { "Dernier braquage", "Last robbery", "Último atraco" },
    { "Descends de ton véhicule.", "Get out of your vehicle.", "Bájate del vehículo." },
    { "devant les vitrines. Garde-le à l'œil", "at the display cases. Keep him covered", "frente a las vitrinas. No le quites el ojo" },
    { "dont", "including", "de ellos" },
    { "débloqué", "unlocked", "desbloqueado" },
    { "Débutant", "Rookie", "Novato" },
    { "Déjà en cours.", "Already in progress.", "Ya en curso." },
    { "Dépenses", "Spent", "Gastos" },
    { "Dépôt refusé.", "Deposit refused.", "Depósito rechazado." },
    { "Dépôt reçu :", "Deposit received:", "Depósito recibido:" },
    { "en liquide.", "in cash.", "en efectivo." },
    { "En pause, reviens", "Paused, come back", "En pausa, vuelve" },
    { "En planque", "In stashes", "En escondites" },
    { "en planque.", "stored.", "guardadas." },
    { "en trop sur toi : mis au coffre.", "too much on you: put in the safe.", "de más encima: a la caja fuerte." },
    { "En vente", "For sale", "En venta" },
    { "Encore", "Still", "Faltan" },
    { "Encore Entrée : acheter ici.", "Enter again: buy here.", "Enter otra vez: comprar aquí." },
    { "Encore Entrée : revendre.", "Enter again: sell it.", "Enter otra vez: venderlo." },
    { "Entre à pied dans le magasin pour le braquer.", "Walk into the store to rob it.", "Entra a pie en la tienda para atracarla." },
    { "Entrepôt", "Warehouse", "Almacén" },
    { "Envoi en cours...", "Sending...", "Enviando..." },
    { "Envoyer à la banque", "Send to the bank", "Enviar al banco" },
    { "Fermer", "Close", "Cerrar" },
    { "fermées", "closed", "cerrados" },
    { "ouvertes", "open", "abiertos" },
    { "refuse", "refuses", "se niega" },
    { "Finis d'abord ton travail.", "Finish your job first.", "Termina primero tu trabajo." },
    { "Flic corrompu", "Dirty cop", "Poli corrupto" },
    { "Fond", "Wallpaper", "Fondo" },
    { "Fouille le corps", "Search the body", "Registra el cuerpo" },
    { "Fouiller", "Search", "Registrar" },
    { "Fournisseur", "Supplier", "Proveedor" },
    { "Fournisseur :", "Supplier:", "Proveedor:" },
    { "Fusil d'assaut", "Assault rifle", "Rifle de asalto" },
    { "Fusil de précision", "Sniper rifle", "Francotirador" },
    { "Fusil à pompe", "Pump shotgun", "Escopeta" },
    { "Gains", "Earnings", "Ganancias" },
    { "Gang semé. Tu gardes ta marchandise.", "Gang lost. You keep your goods.", "Banda despistada. Te quedas la mercancía." },
    { "Garde-le à l'œil", "Keep him covered", "No le quites el ojo" },
    { "Gauche / droite", "Left / right", "Izquierda / derecha" },
    { "Glacier", "Glacier", "Glaciar" },
    { "Hauteur", "Height", "Altura" },
    { "Ici", "Here", "Aquí" },
    { "Il me faut", "I need", "Necesito" },
    { "Il n'y en a pas ici.", "There are none here.", "Aquí no hay." },
    { "Il s'en occupe déjà.", "He's already on it.", "Ya se está encargando." },
    { "Il te faut le niveau", "You need the level", "Necesitas el nivel" },
    { "Il veut", "He wants", "Quiere" },
    { "Indics croisés", "Snitches met", "Soplones encontrados" },
    { "J'ai du bon matos. Rejoins-moi ici :", "Got good stuff. Meet me here:", "Tengo buen material. Ven aquí:" },
    { "J'ai pas pu venir. Rappelle plus tard.", "Couldn't make it. Call back later.", "No pude ir. Llama más tarde." },
    { "J'ai plus rien en stock. Rappelle dans", "I'm out of stock. Call back in", "No me queda nada. Llama en" },
    { "J'ai rien pu faire, ils te voient. Je te rends ton fric.", "Couldn't do anything, they can see you. Here's your money back.", "No pude hacer nada, te están viendo. Te devuelvo la pasta." },
    { "Je bouge. Rappelle-moi.", "I'm moving. Call me back.", "Me voy. Llámame." },
    { "Je t'attends au point. Viens seul.", "I'm waiting at the spot. Come alone.", "Te espero en el punto. Ven solo." },
    { "La planque est pleine.", "The stash is full.", "El escondite está lleno." },
    { "La planque est vide.", "The stash is empty.", "El escondite está vacío." },
    { "La police a repris les armes volées.", "The police took back the stolen weapons.", "La policía recuperó las armas robadas." },
    { "La police a saisi la marchandise.", "The police seized the goods.", "La policía incautó la mercancía." },
    { "La police a saisi ta caisse d'armes.", "The police seized your weapon crate.", "La policía incautó tu caja de armas." },
    { "La police a tout saisi :", "The police seized everything:", "La policía lo incautó todo:" },
    { "Laisse tomber, j'ai trouvé ailleurs.", "Forget it, I found someone else.", "Olvídalo, encontré a otro." },
    { "Le coffre est vide.", "The safe is empty.", "La caja fuerte está vacía." },
    { "Le corps a disparu avec l'argent.", "The body is gone with the money.", "El cuerpo desapareció con el dinero." },
    { "Le suspect est encore sur place. On envoie des renforts.", "Suspect still on site. Sending backup.", "El sospechoso sigue en el lugar. Enviamos refuerzos." },
    { "Le vendeur va appuyer sur l'alarme : vise-le !", "The clerk is going for the alarm: aim at him!", "El dependiente va a la alarma: ¡apúntale!" },
    { "Les armes volées sont perdues.", "The stolen weapons are lost.", "Las armas robadas se perdieron." },
    { "Les flics ! Grouille, finis de charger !", "Cops! Hurry, finish loading!", "¡La poli! ¡Rápido, termina de cargar!" },
    { "Leur chef est mort. Il a l'argent sur lui.", "Their boss is dead. He has the money on him.", "Su jefe está muerto. Lleva el dinero encima." },
    { "Leur chef est à terre. Fouille-le.", "Their boss is down. Search him.", "Su jefe está en el suelo. Regístralo." },
    { "Livraison annulée.", "Delivery cancelled.", "Entrega cancelada." },
    { "m, sur ta carte", "m, on your map", "m, en tu mapa" },
    { "Maison", "House", "Casa" },
    { "Marchand d'armes", "Arms Dealer", "Mercader de armas" },
    { "Mauvais endroit, on annule. Rien de perdu.", "Bad spot, we call it off. Nothing lost.", "Mal sitio, lo cancelamos. No se pierde nada." },
    { "Mauvais endroit. Rappelle-moi, on change de place.", "Bad spot. Call me back, we'll move.", "Mal sitio. Llámame, cambiamos de lugar." },
    { "Max", "Max", "Máx" },
    { "Meilleure vente", "Best sale", "Mejor venta" },
    { "Merci pour les preuves. Bouge plus, police !", "Thanks for the evidence. Freeze, police!", "Gracias por las pruebas. ¡Quieto, policía!" },
    { "Merde, un flic nous a vus !", "Shit, a cop saw us!", "¡Mierda, un poli nos vio!" },
    { "Militaire", "Military", "Militar" },
    { "min", "min", "min" },
    { "Mitraillette", "SMG", "Subfusil" },
    { "Mitrailleuse", "Machine gun", "Ametralladora" },
    { "Muet", "Muted", "Silencio" },
    { "Nickel. Je te rappelle.", "Perfect. I'll call you again.", "Perfecto. Te vuelvo a llamar." },
    { "Niveau", "Level", "Nivel" },
    { "Niveau perdu :", "Level lost:", "Nivel perdido:" },
    { "Noir", "Black", "Negro" },
    { "Non, non, je touche à rien !", "No, no, I'm not touching anything!", "¡No, no, no toco nada!" },
    { "Nouveau niveau :", "New level:", "Nuevo nivel:" },
    { "Nuit", "Night", "Noche" },
    { "Numéro inconnu", "Unknown number", "Número desconocido" },
    { "Ok, je repars.", "Ok, I'm leaving.", "Vale, me voy." },
    { "Ok, ok ! Tire pas ! Prends ce que tu veux.", "Ok, ok! Don't shoot! Take what you want.", "¡Vale, vale! ¡No dispares! Llévate lo que quieras." },
    { "On m'a donné ton numéro.", "Someone gave me your number.", "Me dieron tu número." },
    { "On paie pas les types comme toi. Descendez-le !", "We don't pay guys like you. Take him down!", "No le pagamos a tipos como tú. ¡Acabad con él!" },
    { "On part en guerre. Il nous faut", "We're going to war. We need", "Nos vamos a la guerra. Necesitamos" },
    { "On te prépare la caisse", "Your crate is being prepared", "Te preparan la caja" },
    { "On veut", "We want", "Queremos" },
    { "Or", "Gold", "Oro" },
    { "Or : atteins", "Gold: reach", "Oro: alcanza" },
    { "Paramètres", "Settings", "Ajustes" },
    { "Pas assez d'argent.", "Not enough money.", "No tienes suficiente dinero." },
    { "Pas d'endroit discret par ici. Change de quartier.", "No quiet spot around here. Change neighborhood.", "No hay sitio discreto por aquí. Cambia de barrio." },
    { "Pencher", "Lean", "Ladear" },
    { "Pistolet", "Pistol", "Pistola" },
    { "Placer le sac", "Place the bag", "Colocar la bolsa" },
    { "Planque", "Stash", "Escondite" },
    { "Planques", "Stashes", "Escondites" },
    { "planques.", "stashes.", "escondites." },
    { "Plus loin", "Further", "Más lejos" },
    { "Plus personne derrière. Butin à l'abri.", "Nobody behind you. Loot is safe.", "Nadie te sigue. Botín a salvo." },
    { "Plus rien. Reviens dans", "Sold out. Come back in", "No queda nada. Vuelve en" },
    { "Poches vidées.", "Pockets emptied.", "Bolsillos vaciados." },
    { "Police :", "Police:", "Policía:" },
    { "pour", "for", "por" },
    { "Prends la caisse, et mets-la vite dans ton coffre.", "Take the crate and put it in your trunk, fast.", "Coge la caja y métela rápido en el maletero." },
    { "Pris sur les corps", "Taken from bodies", "Sacado de cuerpos" },
    { "pris.", "taken.", "cogidos." },
    { "Radio de police", "Police radio", "Radio policial" },
    { "Range d'abord ta caisse dans un coffre.", "Put your crate in a trunk first.", "Primero guarda tu caja en un maletero." },
    { "Range d'abord ta caisse.", "Put your crate away first.", "Primero guarda tu caja." },
    { "Ranger la caisse", "Load the crate", "Guardar la caja" },
    { "Refuser", "Decline", "Rechazar" },
    { "Remettre à zéro", "Reset", "Restablecer" },
    { "Remplir mes poches", "Fill my pockets", "Llenar mis bolsillos" },
    { "Rendez-vous ici :", "Meet here:", "Cita aquí:" },
    { "Renforts :", "Backup:", "Refuerzos:" },
    { "Renvoyer le fournisseur", "Send the supplier away", "Despedir al proveedor" },
    { "Retour", "Back", "Volver" },
    { "Revendeur", "Dealer", "Revendedor" },
    { "Revendre", "Sell it", "Revender" },
    { "Revolver", "Revolver", "Revólver" },
    { "Rien sur toi.", "Nothing on you.", "No llevas nada." },
    { "Rose", "Pink", "Rosa" },
    { "Rouge", "Red", "Rojo" },
    { "Roulotte", "Trailer", "Caravana" },
    { "Répertoire", "Contacts", "Contactos" },
    { "Réputation", "Reputation", "Reputación" },
    { "Sac plein, file !", "Bag full, get out!", "¡Bolsa llena, lárgate!" },
    { "Sors d'abord du magasin.", "Get out of the store first.", "Primero sal de la tienda." },
    { "Statistiques", "Stats", "Estadísticas" },
    { "Stock", "Stock", "Stock" },
    { "Stock plein. Vends des armes, ou dépose-les dans une planque.", "Stock full. Sell weapons, or store them in a stash.", "Stock lleno. Vende armas o guárdalas en un escondite." },
    { "Stock vide. Appelle le fournisseur.", "Out of stock. Call the supplier.", "Sin stock. Llama al proveedor." },
    { "Succès débloqué : le téléphone en or ! Bienvenue parmi les grands.", "Achievement unlocked: the gold phone! Welcome to the big leagues.", "Logro desbloqueado: ¡el teléfono de oro! Bienvenido a las grandes ligas." },
    { "sur la table.", "on the table.", "sobre la mesa." },
    { "Sur ta carte", "On your map", "En tu mapa" },
    { "Sur toi", "On you", "Encima" },
    { "sur toi.", "back on you.", "encima." },
    { "Sème d'abord la police.", "Lose the cops first.", "Primero despista a la policía." },
    { "Sème la police :", "Lose the cops:", "Despista a la policía:" },
    { "t'a volé la marchandise.", "stole your goods.", "te robó la mercancía." },
    { "T'as", "Got", "¿Tienes" },
    { "T'as signé ton arrêt de mort !", "You just signed your death warrant!", "¡Acabas de firmar tu sentencia de muerte!" },
    { "T'as tué mon associé ? Fais gaffe à toi.", "You killed my partner? Watch yourself.", "¿Mataste a mi socio? Cuidado con lo que haces." },
    { "T'aurais pas dû venir seul. Donne tout !", "Shouldn't have come alone. Hand it all over!", "No debiste venir solo. ¡Dámelo todo!" },
    { "Ta caisse d'armes est perdue.", "Your weapon crate is lost.", "Tu caja de armas se perdió." },
    { "Temps de jeu", "Play time", "Tiempo de juego" },
    { "Tes poches sont pleines.", "Your pockets are full.", "Tus bolsillos están llenos." },
    { "Toi", "You", "Tú" },
    { "toi > ici", "you > here", "tú > aquí" },
    { "Ton argent reste au coffre", "Your money stays in the safe", "Tu dinero sigue en la caja fuerte" },
    { "Ton stock est plein.", "Your stock is full.", "Tu stock está lleno." },
    { "Total", "Total", "Total" },
    { "Tourner", "Turn", "Girar" },
    { "Tous les magasins ont été braqués. Attends un peu.", "Every store has been robbed. Wait a bit.", "Todas las tiendas fueron atracadas. Espera un poco." },
    { "Tout déposer", "Store everything", "Guardar todo" },
    { "Tout reprendre", "Take everything", "Recoger todo" },
    { "Trafiquant", "Trafficker", "Traficante" },
    { "Trop chaud pour lui.", "Too hot for him.", "Demasiado caliente para él." },
    { "Trop de monde ici. On laisse tomber.", "Too many people here. Forget it.", "Demasiada gente aquí. Lo dejamos." },
    { "Trop de monde ici. Rappelle-moi, on change d'endroit.", "Too many people here. Call me back, we'll move.", "Demasiada gente aquí. Llámame, cambiamos de sitio." },
    { "Trop désert ici, on se ferait remarquer. Rejoins-moi là.", "Too empty here, we'd stand out. Meet me there.", "Demasiado desierto, llamaríamos la atención. Ven aquí." },
    { "Trop long. Je suis parti.", "Took too long. I'm gone.", "Tardaste mucho. Me fui." },
    { "Trop près d'un Ammu-Nation.", "Too close to an Ammu-Nation.", "Demasiado cerca de un Ammu-Nation." },
    { "Trop près de ta planque.", "Too close to your stash.", "Demasiado cerca de tu escondite." },
    { "Trop tard.", "Too late.", "Demasiado tarde." },
    { "Trouver un Ammu-Nation", "Find an Ammu-Nation", "Buscar un Ammu-Nation" },
    { "Tu as déjà", "You already have", "Ya tienes" },
    { "Tu as laissé l'argent derrière toi.", "You left the money behind.", "Dejaste el dinero atrás." },
    { "Tu as perdu la marchandise de la livraison.", "You lost the delivery goods.", "Perdiste la mercancía de la entrega." },
    { "Tu as perdu la moitié de tes armes :", "You lost half your weapons:", "Perdiste la mitad de tus armas:" },
    { "Tu as une commande en cours.", "You have an order in progress.", "Tienes un pedido en curso." },
    { "Tu n'as rien sur toi. Passe à ta planque.", "You have nothing on you. Go to your stash.", "No llevas nada. Pasa por tu escondite." },
    { "Tu n'en as pas sur toi.", "You don't have any on you.", "No llevas ninguna." },
    { "Tu n'es pas recherché.", "You're not wanted.", "No te buscan." },
    { "Tu ne peux pas porter plus.", "You can't carry more.", "No puedes llevar más." },
    { "Tu pars les mains vides.", "You leave empty-handed.", "Te vas con las manos vacías." },
    { "Tu remplis le sac :", "Filling the bag:", "Llenando la bolsa:" },
    { "Tu te fous de moi ? Laisse tomber.", "Are you kidding me? Forget it.", "¿Te burlas de mí? Olvídalo." },
    { "Téléphone en or", "Gold phone", "Móvil de oro" },
    { "Un vendeur s'est enfui. Braquage dans une armurerie.", "A clerk ran away. Robbery at a gun store.", "Un dependiente huyó. Atraco en una armería." },
    { "Une planque les aurait protégées", "A stash would have kept them safe", "Un escondite las habría protegido" },
    { "Vendeur", "Clerk", "Dependiente" },
    { "Vendre", "Sell", "Vender" },
    { "Vente en cours", "Sale in progress", "Venta en curso" },
    { "Ventes", "Sales", "Ventas" },
    { "Ventes aux gangs", "Sales to gangs", "Ventas a bandas" },
    { "Vide-la d'abord.", "Empty it first.", "Vacíalo primero." },
    { "Vise le vendeur :", "Aim at the clerk:", "Apunta al dependiente:" },
    { "Voleur semé. Tu gardes ta marchandise.", "Thief lost. You keep your goods.", "Ladrón despistado. Te quedas la mercancía." },
    { "Voleur à terre. Fouille-le.", "Thief down. Search him.", "Ladrón en el suelo. Regístralo." },
    { "Voleurs abattus", "Thieves killed", "Ladrones abatidos" },
    { "Volume", "Volume", "Volumen" },
    { "Véhicule obligatoire", "Vehicle required", "Vehículo obligatorio" },
    { "Y a personne dans ce quartier. On remet ça.", "Nobody around here. Let's do it another time.", "No hay nadie en este barrio. Lo dejamos para otra." },
    { "Y a un flic tout près. Attends qu'il parte.", "There's a cop nearby. Wait for him to leave.", "Hay un poli cerca. Espera a que se vaya." },
    { "À l'abri dans tes planques :", "Safe in your stashes:", "A salvo en tus escondites:" },
    { "Langue", "Language", "Idioma" },
    { "acheter un téléphone jetable", "buy a burner phone", "comprar un móvil desechable" },
    { "Pas de téléphone jetable.", "No burner phone.", "No tienes móvil desechable." },
    { "Boutique d'électronique", "Electronics store", "Tienda de electrónica" },
    { "Téléphone jetable acheté.", "Burner phone bought.", "Móvil desechable comprado." },
    { "La police a saisi ton téléphone jetable.", "The cops seized your burner phone.", "La poli te ha quitado el móvil desechable." },
    { "Rachètes-en un dans une boutique d'électronique", "Buy a new one at an electronics store", "Compra otro en una tienda de electrónica" },
    { ": téléphone", ": phone", ": móvil" },
    { "Déposé à la banque.", "Deposited in the bank.", "Depositado en el banco." },
    { "Manette", "Controller", "Mando" },
    { "croix", "D-pad", "cruceta" },
    { "Aucune", "None", "Ninguno" },
    { "parking de Stockyard", "Stockyard parking lot", "estacionamiento de Stockyard" },
}

function Lang.lettre(b)
    return b ~= nil and (b >= 65 and b <= 90 or b >= 97 and b <= 122 or b >= 128)
end

function Lang.t(s)
    if Lang.code == "fr" or type(s) ~= "string" or s == "" then
        return s
    end
    local r = Lang.memo[s]
    if r ~= nil then
        return r
    end
    if Lang.mots == nil then
        local k = Lang.code == "en" and 2 or 3
        Lang.mots = {}
        for _, l in ipairs(Lang.textes) do
            table.insert(Lang.mots, { l[1], l[k] })
        end
        table.sort(Lang.mots, function(a, b) return #a[1] > #b[1] end)
    end
    local out, pris = s, {}
    for _, m in ipairs(Lang.mots) do
        local fr, debut = m[1], 1
        while true do
            local a, b = string.find(out, fr, debut, true)
            if a == nil then
                break
            end
            -- un mot entier seulement : "Or" ne se remplace pas au milieu d'un autre mot
            if (not Lang.lettre(string.byte(fr, 1)) or not Lang.lettre(string.byte(out, a - 1)))
                and (not Lang.lettre(string.byte(fr, #fr)) or not Lang.lettre(string.byte(out, b + 1))) then
                pris[#pris + 1] = m[2]
                local marque = "\1" .. #pris .. "\2"
                out = string.sub(out, 1, a - 1) .. marque .. string.sub(out, b + 1)
                debut = a + #marque
            else
                debut = a + 1
            end
        end
    end
    out = string.gsub(out, "\1(%d+)\2", function(k) return pris[tonumber(k)] end)
    out = string.gsub(out, " ([:!?])", "%1")         -- "Sac : 3" devient "Bag: 3"
    if Lang.n > 3000 then
        Lang.memo, Lang.n = {}, 0
    end
    Lang.memo[s], Lang.n = out, Lang.n + 1
    return out
end

local Dessin = require("ui_kit_draw")
-- Tout ce qui s'affiche passe par la : textes traduits, largeurs mesurees sur le texte traduit
local D = setmetatable({
    text = function(s, ...) return Dessin.text(Lang.t(s), ...) end,
    measure = function(s, ...) return Dessin.measure(Lang.t(s), ...) end,
}, { __index = Dessin })
local WorldNav = require("world_nav")
local Npc = require("npc_director")
local Prompt = require("prompt_helpers")

local BANQUE, PORTEFEUILLE = 0x545AA73A, 0x96F2DE61
-- telephone et menus du jeu, bloques pendant que notre menu est ouvert (les fleches l'ouvriraient)
local BLOQUER = { 0x911CB09E, 0x4403F97F, 0xAD7FCC5B, 0x65F9EC5B, 0x43DBF61F, 0x308588E6, 0x4CF871D0 }
-- la pause du jeu, bloquee tant qu'Echap sert a fermer un SMS ou notre menu
local PAUSE = { vise.joaat("INPUT_FRONTEND_PAUSE"), vise.joaat("INPUT_FRONTEND_PAUSE_ALTERNATE") }
-- a la manette, A, B et la croix serviraient aussi au jeu (sauter, frapper, recharger...) : bloques pendant le menu
local BLOQUER_MANETTE = {}
for _, nom in ipairs({ "INPUT_JUMP", "INPUT_SPRINT", "INPUT_MELEE_ATTACK", "INPUT_MELEE_ATTACK_LIGHT", "INPUT_MELEE_ATTACK_HEAVY",
    "INPUT_RELOAD", "INPUT_CONTEXT", "INPUT_CONTEXT_Y", "INPUT_INTERACT_OPTION", "INPUT_PHONE", "INPUT_ENTER", "INPUT_COVER",
    "INPUT_SELECT_WEAPON", "INPUT_HUD_QUICK_SELECT_NEXT_ITEM", "INPUT_HUD_QUICK_SELECT_PREV_ITEM", "INPUT_HUD_QUICK_SELECT_NEXT_WHEEL" }) do
    table.insert(BLOQUER_MANETTE, vise.joaat(nom))
end

local equipe = Npc.Director.new()
local reperes = WorldNav.BlipTracker.new()

local temps = 0
local sauve = { stock = {}, coffre = 0, points = 0, ventes = 0, gains = 0, ouvert = false, horloge = 0, braques = {}, fourn = { n = 0 },
    planques = {}, flic = { n = 0, a = 0 },
    sac = { cote = 0, recul = 0, haut = 0, tourne = 0, bascule = 0, penche = 0, poses = {}, mesure = 3 },
    tel = { volume = 100, coque = 1, fond = 1, langue = "auto" }, dore = false,
    stats = { vendues = 0, meilleure = 0, gangs = 0, achetees = 0, depense = 0, braquages = 0, volees = 0, voleurs = 0,
        pris = 0, indics = 0, perdues = 0 } }
local a_sauver, sauver_a = false, 0
local offre = nil              -- la commande proposee
local livraison = nil          -- la commande acceptee
local contact = nil            -- le fournisseur, quand tu l'as appele
local recherche = nil          -- un lieu de rendez-vous en train d'etre cherche
local braquage = nil           -- le braquage en cours, puis la fuite
local prochaine = 0            -- moment de la prochaine commande
local vide_dit = false
local mort_depuis, arrete_depuis = nil, nil
local px, py, pz, moi = 0, 0, 0, nil
local a_pied = true
local vehicule_joueur = nil    -- le dernier vehicule que tu as conduit
local caisse = nil             -- la caisse que tu portes : etape, t, h, ...
-- Les coques et les fonds d'ecran. encre = le texte, clair = le texte de la ligne choisie
local Tel = {
    coques = {
        { nom = "Noir",       image = "telephone",       teinte = { 27, 30, 34, 1 } },
        { nom = "Blanc",      image = "coque_blanc",     teinte = { 214, 218, 223, 1 } },
        { nom = "Rouge",      image = "coque_rouge",     teinte = { 150, 24, 32, 1 } },
        { nom = "Bleu",       image = "coque_bleu",      teinte = { 28, 78, 152, 1 } },
        { nom = "Rose",       image = "coque_rose",      teinte = { 214, 84, 158, 1 } },
        { nom = "Militaire",  image = "coque_militaire", teinte = { 76, 84, 52, 1 } },
        { nom = "Or",         image = "coque_or",        teinte = { 206, 154, 42, 1 }, dore = true },
    },
    fonds = {
        { nom = "Classique",  encre = { 24, 34, 15 }, clair = { 176, 194, 130, 1 } },
        { nom = "Ambre",      image = "fond_ambre",   encre = { 58, 28, 4 },     clair = { 240, 180, 76, 1 } },
        { nom = "Glacier",    image = "fond_glacier", encre = { 14, 36, 62 },    clair = { 180, 212, 232, 1 } },
        { nom = "Vice City",  image = "fond_vice",    encre = { 74, 18, 66 },    clair = { 253, 206, 190, 1 } },
        { nom = "Nuit",       image = "fond_nuit",    encre = { 236, 240, 255 }, clair = { 28, 22, 66, 1 } },
        { nom = "Camouflage", image = "fond_camo",    encre = { 24, 28, 10 },    clair = { 168, 173, 128, 1 } },
        { nom = "Cible",      image = "fond_cible",   encre = { 255, 214, 206 }, clair = { 48, 12, 16, 1 } },
    },
}
local menu = { ouvert = false, page = "accueil", choix = 1, lignes = {}, msg = "", msg_fin = 0, qte = 1,
    pos = 0, premiere = 1, heure = "--:--", heure_a = 0, appui = nil, appui_fin = 0 }
local note = nil                -- le SMS affiche : qui, texte, detail, debut, fin

-- ---- Outils ---------------------------------------------------------------------------------
local function journal(texte)
    vise.log("vente_armes: " .. texte)
end

-- Le temps reel en millisecondes, pour trouver ce qui fige le jeu
local Outils = {}              -- des fonctions rangees ici : Luau limite le nombre de variables
local Mesure = { vus = {}, n = 0, etat = nil, cout = 0 }
function Mesure.ms()
    if type(vise.perf) == "table" and type(vise.perf.now_ms) == "function" then
        return vise.perf.now_ms()
    end
    return 0
end

local deja_dit = {}
local function appel(nom, sig, ...)
    local debut = Mesure.ms()
    local ok, a, b, c = pcall(vise.native.call, nom, sig, ...)
    local duree = Mesure.ms() - debut
    if duree > 25 and (Mesure.vus[nom] or 0) < 3 then
        Mesure.vus[nom] = (Mesure.vus[nom] or 0) + 1
        journal(string.format("mesure : %s a pris %.0f ms", nom, duree))
    end
    if ok then
        return a, b, c
    end
    if not deja_dit[nom] then
        deja_dit[nom] = true
        journal(nom .. " a échoué : " .. tostring(a))
    end
    return nil
end

local function argent(n)
    local s = tostring(math.floor(n + 0.5))
    local r = ""
    local sep = Lang.code == "en" and "," or Lang.code == "es" and "." or "\194\160"
    while #s > 3 do
        r = sep .. string.sub(s, -3) .. r      -- espace insecable en francais : un prix ne se coupe pas
        s = string.sub(s, 1, -4)
    end
    return Lang.code == "en" and "$" .. s .. r or s .. r .. "\194\160$"
end

-- La langue voulue (Parametres), ou celle du jeu
function Lang.choisir()
    local voulu = sauve.tel.langue
    if voulu == "auto" then
        local jeu = appel("LOCALIZATION::GET_CURRENT_LANGUAGE", "->i32")
        voulu = ({ [1] = "fr", [4] = "es", [11] = "es" })[jeu] or "en"
        if Lang.vu ~= jeu then
            Lang.vu = jeu
            journal("langue : le jeu dit " .. tostring(jeu) .. ", le mod parle " .. voulu)
        end
    end
    if voulu ~= Lang.code then
        Lang.code, Lang.memo, Lang.n, Lang.mots = voulu, {}, 0, nil
    end
end

local function son(nom)
    if sauve.tel.volume > 0 and type(vise.audio) == "table" then
        pcall(vise.audio.play, "vente_armes/" .. nom .. (sauve.tel.volume == 50 and "_50" or "") .. ".wav")
    end
end

-- Un SMS discret en bas a gauche : il ne bloque rien et part tout seul.
-- qui = l'expediteur (ou nil), detail = une petite ligne en plus (ou nil)
local function dire(qui, texte, detail)
    if detail == "" then
        detail = nil
    end
    journal("[" .. (qui or "-") .. "] " .. texte .. (detail and " | " .. detail or ""))
    note = { qui = qui, texte = texte, detail = detail, debut = temps,
        fin = temps + math.min(6.5, 3 + 0.04 * (#texte + #(detail or ""))) }
    if qui ~= nil then
        son("sms")
    end
end

local function distance(x, y, z)
    return math.sqrt((x - px) * (x - px) + (y - py) * (y - py) + (z - pz) * (z - pz))
end

local function existe(h)
    return h ~= nil and appel("ENTITY::DOES_ENTITY_EXIST", "h->b", h) == true
end

local function est_mort(h)
    return appel("ENTITY::IS_ENTITY_DEAD", "h->b", h) == true
end

-- true une seule fois quand la touche descend
local enfoncee = {}
local Manette = { vu = false, tenu = {}, frais = {}, boutons = { "DPAD_UP", "DPAD_DOWN", "DPAD_LEFT", "DPAD_RIGHT", "A", "B" } }
local function touche(nom)
    local ok, v = pcall(vise.input.is_down, nom)
    local bas = ok and v == true
    local avant = enfoncee[nom]
    enfoncee[nom] = bas
    if bas and avant == false then
        Manette.vu = false          -- le clavier sert : les aides montrent ses touches
    end
    return bas and avant == false
end

-- La manette, lue une fois par image : tenu = enfonce, frais = vient d'etre enfonce
function Manette.lire()
    if not REGLAGES.manette or type(vise.input.pad_is_down) ~= "function" then
        return
    end
    local liste = { REGLAGES.manette_menu[1], REGLAGES.manette_menu[2], REGLAGES.manette_agir[1], REGLAGES.manette_agir[2] }
    for _, nom in ipairs(Manette.boutons) do
        table.insert(liste, nom)
    end
    local lu = {}
    for _, nom in ipairs(liste) do
        if not lu[nom] then
            lu[nom] = true
            local ok, v = pcall(vise.input.pad_is_down, nom)
            local bas = ok and v == true
            Manette.frais[nom] = bas and Manette.tenu[nom] == false
            Manette.tenu[nom] = bas
            if Manette.frais[nom] then
                Manette.vu = true
                if not Manette.dite then
                    Manette.dite = true
                    local ok2, genre = pcall(vise.input.pad_type)
                    journal("manette : " .. nom .. " reçu, " .. (ok2 and tostring(genre) or "?") .. ", bouton à tenir " .. REGLAGES.manette_menu[1])
                end
            end
        end
    end
end

-- Le bouton a tenir : "aucune" = seulement le clavier ouvre le telephone
Manette.choix = { "RS", "RB", "LB", "BACK", "aucune" }
function Manette.regler(b)
    b = table.find(Manette.choix, b) ~= nil and b or "RS"
    REGLAGES.manette_menu, REGLAGES.manette_agir = { b, "DPAD_LEFT" }, { b, "DPAD_RIGHT" }
end
Manette.regler(REGLAGES.manette_bouton)

function Manette.montrer(b)
    return b == "aucune" and "Aucune" or (({ RS = "R3", BACK = "View" })[b] or b) .. " + croix"
end

function Manette.combo(c)
    return Manette.frais[c[2]] == true and Manette.tenu[c[1]] == true
end

-- Le nom de la touche a montrer : clavier, ou manette si c'est elle qui a servi en dernier
function Manette.nom(quoi)
    local c = quoi == "menu" and REGLAGES.manette_menu or REGLAGES.manette_agir
    if Manette.vu and c ~= nil and c[1] ~= "aucune" then
        local fleche = ({ DPAD_LEFT = "<", DPAD_RIGHT = ">", DPAD_UP = "^", DPAD_DOWN = "v" })[c[2]] or c[2]
        return (({ RS = "R3", BACK = "View" })[c[1]] or c[1]) .. "+" .. fleche
    end
    return quoi == "menu" and REGLAGES.touche_menu or REGLAGES.touche_agir
end

-- ---- Sauvegarde -----------------------------------------------------------------------------
-- Les planques : tu en achetes une la ou tu es. prix en dollars, place = armes au maximum
Outils.planques = {
    roulotte = { nom = "Roulotte", prix = 15000, place = 50 },
    box = { nom = "Box", prix = 40000, place = 125 },
    maison = { nom = "Maison", prix = 100000, place = 250 },
    entrepot = { nom = "Entrepôt", prix = 250000, place = 500 },
}
Outils.genres = { "roulotte", "box", "maison", "entrepot" }

local function nombre(v)
    if type(v) == "number" and v == v and v >= 0 and v < 1e12 then
        return math.floor(v)
    end
    return 0
end

local function charger()
    local ok, v = pcall(vise.storage.get, "etat")
    if not ok or type(v) ~= "table" then
        v = { telephone = false }       -- nouvelle partie : le telephone jetable s'achete d'abord
    end
    sauve.telephone = v.telephone ~= false
    sauve.boutiques = {}
    for _, b in ipairs(type(v.boutiques) == "table" and v.boutiques or {}) do
        if type(b) == "table" and type(b.x) == "number" and type(b.y) == "number" and type(b.z) == "number" and #sauve.boutiques < 30 then
            sauve.boutiques[#sauve.boutiques + 1] = { x = b.x, y = b.y, z = b.z }
        end
    end
    local stock = type(v.stock) == "table" and v.stock or {}
    for i = 1, #ARMES do
        local id = ARMES[i].id
        sauve.stock[id] = nombre(stock[id])
    end
    sauve.points = math.min(REGLAGES.points_max, nombre(v.points))
    sauve.ventes, sauve.gains = nombre(v.ventes), nombre(v.gains)
    sauve.ouvert = v.ouvert == true
    sauve.coffre = nombre(v.coffre)
    sauve.horloge = nombre(v.horloge)
    if type(v.stats) == "table" then
        for nom in pairs(sauve.stats) do
            sauve.stats[nom] = nombre(v.stats[nom])
        end
    end
    if type(v.dernier) == "table" and type(v.dernier.nom) == "string" and type(v.dernier.sac) == "table" then
        local sac = {}
        for i = 1, #ARMES do
            local n = nombre(v.dernier.sac[ARMES[i].id])
            sac[ARMES[i].id] = n > 0 and n or nil
        end
        sauve.dernier = { nom = v.dernier.nom, sac = sac }
    end
    if type(v.sac) == "table" then
        for nom, n in pairs(sauve.sac) do
            if type(n) == "number" and type(v.sac[nom]) == "number" then
                sauve.sac[nom] = v.sac[nom]
            end
        end
        -- mesure 3 : depuis 2.29 le sac est porte comme dans le jeu ; les poses d'avant sont refaites
        for qui, p in pairs(type(v.sac.poses) == "table" and v.sac.mesure == 3 and v.sac.poses or {}) do
            if type(p) == "table" and type(p.os) == "number" and type(p.x) == "number" and type(p.y) == "number" and type(p.z) == "number"
                and type(p.a) == "number" and type(p.b) == "number" and type(p.c) == "number" then
                sauve.sac.poses[qui] = p
            end
        end
    end
    if type(v.tel) == "table" then
        local c, f = nombre(v.tel.coque), nombre(v.tel.fond)
        sauve.tel.coque = Tel.coques[c] ~= nil and c or 1
        sauve.tel.fond = Tel.fonds[f] ~= nil and f or 1
        sauve.tel.volume = (v.tel.volume == 50 or v.tel.volume == 0) and v.tel.volume or 100
        sauve.tel.langue = Lang.noms[v.tel.langue] ~= nil and v.tel.langue or "auto"
        sauve.tel.manette = table.find(Manette.choix, v.tel.manette) ~= nil and v.tel.manette or nil
        Manette.regler(sauve.tel.manette or REGLAGES.manette_bouton)
    end
    for _, p in ipairs(type(v.planques) == "table" and v.planques or {}) do
        if type(p) == "table" and Outils.planques[p.genre] ~= nil and type(p.x) == "number" and type(p.y) == "number"
            and type(p.z) == "number" then
            local s = {}
            for i = 1, #ARMES do
                s[ARMES[i].id] = nombre(type(p.stock) == "table" and p.stock[ARMES[i].id])
            end
            sauve.planques[#sauve.planques + 1] = { genre = p.genre, x = p.x, y = p.y, z = p.z, stock = s }
        end
    end
    if type(v.flic) == "table" then
        sauve.flic = { n = math.min(4, nombre(v.flic.n)), a = nombre(v.flic.a) }
    end
    sauve.dore = v.dore == true or sauve.points >= NIVEAUX[#NIVEAUX].points
    if type(v.fourn) == "table" then
        sauve.fourn.n = nombre(v.fourn.n)
        sauve.fourn.debut = type(v.fourn.debut) == "number" and v.fourn.debut or nil
    end
    -- la partie s'est arretee avec une caisse dans les mains : les armes sont rangees
    if type(v.caisse) == "table" and sauve.stock[v.caisse.id] ~= nil then
        sauve.stock[v.caisse.id] = sauve.stock[v.caisse.id] + nombre(v.caisse.n)
    end
    local braques = type(v.braques) == "table" and v.braques or {}
    for i = 1, #MAGASINS do
        local fin = nombre(braques["m" .. i])
        if fin > sauve.horloge then
            sauve.braques["m" .. i] = fin
        end
    end
end

local function a_enregistrer()
    a_sauver = true
    sauver_a = temps + 1
end

-- Ajoute n a une statistique (a_enregistrer est appele par ceux qui s'en servent)
local function compter(nom, n)
    sauve.stats[nom] = sauve.stats[nom] + (n or 1)
end

local function niveau()
    local n = 1
    for i = 2, #NIVEAUX do
        if sauve.points >= NIVEAUX[i].points then
            n = i
        end
    end
    return n
end

local succes = false            -- le telephone en or vient d'etre debloque : a annoncer

local function ajouter_points(p)
    local avant = niveau()
    sauve.points = math.max(0, math.min(REGLAGES.points_max, sauve.points + p))
    a_enregistrer()
    local apres = niveau()
    if apres == #NIVEAUX and not sauve.dore then
        sauve.dore, succes = true, true
    end
    if apres > avant then
        return "Nouveau niveau : " .. NIVEAUX[apres].nom .. " (stock " .. NIVEAUX[apres].stock .. ")"
    elseif apres < avant then
        return "Niveau perdu : " .. NIVEAUX[apres].nom
    end
    return ""
end

local function capacite()
    return NIVEAUX[niveau()].stock
end

local function stock_total()
    local n = 0
    for i = 1, #ARMES do
        n = n + sauve.stock[ARMES[i].id]
    end
    return n
end

-- ---- Reserve du fournisseur -----------------------------------------------------------------
-- La date du jeu en minutes. Les mois comptent 31 jours : seul l'ecart compte.
local function minute_jeu()
    local a, m, j = appel("CLOCK::GET_CLOCK_YEAR", "->i32"), appel("CLOCK::GET_CLOCK_MONTH", "->i32"),
        appel("CLOCK::GET_CLOCK_DAY_OF_MONTH", "->i32")
    local h, mn = appel("CLOCK::GET_CLOCK_HOURS", "->i32"), appel("CLOCK::GET_CLOCK_MINUTES", "->i32")
    if type(a) ~= "number" or type(m) ~= "number" or type(j) ~= "number" or type(h) ~= "number" or type(mn) ~= "number" then
        return math.floor(sauve.horloge / 2)        -- 2 secondes par minute du jeu
    end
    return (((a * 12 + m) * 31 + j) * 24 + h) * 60 + mn
end

-- Ce que le fournisseur peut encore vendre, et dans combien d'heures il sera reapprovisionne
local function reserve()
    local f, duree = sauve.fourn, REGLAGES.fournisseur_heures * 60
    local heures = 0
    if f.n > 0 then
        local t = minute_jeu()
        if f.debut == nil or t < f.debut then
            f.debut = t                             -- une partie plus ancienne a ete rechargee
        end
        if t - f.debut >= duree then
            f.n, f.debut = 0, nil
            a_enregistrer()
        else
            heures = math.ceil((duree - (t - f.debut)) / 60)
        end
    end
    return math.max(0, NIVEAUX[niveau()].fourn - f.n), heures
end

-- ---- Argent ---------------------------------------------------------------------------------
local function solde(compte)
    return tonumber(appel("VISE::_ADD_CASH", "u32,i64->i64", compte, 0))
end

local function total()
    local c, b = solde(PORTEFEUILLE), solde(BANQUE)
    if c == nil and b == nil then
        return nil
    end
    return math.max(c or 0, 0) + math.max(b or 0, 0) + sauve.coffre
end

-- ---- Les voix -------------------------------------------------------------------------------
-- Les passants n'ont que quelques repliques, trouvees en les essayant une par une dans le jeu : il n'y a pas
-- de merci ni d'au revoir. Les premieres de chaque liste ne sont pas connues de tout le monde.
local Voix = { attente = nil,
    content = { "generic_excited", "generic_agree", "laugh_low" },
    accord = { "generic_agree" },
    moqueur = { "laugh_med", "laugh_high", "laugh_low" },
    fache = { "generic_curse_high" },
    surpris = { "generic_shocked_high", "gasp_surprised", "generic_shocked" },
    peur = { "generic_frightened_high", "generic_frightened" } }

function Voix.essayer(h, liste)
    for _, nom in ipairs(liste) do
        local b = buffer.create(0x60)
        buffer.writeu32(b, 0x10, vise.joaat(nom))      -- la replique
        buffer.writei32(b, 0x24, 4)                    -- le reste : les valeurs par defaut du jeu
        buffer.writeu8(b, 0x3c, 2)
        buffer.writeu8(b, 0x44, 2)
        buffer.writeu8(b, 0x45, 1)
        if appel("AUDIO::PLAY_PED_AMBIENT_SPEECH_NATIVE", "h,buf->b", h, b) == true then
            return nom
        end
    end
    return nil
end

-- Il parle maintenant, ou des qu'il a fini ce qu'il disait deja ; suite = une deuxieme liste, juste apres
function Voix.dire(h, liste, suite)
    if REGLAGES.voix and h ~= nil then
        Voix.attente = { h = h, liste = liste, suite = suite, fin = temps + 3, a = temps }
    end
end

function Voix.pas()
    local v = Voix.attente
    if v == nil or temps < v.a then
        return
    end
    v.a = temps + 0.25
    if temps > v.fin or not existe(v.h) or est_mort(v.h) then
        Voix.attente = nil
        return
    end
    if appel("AUDIO::IS_AMBIENT_SPEECH_PLAYING", "h->b", v.h) == true then
        return
    end
    local nom = Voix.essayer(v.h, v.liste)
    if nom ~= nil then
        journal("voix : " .. nom)
        Voix.attente = v.suite and { h = v.h, liste = v.suite, fin = temps + 6, a = temps + 0.5 } or nil
    end
end

-- Ton coffre. Le jeu ne garde que 20 000 $ sur toi : au-dela, l'argent finit par disparaitre. Le surplus est
-- donc garde par le mod. Les achats y puisent tout seuls ; il peut aussi partir a la banque (BuckMe) : directement
-- par VISE, et si le jeu refuse, par le plugin de ViceHustling (sa touche 0xE8 veut dire "depose", 0x07 "refuse").
local Coffre = { regard = 0, trop = 0, envoi = nil }

function Coffre.garder(n)
    sauve.coffre = math.max(0, math.floor(sauve.coffre + n))
    pcall(vise.storage.set, "etat", sauve)     -- tout de suite : c'est de l'argent
end

-- Donne n dollars : sur toi tant qu'il y a de la place, le reste au coffre. Rend un petit texte, ou "".
local function encaisser(n)
    local avant = math.max(solde(PORTEFEUILLE) or 0, 0)
    local place = math.max(0, math.min(n, REGLAGES.portefeuille_max - avant))
    local recu = 0
    if place > 0 then
        appel("VISE::_ADD_CASH", "u32,i64->i64", PORTEFEUILLE, place)
        recu = math.max(0, math.min(place, (solde(PORTEFEUILLE) or 0) - avant))
    end
    journal("reçu " .. n .. " (sur toi " .. recu .. ", coffre " .. n - recu .. ")")
    if recu < n then
        Coffre.garder(n - recu)
        return "   dont " .. argent(n - recu) .. " au coffre"
    end
    return ""
end

-- Remplir tes poches avec le coffre
function Coffre.prendre()
    local avant = math.max(solde(PORTEFEUILLE) or 0, 0)
    local n = math.min(sauve.coffre, REGLAGES.portefeuille_max - avant)
    if n <= 0 then
        return 0
    end
    appel("VISE::_ADD_CASH", "u32,i64->i64", PORTEFEUILLE, n)
    local recu = math.max(0, math.min(n, (solde(PORTEFEUILLE) or 0) - avant))
    Coffre.garder(-recu)
    journal("coffre : " .. recu .. " pris")
    return recu
end

function Coffre.envoyer()
    if Coffre.envoi ~= nil or sauve.coffre <= 0 then
        return false
    end
    -- d'abord tout seul : VISE ajoute a la banque, et on regarde ce qui est vraiment arrive
    local n, avant = math.min(sauve.coffre, 1000000), solde(BANQUE)
    if avant ~= nil and avant >= 0 then
        appel("VISE::_ADD_CASH", "u32,i64->i64", BANQUE, n)
        local apres = solde(BANQUE)
        local recu = apres ~= nil and math.max(0, math.min(n, apres - avant)) or 0
        if recu > 0 then
            Coffre.garder(-recu)
            journal("coffre : " .. recu .. " envoyés à la banque")
            dire("BuckMe", "Dépôt reçu : " .. argent(recu) .. ".")
            return "fait"
        end
    end
    -- sinon par le plugin de ViceHustling, s'il est la
    local qui = ""
    for i = 1, 16 do
        qui = qui .. string.format("%02x", string.byte(moi, i))
    end
    Coffre.envoi = { n = math.min(sauve.coffre, 1000000), debut = temps }
    vise.log("drug_dealer: INV K 7c407083 " .. Coffre.envoi.n .. " " .. qui .. " 0 1")
    return true
end

function Coffre.appuyee(code)
    local ok, v = pcall(vise.input.is_key_down, code)
    return ok and v == true
end

function Coffre.pas()
    local e = Coffre.envoi
    if e ~= nil and temps - e.debut > 2 then
        if Coffre.appuyee(0xE8) then
            Coffre.envoi = nil
            Coffre.garder(-e.n)
            journal("coffre : " .. e.n .. " envoyés à la banque")
            dire("BuckMe", "Dépôt reçu : " .. argent(e.n) .. ".")
        elseif Coffre.appuyee(0x07) or temps - e.debut > 9 then
            Coffre.envoi = nil
            journal("coffre : la banque a refusé")
            dire("BuckMe", "Dépôt refusé.", "Ton argent reste au coffre")
        end
    end
    if temps < Coffre.regard then
        return
    end
    Coffre.regard = temps + 3
    -- trop d'argent sur toi, d'ou qu'il vienne : on le sauve avant que le jeu le coupe
    local s = solde(PORTEFEUILLE)
    if s == nil or s <= REGLAGES.portefeuille_max or s > 1e9 then
        Coffre.trop = 0
        return
    end
    Coffre.trop = Coffre.trop + 1
    if Coffre.trop < 2 then
        return
    end
    Coffre.trop = 0
    local n = s - REGLAGES.portefeuille_max
    appel("VISE::_ADD_CASH", "u32,i64->i64", PORTEFEUILLE, -n)
    local pris = math.min(n, s - (solde(PORTEFEUILLE) or s))
    journal("coffre : " .. s .. " sur toi, " .. pris .. " mis à l'abri")
    if pris > 0 then
        Coffre.garder(pris)
        dire(nil, argent(pris) .. " en trop sur toi : mis au coffre.", Manette.nom("menu") .. " : Coffre")
    else
        Coffre.regard = temps + 300            -- le jeu refuse : on n'insiste pas
    end
end

-- Prend n dollars : portefeuille puis banque. Faux si c'est impossible, et rien n'est pris.
local function payer(n)
    local avant = total()
    if avant == nil or avant < n then
        return false
    end
    local c = math.min(math.max(solde(PORTEFEUILLE) or 0, 0), n)
    if c > 0 then
        appel("VISE::_ADD_CASH", "u32,i64->i64", PORTEFEUILLE, -c)
    end
    local k = math.min(n - c, sauve.coffre)
    if k > 0 then
        Coffre.garder(-k)
    end
    if n - c - k > 0 then
        appel("VISE::_ADD_CASH", "u32,i64->i64", BANQUE, -(n - c - k))
    end
    local pris = avant - (total() or avant)
    if pris < n then
        if pris > 0 then
            encaisser(pris)
        end
        journal("paiement refusé par le jeu (" .. pris .. " sur " .. n .. "), remboursé")
        return false
    end
    return true
end

-- ---- Police ---------------------------------------------------------------------------------
-- Cherche un policier autour de toi : au centre, puis dans huit directions.
local function police_proche(rayon)
    if appel("LAW::_ARE_ANY_LAW_PEDS_AWARE_OF_PED", "h->b", moi) == true then
        return true
    end
    for k = 0, 8 do
        local x, y, r = px, py, rayon * 0.5
        if k > 0 then
            local a = k * math.pi / 4
            x, y = px + math.sin(a) * rayon * 0.6, py + math.cos(a) * rayon * 0.6
            r = rayon * 0.4
        end
        local sortie = buffer.create(16)
        if appel("PED::GET_CLOSEST_PED", "v3,f32,b,b,buf,b,b,b,b->b", x, y, pz, r, true, true, sortie,
            false, true, true, true) == true then
            local h = buffer.readstring(sortie, 0, 16)
            if vise.native.handle_valid(h) and h ~= moi and not est_mort(h)
                and appel("PED::_IS_PED_A_COP", "h->b", h) == true then
                return true
            end
        end
    end
    return false
end

local function etoiles(n)
    local maintenant = appel("PLAYER::GET_PLAYER_WANTED_LEVEL", "h->i32", moi) or 0
    if maintenant < n then
        appel("PLAYER::SET_PLAYER_WANTED_LEVEL", "h,i32->", moi, n)
    end
end

-- Le policier corrompu : il efface tes etoiles. Son prix double a chaque fois, et redescend avec le temps.
local Flic = { paye = nil }

function Flic.etoiles()
    return appel("PLAYER::GET_PLAYER_WANTED_LEVEL", "h->i32", moi) or 0
end

function Flic.hausse()
    local f = sauve.flic
    local crans = math.floor(math.max(0, sauve.horloge - f.a) / REGLAGES.pot_de_vin_repos)
    if f.n > 0 and crans > 0 then
        f.n, f.a = math.max(0, f.n - crans), f.a + crans * REGLAGES.pot_de_vin_repos
    end
    return f.n
end

-- Le prix, ou nil s'il refuse
function Flic.prix(n)
    local p = REGLAGES.pot_de_vin[n]
    return p ~= nil and p * 2 ^ Flic.hausse() or nil
end

-- Rend nil si c'est paye, sinon pourquoi c'est impossible
function Flic.payer()
    local n = Flic.etoiles()
    local prix = Flic.prix(n)
    if Flic.paye ~= nil then
        return "Il s'en occupe déjà."
    elseif n <= 0 then
        return "Tu n'es pas recherché."
    elseif prix == nil then
        return "Trop chaud pour lui."
    elseif mort_depuis ~= nil or arrete_depuis ~= nil then
        return "Trop tard."
    elseif braquage ~= nil and braquage.etape ~= "fuite" then
        return "Sors d'abord du magasin."
    elseif not payer(prix) then
        return "Il veut " .. argent(prix) .. "."
    end
    compter("depense", prix)
    Flic.paye = { prix = prix, n = n, essai = 1, a = temps + 1.5 }
    journal("policier corrompu : " .. prix .. " pour " .. n .. " étoiles")
    appel("PLAYER::CLEAR_PLAYER_WANTED_LEVEL", "h->", moi)
    a_enregistrer()
    return nil
end

function Flic.pas()
    local p = Flic.paye
    if p == nil or temps < p.a then
        return
    end
    local reste = Flic.etoiles()
    if reste > 0 and p.essai < 3 then
        p.essai, p.a = p.essai + 1, temps + 1.5
        journal("policier corrompu : encore " .. reste .. " étoiles, essai " .. p.essai)
        appel("PLAYER::CLEAR_PLAYER_WANTED_LEVEL", "h->", moi)
        return
    end
    Flic.paye = nil
    if reste > 0 then
        sauve.stats.depense = math.max(0, sauve.stats.depense - p.prix)
        local range = encaisser(p.prix)
        dire("Agent Doyle", "J'ai rien pu faire, ils te voient. Je te rends ton fric.", "+" .. argent(p.prix) .. range)
    else
        local f = sauve.flic
        Flic.hausse()
        f.a = f.n == 0 and math.floor(sauve.horloge) or f.a
        f.n = math.min(4, f.n + 1)
        dire("Agent Doyle", "C'est réglé, plus personne te cherche. La prochaine fois, ce sera plus cher.", "-" .. argent(p.prix))
    end
    a_enregistrer()
end

-- Les planques : les armes deposees n'y risquent rien.
local Planque = { ici = nil, reperes = {}, regard = 0, sure = nil }

function Planque.total(p)
    local n = 0
    for i = 1, #ARMES do
        n = n + p.stock[ARMES[i].id]
    end
    return n
end

function Planque.en_tout()
    local n = 0
    for _, p in ipairs(sauve.planques) do
        n = n + Planque.total(p)
    end
    return n
end

-- "Box", ou "Box 2" s'il y en a plusieurs
function Planque.nom(p)
    local rang, combien = 1, 0
    for _, q in ipairs(sauve.planques) do
        if q.genre == p.genre then
            combien = combien + 1
            rang = q == p and combien or rang
        end
    end
    return Outils.planques[p.genre].nom .. (combien > 1 and " " .. rang or "")
end

-- Vrai au deuxieme appui en moins de 5 secondes
function Planque.confirmer(quoi)
    local s = Planque.sure
    Planque.sure = { quoi = quoi, fin = temps + 5 }
    if s ~= nil and s.quoi == quoi and temps < s.fin then
        Planque.sure = nil
        return true
    end
    return false
end

-- Pourquoi on ne peut pas acheter ici, ou nil
function Planque.refus()
    if not a_pied then
        return "Descends de ton véhicule."
    elseif mort_depuis ~= nil or arrete_depuis ~= nil or Flic.etoiles() > 0 then
        return "Sème d'abord la police."
    elseif braquage ~= nil or livraison ~= nil or caisse ~= nil then
        return "Finis d'abord ton travail."
    elseif #sauve.planques >= REGLAGES.planques_max then
        return "Tu as déjà " .. #sauve.planques .. " planques."
    end
    for i = 1, #MAGASINS do
        if Outils.distance_magasin(MAGASINS[i]) < 30 then
            return "Trop près d'un Ammu-Nation."
        end
    end
    for _, p in ipairs(sauve.planques) do
        if distance(p.x, p.y, p.z) < 10 then
            return "Trop près de ta planque."
        end
    end
    return nil
end

-- Rend le texte a montrer
function Planque.acheter(genre)
    local g = Outils.planques[genre]
    local non = Planque.refus()
    if non ~= nil then
        return non
    elseif (total() or 0) < g.prix then
        return "Pas assez d'argent."
    elseif not Planque.confirmer(genre) then
        return "Encore Entrée : acheter ici."
    elseif not payer(g.prix) then
        return "Pas assez d'argent."
    end
    local p = { genre = genre, x = px, y = py, z = pz, stock = {} }
    for i = 1, #ARMES do
        p.stock[ARMES[i].id] = 0
    end
    sauve.planques[#sauve.planques + 1] = p
    compter("depense", g.prix)
    pcall(vise.storage.set, "etat", sauve)
    journal(string.format("planque : %s achetée à %.1f %.1f %.1f", g.nom, px, py, pz))
    menu.ouvert = false
    dire(nil, Planque.nom(p) .. " : c'est à toi. Les armes y sont à l'abri.", Manette.nom("agir") .. " : ouvrir   Place : " .. g.place)
    return ""
end

-- Moitie du prix, seulement vide
function Planque.vendre(p)
    local g = Outils.planques[p.genre]
    if Planque.total(p) > 0 then
        return "Vide-la d'abord."
    elseif not Planque.confirmer(p) then
        return "Encore Entrée : revendre."
    end
    for i, q in ipairs(sauve.planques) do
        if q == p then
            table.remove(sauve.planques, i)
            break
        end
    end
    if Planque.reperes[p] then
        reperes:remove_blip(Planque.reperes[p])
    end
    Planque.reperes[p] = nil
    Planque.ici = nil
    menu.ouvert = false
    sauve.stats.depense = math.max(0, sauve.stats.depense - g.prix / 2)
    local range = encaisser(g.prix / 2)
    pcall(vise.storage.set, "etat", sauve)
    dire(nil, g.nom .. " : c'est vendu.", "+" .. argent(g.prix / 2) .. range)
    return ""
end

-- Deplace n armes ; n positif = vers la planque, negatif = vers toi. Rend combien ont bouge, et pourquoi pas plus.
function Planque.bouger(p, id, n)
    if braquage ~= nil or caisse ~= nil then
        return 0, "Finis d'abord ton travail."
    elseif Flic.etoiles() > 0 then
        return 0, "Sème d'abord la police."
    elseif n > 0 and (livraison ~= nil or offre ~= nil or recherche ~= nil) then
        return 0, "Tu as une commande en cours."
    end
    local vers = n > 0
    local place = vers and Outils.planques[p.genre].place - Planque.total(p) or capacite() - stock_total()
    local fait = math.min(math.abs(n), math.max(0, place), vers and sauve.stock[id] or p.stock[id])
    local s = vers and fait or -fait
    sauve.stock[id], p.stock[id] = sauve.stock[id] - s, p.stock[id] + s
    if fait > 0 then
        vide_dit = false
        a_enregistrer()
    end
    return fait, place <= 0 and (vers and "La planque est pleine." or "Tu ne peux pas porter plus.") or nil
end

function Planque.tout(p, sens)
    local fait, raison = 0, nil
    -- les plus cheres d'abord, si tout ne rentre pas
    for i = #ARMES, 1, -1 do
        local id = ARMES[i].id
        local n = sens > 0 and sauve.stock[id] or p.stock[id]
        if n > 0 then
            local f, pourquoi = Planque.bouger(p, id, n * sens)
            fait, raison = fait + f, raison or pourquoi
        end
    end
    if fait > 0 then
        journal("planque : " .. fait .. (sens > 0 and " armes déposées" or " armes reprises"))
        return fait .. (sens > 0 and " armes déposées." or " armes reprises.")
    end
    return raison or (sens > 0 and "Rien sur toi." or "La planque est vide.")
end

function Planque.pas(appuie)
    if temps >= Planque.regard then
        Planque.regard = temps + 0.25
        local pres, dp = nil, 2.5
        for _, p in ipairs(sauve.planques) do
            if Planque.reperes[p] == nil then
                Planque.reperes[p] = reperes:add_coord_blip(p.x, p.y, p.z, { color = WorldNav.COLORS.WHITE,
                    sprite = vise.joaat("blip_cash_stash") }) or false
            end
            -- un peu plus loin pour refermer que pour ouvrir
            local d = distance(p.x, p.y, p.z) - (p == Planque.ici and 1 or 0)
            if d < dp then
                pres, dp = p, d
            end
        end
        if not a_pied or braquage ~= nil or caisse ~= nil or mort_depuis ~= nil or arrete_depuis ~= nil then
            pres = nil
        end
        Planque.ici = pres
    end
    if menu.ouvert and menu.page == "planque" and Planque.ici == nil then
        menu.ouvert = false
    elseif appuie and Planque.ici ~= nil and not menu.ouvert then
        menu.ouvert, menu.page, menu.choix, menu.msg = true, "planque", 1, ""
        menu.lignes = {}
        son("ok")
    end
end

-- ---- Telephone jetable : dans une boutique d'electronique ----------------------------------------
-- Les boutiques d'electronique et de telephones, d'apres la liste du menu VISE (MIT)
Outils.boutiques = {
    { x = 1788.9, y = 1316.7, z = 3.9 }, { x = -737.8, y = 888.1, z = 3.3 }, { x = 1842.6, y = 1201.1, z = 4.6 },
    { x = -770.8, y = -282.5, z = 3.0 }, { x = -1331.6, y = 2896.2, z = 16.5 }, { x = -1311.5, y = 2896.2, z = 11.4 },
    { x = -2839.4, y = 770.8, z = 3.7 }, { x = -2825.3, y = 740.3, z = 3.7 }, { x = -2767.0, y = 698.1, z = 3.8 },
    { x = -2586.4, y = -3171.8, z = 9.1 }, { x = -6362.9, y = 3878.6, z = 17.9 }, { x = -3488.9, y = -4487.2, z = 8.4 },
    { x = -1241.5, y = 286.7, z = 1.3 }, { x = -937.2, y = 1646.0, z = 5.5 }, { x = -686.5, y = -837.3, z = 3.5 },
    { x = 1446.6, y = 1316.4, z = 3.2 }, { x = 1575.4, y = 514.4, z = 3.8 }, { x = 1767.4, y = 906.3, z = 4.5 },
    { x = -1719.2, y = -1824.6, z = 6.2 },
}
Outils.vendeurs_tel = {}
for _, nom in ipairs({ "s_m_x_aa_shopelectronicslow_00", "s_m_x_aa_shopelectronicshigh_00",
    "s_f_x_aa_shopelectronicslow_00", "s_f_x_aa_shopelectronicshigh_00" }) do
    Outils.vendeurs_tel[tostring(vise.mm3_64(nom))] = true
end
Outils.boutique = { ici = nil, regard = 0, saisi_a = nil, reperes = {} }

function Outils.a_telephone()
    return sauve.telephone or not REGLAGES.telephone_a_acheter
end

-- Le vendeur est-il tout pres ? Autour de toi, au centre puis sur un petit cercle
function Outils.vendeur_tel()
    for k = 0, 6 do
        local x, y = px, py
        if k > 0 then
            x, y = px + math.sin(k * math.pi / 3) * 3, py + math.cos(k * math.pi / 3) * 3
        end
        local sortie = buffer.create(16)
        if appel("PED::GET_CLOSEST_PED", "v3,f32,b,b,buf,b,b,b,b->b", x, y, pz, 3, true, true, sortie, false, true, true, true) == true then
            local h = buffer.readstring(sortie, 0, 16)
            if vise.native.handle_valid(h) and h ~= moi and not est_mort(h)
                and Outils.vendeurs_tel[tostring(appel("ENTITY::GET_ENTITY_MODEL", "h->u64", h))] then
                return true
            end
        end
    end
    return false
end

-- La boutique la plus proche (la liste, et celles ou tu en as deja achete un), et sa distance
function Outils.boutique_proche()
    local pres, dm = nil, nil
    for _, liste in ipairs({ Outils.boutiques, sauve.boutiques }) do
        for _, b in ipairs(liste) do
            local d = distance(b.x, b.y, b.z)
            if dm == nil or d < dm then
                pres, dm = b, d
            end
        end
    end
    return pres, dm
end

-- Dans une boutique : pres de son point connu, plus loin si c'est un interieur, ou devant un vendeur
function Outils.dans_boutique()
    local b = Outils.boutique_proche()
    if b ~= nil and math.abs(b.z - pz) < 6 then
        local d = math.sqrt((b.x - px) * (b.x - px) + (b.y - py) * (b.y - py))
        if d < 15 then
            return true
        elseif d < 30 then
            local interieur = appel("INTERIOR::GET_INTERIOR_FROM_ENTITY", "h->i32", moi)
            if type(interieur) == "number" and interieur ~= 0 then
                return true
            end
        end
    end
    return Outils.vendeur_tel()
end

-- Sans telephone, les boutiques sont sur la carte ; avec, les reperes s'en vont
function Outils.reperes_boutiques(montrer)
    local r = Outils.boutique.reperes
    for i, b in ipairs(Outils.boutiques) do
        if montrer and r[i] == nil then
            r[i] = reperes:add_coord_blip(b.x, b.y, b.z, { color = WorldNav.COLORS.WHITE }) or false
        elseif not montrer and r[i] ~= nil then
            if r[i] then
                reperes:remove_blip(r[i])
            end
            r[i] = nil
        end
    end
end

function Outils.sans_telephone()
    if Outils.boutique.ici then
        dire(nil, "Pas de téléphone jetable.", Manette.nom("agir") .. " : acheter un téléphone jetable")
        return
    end
    local b, d = Outils.boutique_proche()
    if livraison == nil and contact == nil then
        reperes:set_waypoint(b.x, b.y, b.z)
    end
    dire(nil, "Pas de téléphone jetable.", "Boutique d'électronique : " .. math.floor(d) .. " m")
end

function Outils.pas_boutique(appuie)
    local b = Outils.boutique
    if Outils.a_telephone() then
        b.ici = nil
        if next(b.reperes) ~= nil then
            Outils.reperes_boutiques(false)
        end
        return
    end
    if menu.ouvert and menu.page == "accueil" then
        menu.ouvert = false         -- sans telephone, pas d'accueil (une planque s'ouvre quand meme avec E)
    end
    if temps >= b.regard then
        b.regard = temps + 0.5
        Outils.reperes_boutiques(true)
        b.ici = a_pied and braquage == nil and caisse == nil and mort_depuis == nil and arrete_depuis == nil
            and Planque.ici == nil and Outils.dans_boutique() or nil
        if b.ici and temps >= (b.dit_a or 0) and note == nil then
            b.dit_a = temps + 60        -- aussi en bas a gauche, une fois par visite
            dire(nil, "Boutique d'électronique.", Manette.nom("agir") .. " : acheter un téléphone jetable")
        end
    end
    if appuie and b.ici and not menu.ouvert then
        if not payer(REGLAGES.prix_telephone) then
            dire(nil, "Pas assez d'argent.", argent(REGLAGES.prix_telephone))
            return
        end
        sauve.telephone, b.ici = true, nil
        local _, d = Outils.boutique_proche()
        if d > 40 and #sauve.boutiques < 30 then
            sauve.boutiques[#sauve.boutiques + 1] = { x = px, y = py, z = pz }
        end
        a_enregistrer()
        son("ok")
        journal(string.format("téléphone jetable acheté à %.1f, %.1f, %.1f", px, py, pz))
        dire(nil, "Téléphone jetable acheté.", Manette.nom("menu") .. " : téléphone")
    end
end

-- Arrete : tout ce que tu as sur toi est saisi. Tue : la moitie. avant = ton stock juste avant.
function Planque.perdre(avant, arrete)
    local deja = avant - stock_total()      -- la commande en cours, deja perdue
    local n = math.min(stock_total(), (arrete and avant or math.ceil(avant / 2)) - deja)
    if n <= 0 then
        return
    end
    Outils.retirer_stock({ lots = Outils.repartir(n) })
    compter("perdues", n)
    offre = nil
    prochaine = temps + REGLAGES.attente_max
    journal("pertes : " .. n + deja .. " armes sur " .. avant)
    dire(nil, arrete and "La police a tout saisi : " .. avant .. (avant > 1 and " armes." or " arme.")
        or "Tu as perdu la moitié de tes armes : " .. n + deja .. ".",
        Planque.en_tout() > 0 and "À l'abri dans tes planques : " .. Planque.en_tout() or "Une planque les aurait protégées")
end

-- ---- Rendez-vous ----------------------------------------------------------------------------
-- Un endroit ou l'on peut marcher, dehors et si possible hors de la route.
-- La recherche du jeu coute cher quand son rayon est grand (100 m bloquait le jeu une demi-seconde) :
-- petit rayon, un seul essai a la fois, et un rayon un peu plus grand seulement si rien ne convient.
-- Les endroits ou le jeu ne te laisse pas aller tranquille : l'aeroport de Vice City
function Outils.interdit(x, y)
    return x > -2750 and x < -1640 and y > -1550 and y < -420
end

local function chercher_lieu(essai)
    local a = math.random() * 2 * math.pi
    local d = REGLAGES.distance_min + math.random() * (REGLAGES.distance_max - REGLAGES.distance_min)
    local x, y, z = appel("PATH::_FIND_CLOSEST_NAVMESH_POINT", "v3,f32,i32->v3",
        px + math.sin(a) * d, py + math.cos(a) * d, pz, essai <= 30 and 12 or 25, 3)
    if type(x) ~= "number" or type(y) ~= "number" or type(z) ~= "number" or x ~= x or (x == 0 and y == 0) then
        return nil
    end
    local reel = distance(x, y, pz)
    if reel < REGLAGES.distance_min * 0.6 or reel > REGLAGES.distance_max * 1.4 or math.abs(z - pz) > 60 then
        return nil
    end
    if Outils.interdit(x, y) then
        return nil
    end
    local interieur = appel("INTERIOR::GET_INTERIOR_AT_COORDS", "v3->i32", x, y, z)
    if type(interieur) == "number" and interieur ~= 0 then
        return nil
    end
    if essai < 30 and appel("PATH::IS_POINT_ON_ROAD", "v3->b", x, y, z) == true then
        return nil
    end
    return x, y, z
end

function Outils.chrono()
    return Mesure.ms() / 1000
end

function Outils.sur_route(x, y, z)
    return appel("PATH::IS_POINT_ON_ROAD", "v3->b", x, y, z) == true
end

-- Un sol ou l'on marche, tout pres de ce point, ou le point lui-meme
local function sol_proche(x, y, z, rayon)
    local nx, ny, nz = appel("PATH::_FIND_CLOSEST_NAVMESH_POINT", "v3,f32,i32->v3", x, y, z, rayon, 3)
    if type(nx) == "number" and type(ny) == "number" and type(nz) == "number" and (nx ~= 0 or ny ~= 0)
        and (nx - x) * (nx - x) + (ny - y) * (ny - y) < rayon * rayon and math.abs(nz - z) < 2 then
        return nx, ny, nz, true
    end
    return x, y, z, false
end

-- Une place au bord de la route la plus proche : la camionnette est garee le long du trottoir, dans le
-- sens de la circulation, et l'homme attend derriere elle. Rend x, y, z de l'homme et la camionnette, ou nil.
local function place_au_bord(x, y, z)
    local ou, cap = buffer.create(16), buffer.create(16)
    if appel("PATH::GET_CLOSEST_VEHICLE_NODE_WITH_HEADING", "v3,buf,buf,i32->b", x, y, z, ou, cap, 0) ~= true then
        return nil
    end
    local nx, ny, nz, a = buffer.readf32(ou, 0), buffer.readf32(ou, 4), buffer.readf32(ou, 8), buffer.readf32(cap, 0)
    if nx ~= nx or a ~= a or math.abs(a) > 7 or math.abs(nz - z) > 12
        or (nx - x) * (nx - x) + (ny - y) * (ny - y) > 80 * 80 then
        return nil
    end
    for essai = 1, 2 do
        -- devant (ux, uy) et vers le trottoir de droite (rx, ry) ; au deuxieme essai, l'autre cote de la route
        local h = essai == 1 and a or a + math.pi
        local ux, uy = -math.sin(h), math.cos(h)
        local rx, ry = math.cos(h), math.sin(h)
        local bord = nil
        for k = 3, 24 do
            if not Outils.sur_route(nx + rx * k * 0.5, ny + ry * k * 0.5, nz) then
                bord = k * 0.5
                break
            end
        end
        if bord ~= nil then
            -- le trottoir doit etre droit sur la longueur de la camionnette : pas dans un croisement
            local droit = true
            for _, s in ipairs({ -7, -3.5, 3.5 }) do
                local cx, cy = nx + ux * s, ny + uy * s
                if Outils.sur_route(cx + rx * (bord + 0.8), cy + ry * (bord + 0.8), nz)
                    or not Outils.sur_route(cx + rx * (bord - 1.5), cy + ry * (bord - 1.5), nz) then
                    droit = false
                    break
                end
            end
            if droit then
                local vx, vy = nx + rx * (bord - 1.2), ny + ry * (bord - 1.2)
                local mx, my, mz = sol_proche(vx - ux * 4.2 + rx * 1.5, vy - uy * 4.2 + ry * 1.5, nz, 2)
                return mx, my, mz, { x = vx, y = vy, z = nz, cap = math.atan2(-ux, uy), etape = "modele", t = 0,
                    modele = vise.mm3_64(CAMIONNETTES[math.random(#CAMIONNETTES)]) }
            end
        end
    end
    return nil
end

local function lancer_recherche(trouve, rate)
    recherche = { essais = 0, trouve = trouve, rate = rate }
end

local function pas_recherche()
    local r = recherche
    if r == nil then
        return
    end
    if temps < (r.suivant or 0) then
        return
    end
    r.essais = r.essais + 1
    local avant = Outils.chrono()
    local x, y, z = chercher_lieu(r.essais)
    local duree = Outils.chrono() - avant
    r.pire = math.max(r.pire or 0, duree)
    -- un essai lent : on laisse respirer le jeu plus longtemps avant le suivant
    r.suivant = temps + math.max(0.1, math.min(1, duree * 8))
    if x ~= nil then
        recherche = nil
        journal(string.format("lieu trouvé en %d essais, le plus long %.0f ms", r.essais, r.pire * 1000))
        r.trouve(x, y, z)
        return
    end
    if r.essais >= 60 then
        journal(string.format("aucun lieu en %d essais, le plus long %.0f ms", r.essais, r.pire * 1000))
        recherche = nil
        r.rate()
    end
end

local function vehicule_proche(x, y, z, rayon, modele)
    for _, drapeaux in ipairs({ 0, 70, 127 }) do
        local h = appel("VEHICLE::GET_CLOSEST_VEHICLE", "v3,f32,u64,i32->h", x, y, z, rayon, modele, drapeaux)
        if vise.native.handle_valid(h) and existe(h) then
            return h
        end
    end
    return nil
end

-- Repere sur la carte et trajet GPS
local function marquer(o)
    o.repere = reperes:add_coord_blip(o.x, o.y, o.z, { color = WorldNav.COLORS.OBJECTIVE })
    reperes:set_waypoint(o.x, o.y, o.z)
end

-- Charger la camionnette et le personnage en meme temps, juste devant toi, figeait le jeu. Les modeles sont
-- donc demandes d'avance, la camionnette vient d'abord, et le personnage un peu apres.
local Arrivee = { van = 100, ped = 60, force = 25, creer = 30 }
function Arrivee.charger(o)
    if o.pre == nil then
        o.pre = {}
        if REGLAGES.camionnette then
            o.modele_van = vise.mm3_64(CAMIONNETTES[math.random(#CAMIONNETTES)])
            o.pre[1] = o.modele_van
        end
        if type(o.modele) == "string" then
            table.insert(o.pre, string.sub(o.modele, 1, 2) == "0x" and o.modele or vise.mm3_64(o.modele))
        end
        for _, m in ipairs(o.pre) do
            appel("STREAMING::REQUEST_MODEL", "u64->", m)
        end
    end
end

function Arrivee.rendre(o)
    for _, m in ipairs(o.pre or {}) do
        appel("STREAMING::SET_MODEL_AS_NO_LONGER_NEEDED", "u64->", m)
    end
    o.pre = nil
end

function Arrivee.rayon(ax, ay, az, bx, by, bz)
    local id = appel("SHAPETEST::START_EXPENSIVE_SYNCHRONOUS_SHAPE_TEST_LOS_PROBE", "v3,v3,i32,h,i32->i32", ax, ay, az, bx, by, bz, -1, moi, 7)
    local touche_, objet = buffer.create(16), buffer.create(16)
    if type(id) ~= "number" or id == 0 or appel("SHAPETEST::GET_SHAPE_TEST_RESULT", "i32,buf,buf,buf,buf,b->i32", id, touche_,
        buffer.create(16), buffer.create(16), objet, false) ~= 2 or buffer.readi32(touche_, 0) == 0 then
        return false, nil
    end
    local h = buffer.readstring(objet, 0, 16)
    return true, vise.native.handle_valid(h) and h or nil
end

function Arrivee.sol_a(x, y, z)
    local b = buffer.create(16)
    if appel("MISC::GET_GROUND_Z_AND_NORMAL_FOR_3D_COORD", "v3,buf,buf->b", x, y, z + 2, b, buffer.create(16)) == true then
        return buffer.readf32(b, 0)
    end
    return nil
end

-- Pas de bord de route ici : une place degagee pour la camionnette. Le sol doit etre plat sous ses quatre
-- coins, et aucun mur ni objet ne doit la toucher. Un essai par appel ; rend true quand c'est regle.
function Arrivee.garer(o)
    if not o.a_garer then
        return true
    elseif temps < (o.garer_a or 0) then
        return false
    end
    o.garer_a, o.garer_n = temps + 0.1, (o.garer_n or 0) + 1
    if o.garer_n > 60 then
        o.a_garer = false
        journal("camionnette : aucune place dégagée en 60 essais")
        return true
    end
    local a, d = math.random() * 2 * math.pi, 2 + math.random() * 28
    local x, y = o.x + math.sin(a) * d, o.y + math.cos(a) * d
    local z = Arrivee.sol_a(x, y, o.z)
    if z == nil or math.abs(z - o.z) > 2 or distance(x, y, z) < 15 or Outils.interdit(x, y) or Outils.sur_route(x, y, z) then
        return false
    end
    local interieur = appel("INTERIOR::GET_INTERIOR_AT_COORDS", "v3->i32", x, y, z + 1)
    if (type(interieur) == "number" and interieur ~= 0) or vehicule_proche(x, y, z, 5, "0x0000000000000000") ~= nil then
        return false
    end
    local cap = math.random() * 2 * math.pi
    local ux, uy = -math.sin(cap), math.cos(cap)
    local function coin(s, c)                  -- s metres devant, c metres a droite
        return x + ux * s + uy * c, y + uy * s - ux * c
    end
    for _, p in ipairs({ { 3.2, 1.3 }, { 3.2, -1.3 }, { -3.2, 1.3 }, { -3.2, -1.3 }, { -4.6, 0 } }) do
        local cx, cy = coin(p[1], p[2])
        local cz = Arrivee.sol_a(cx, cy, z)
        if cz == nil or math.abs(cz - z) > 0.35 then
            return false
        end
    end
    for _, h in ipairs({ 0.6, 1.8 }) do
        for _, p in ipairs({ { 4, 1.7, -5.4, 1.7 }, { 4, -1.7, -5.4, -1.7 }, { 4, 1.7, 4, -1.7 }, { -5.4, 1.7, -5.4, -1.7 },
            { 4, 1.7, -5.4, -1.7 }, { 4, -1.7, -5.4, 1.7 }, { 4, 0, -5.4, 0 } }) do
            local ax, ay = coin(p[1], p[2])
            local bx, by = coin(p[3], p[4])
            if Arrivee.rayon(ax, ay, z + h, bx, by, z + h) or Arrivee.rayon(bx, by, z + h, ax, ay, z + h) then
                return false
            end
        end
    end
    o.a_garer = false
    o.van = { x = x, y = y, z = z, cap = cap, etape = "modele", t = 0, modele = o.modele_van or vise.mm3_64(CAMIONNETTES[1]) }
    o.x, o.y = coin(-4.6, 0)
    o.z = z
    if o.repere ~= nil then
        reperes:remove_blip(o.repere)
    end
    marquer(o)
    journal(string.format("camionnette : place dégagée en %d essais, à %.0f m de toi", o.garer_n, distance(x, y, z)))
    return true
end

-- Le sol est-il charge a cet endroit ? Un personnage cree trop tot tombe a travers le decor, et le jeu
-- passe alors plus d'une seconde par image a s'en occuper. On demande donc le sol, et on attend.
function Arrivee.sol(o, d)
    if o.sol then
        return true
    end
    if temps < (o.sol_a or 0) then
        return false
    end
    o.sol_a = temps + 0.4
    appel("STREAMING::REQUEST_COLLISION_AT_COORD", "v3->", o.x, o.y, o.z)
    if appel("ENTITY::HAS_COLLISION_LOADED_AROUND_POSITION", "v3->b", o.x, o.y, o.z) == true then
        local b = buffer.create(16)
        if appel("MISC::GET_GROUND_Z_AND_NORMAL_FOR_3D_COORD", "v3,buf,buf->b", o.x, o.y, o.z + 2, b, buffer.create(16)) == true
            and math.abs(buffer.readf32(b, 0) - o.z) < 2.5 then
            o.z = buffer.readf32(b, 0)
            o.sol = true
        end
    end
    if not o.sol and d < Arrivee.force then
        o.sol = true
        journal("sol : pas confirmé, on tente quand même")
    elseif o.sol then
        journal(string.format("sol : prêt à %.0f m (%.1f %.1f %.1f)", d, o.x, o.y, o.z))
    end
    return o.sol == true
end

-- Un personnage demande qui n'est pas a sa place est surement tombe dessous : on le retire
function Arrivee.nettoyer(o)
    local b = buffer.create(16)
    if appel("PED::GET_CLOSEST_PED", "v3,f32,b,b,buf,b,b,b,b->b", o.x, o.y, o.z - 45, 43, true, true, b,
        false, false, false, false) ~= true then
        return
    end
    local h = buffer.readstring(b, 0, 16)
    if vise.native.handle_valid(h) and h ~= moi and existe(h)
        and tostring(appel("ENTITY::GET_ENTITY_MODEL", "h->u64", h)) == o.modele then
        journal("personnage tombé sous le sol : retiré")
        equipe:delete(h)
    end
end

-- Creer un personnage fige le jeu plusieurs secondes (mesure trois fois sur trois), et un plantage connu de
-- VISE vient de la. On cherche donc quelqu'un qui est deja la.
-- Rend x, y, z ; ou nil et la raison du refus
function Arrivee.convient(o, h)
    if not vise.native.handle_valid(h) or h == moi or not existe(h) then
        return nil, "personne"
    elseif h == o.ped or table.find(o.membres or {}, h) ~= nil then
        return nil, "occupé"
    elseif appel("PED::IS_PED_HUMAN", "h->b", h) ~= true then
        return nil, "animal"
    elseif est_mort(h) then
        return nil, "mort"
    elseif appel("PED::IS_PED_IN_ANY_VEHICLE", "h,b->b", h, true) == true then
        return nil, "en voiture"
    elseif appel("ENTITY::IS_ENTITY_A_MISSION_ENTITY", "h->b", h) == true or appel("PED::_IS_PED_A_COP", "h->b", h) == true then
        return nil, "occupé"
    end
    local x, y, z = appel("ENTITY::GET_ENTITY_COORDS", "h,b->v3", h, false)
    if type(x) ~= "number" or math.abs(z - o.z) > 10 or distance(x, y, z) < 6 then
        return nil, "mal placé"
    elseif Outils.sur_route(x, y, z - 1) then
        return nil, "sur la route"
    elseif Outils.interdit(x, y) then
        return nil, "zone interdite"
    end
    local interieur = appel("INTERIOR::GET_INTERIOR_FROM_ENTITY", "h->i32", h)
    if type(interieur) == "number" and interieur ~= 0 then
        return nil, "à l'intérieur"
    end
    return x, y, z
end

-- Le jeu ne donne qu'une personne par question : on demande en cercles, autour du point puis autour de toi
function Arrivee.passant(o)
    local vus, refus = {}, {}
    for _, centre in ipairs({ { o.x, o.y, o.z + 1 }, { px, py, pz } }) do
        for anneau = 0, 9 do           -- jusqu'a 75 m
            local n = math.max(1, anneau * 6)
            for k = 1, n do
                local a, d = k * 2 * math.pi / n, anneau * 7.7
                local b = buffer.create(16)
                if appel("PED::GET_CLOSEST_PED", "v3,f32,b,b,buf,b,b,b,b->b", centre[1] + math.sin(a) * d, centre[2] + math.cos(a) * d,
                    centre[3], 5.8, true, true, b, false, true, true, true) == true then
                    local h = buffer.readstring(b, 0, 16)
                    if not vus[h] then
                        vus[h] = true
                        local x, y, z = Arrivee.convient(o, h)
                        if x ~= nil then
                            return h, x, y, z
                        elseif h ~= moi then
                            refus[y] = (refus[y] or 0) + 1
                        end
                    end
                end
            end
        end
    end
    local t = {}
    for raison, n in pairs(refus) do
        t[#t + 1] = n .. " " .. raison
    end
    o.refus = #t > 0 and table.concat(t, ", ") or "personne en vue"
    return nil
end

-- Personne dans le coin : le client donne un autre endroit, au lieu que le jeu cree quelqu'un
function Arrivee.deplacer(o)
    o.deplace = (o.deplace or 0) + 1
    journal("aucun passant : " .. tostring(o.refus))
    if o.deplace > 3 then
        return false
    end
    o.deplacement = true
    lancer_recherche(function(x, y, z)
        o.deplacement = false
        if livraison ~= o then
            return
        end
        if o.repere ~= nil then
            reperes:remove_blip(o.repere)
        end
        o.x, o.y, o.z, o.sol, o.passant_a = x, y, z, nil, nil
        o.fin = math.max(o.fin, temps + 420)
        marquer(o)
        dire(o.nom, "Trop désert ici, on se ferait remarquer. Rejoins-moi là.", math.floor(distance(x, y, z)) .. " m")
    end, function()
        o.deplacement = false
    end)
    return true
end

-- Le passant devient le client : il s'arrete, et le rendez-vous se fait la ou il est
function Arrivee.engager(o, h, x, y, z)
    appel("ENTITY::SET_ENTITY_AS_MISSION_ENTITY", "h,b,b->", h, true, true)
    appel("PED::SET_BLOCKING_OF_NON_TEMPORARY_EVENTS", "h,b->", h, true)
    Npc.clear_tasks(h)
    appel("TASK::TASK_STAND_STILL", "h,i32->", h, -1)
    equipe:track(h)
    if o.van ~= nil then                       -- sa place est derriere la camionnette
        appel("ENTITY::SET_ENTITY_COORDS", "h,v3,b,b,b,b,f32->", h, o.x, o.y, o.z + 1, false, false, false, false, 0)
        appel("ENTITY::SET_ENTITY_HEADING", "h,f32->", h, WorldNav.normalize_heading(o.van.cap + math.pi))
        o.ped = h
        journal(string.format("passant placé derrière la camionnette, à %.0f m de toi", distance(o.x, o.y, o.z)))
        return
    end
    journal(string.format("passant engagé à %.0f m du point, à %.0f m de toi",
        math.sqrt((x - o.x) * (x - o.x) + (y - o.y) * (y - o.y)), distance(x, y, z)))
    if o.repere ~= nil then
        reperes:remove_blip(o.repere)
    end
    o.x, o.y, o.z = x, y, z - 1
    marquer(o)
    o.ped = h
end

-- La camionnette est posee depuis un moment (ou il n'y en a pas) : au tour du personnage
function Arrivee.pret(o)
    if not Arrivee.garer(o) then
        return false
    end
    if o.van == nil then
        return true
    end
    if o.van.etape ~= "garee" and o.van.etape ~= "fini" then
        return false                       -- au pire, la camionnette abandonne apres 12 secondes
    end
    o.posee = o.posee or temps
    return temps - o.posee > 0.8
end

local function oter_prompt(o)
    if o.prompt ~= nil then
        pcall(Prompt.remove, o.prompt)
        o.prompt = nil
        o.prompt_apres = temps + 0.4
    end
end

local function ranger(o, garder_personnage)
    Arrivee.rendre(o)
    oter_prompt(o)
    if o.repere ~= nil then
        reperes:remove_blip(o.repere)
        o.repere = nil
        reperes:clear_waypoint()
    end
    if o.ped ~= nil and not garder_personnage then
        if not est_mort(o.ped) then
            Npc.clear_tasks(o.ped)
            Npc.set_ambient_wander(o.ped)
        end
        equipe:release(o.ped)
    end
    for _, h in ipairs(o.membres or {}) do
        if not o.hostile and not est_mort(h) then
            Npc.clear_tasks(h)
            Npc.set_ambient_wander(h)
        end
        equipe:release(h)
    end
    o.membres = nil
    o.ped = nil
    o.fini = true
end

-- Fait venir le personnage quand tu approches. Faux apres trois echecs.
local function faire_venir(o)
    local cap = o.van ~= nil and WorldNav.normalize_heading(o.van.cap + math.pi) or WorldNav.heading_between(o.x, o.y, px, py)
    if o.demande or o.deplacement or temps < (o.reessai or 0) then
        return true
    end
    if (o.echecs or 0) >= 3 then
        return false
    end
    if temps >= (o.passant_a or 0) then
        o.passant_a = temps + 0.4
        local h, x, y, z = Arrivee.passant(o)
        if h ~= nil then
            Arrivee.engager(o, h, x, y, z)
            return true
        end
    end
    if not o.gang and distance(o.x, o.y, o.z) > Arrivee.creer then
        return true                            -- on laisse une chance a un passant d'arriver
    end
    if o.gang then
        o.desert = o.desert or temps
        if temps - o.desert < 6 then
            return true
        end
    end
    if o.van == nil and o == livraison and not o.gang then
        o.desert = o.desert or temps
        if temps - o.desert < 6 then
            return true                        -- quelqu'un peut encore passer
        end
        o.desert = nil
        return Arrivee.deplacer(o)             -- jamais de creation pour un client
    end
    journal("le jeu crée quelqu'un : " .. tostring(o.refus or o.nom))
    o.demande = true
    equipe:spawn_async({
        -- la hauteur d'un personnage est celle de ses hanches : au ras du sol, il apparaissait enterre
        model = o.modele, x = o.x, y = o.y, z = o.z + 1, snap_ground = false,
        heading = cap,
        block_non_temp_events = true, mission_entity = true, timeout_ms = 8000, search_radius = 6,
    }, function(ped, pourquoi)
        o.demande = false
        if o.fini then
            if ped ~= nil then
                equipe:delete(ped)
            end
            return
        end
        if ped == nil then
            o.echecs = (o.echecs or 0) + 1
            o.reessai = temps + 2
            o.sol = nil
            journal("personnage non créé : " .. tostring(pourquoi))
            Arrivee.nettoyer(o)
            return
        end
        o.ped = ped
    end)
    return true
end

-- Vrai quand tu utilises le point d'action du personnage (ou la touche E tout pres de lui).
local function action(o, texte, appuie)
    if not a_pied or caisse ~= nil then
        oter_prompt(o)
        return false
    end
    local x, y, z = appel("ENTITY::GET_ENTITY_COORDS", "h,b->v3", o.ped, false)
    if type(x) ~= "number" then
        return false
    end
    local d = distance(x, y, z)
    if d > 8 then
        oter_prompt(o)
        return false
    end
    if o.prompt == nil and temps >= (o.prompt_apres or 0) then
        o.prompt = Prompt.on(o.ped, Lang.t(texte), 0, 0, 0.3)
        o.prompt_apres = temps + 3
    elseif o.prompt ~= nil and temps >= o.prompt_apres then
        o.prompt_apres = temps + 3
        if not Prompt.exists(o.prompt) then
            oter_prompt(o)
        end
    end
    if o.prompt ~= nil and Prompt.pressed(o.prompt) then
        return true
    end
    return appuie and d < 2.8
end

-- ---- Echange de main a main -------------------------------------------------------------------
-- La remise du jeu lui-meme (TASK::_TASK_HANDOVER), reglee comme le fait ViceHustling : a +0x10 celui
-- qui recoit, a +0x34 le chiffre 2 (la cible est un personnage).
local echange = nil            -- ped, n, suite, milieu, fin

local function remettre(de, a)
    local f = buffer.create(0x60)
    buffer.writestring(f, 0x10, a)
    buffer.writei32(f, 0x34, 2)
    return appel("TASK::_TASK_HANDOVER", "h,buf->b", de, f) == true
end

-- milieu = appele quand tu as donne (rend vrai pour s'arreter la), fin = quand tu as recu
local function lancer_echange(ped, milieu, fin)
    local x, y = appel("ENTITY::GET_ENTITY_COORDS", "h,b->v3", ped, false)
    if type(x) == "number" then
        appel("ENTITY::SET_ENTITY_HEADING", "h,f32->", ped, WorldNav.heading_between(x, y, px, py))
    end
    echange = { ped = ped, n = 0, suite = temps, milieu = milieu, fin = fin }
end

local function pas_echange()
    local e = echange
    if e == nil then
        return
    end
    if not existe(e.ped) or est_mort(e.ped) or mort_depuis ~= nil then
        echange = nil              -- la livraison ou le fournisseur reglent la suite
        return
    end
    if temps < e.suite then
        return
    end
    e.n = e.n + 1
    if e.n == 1 then
        e.donne = remettre(moi, e.ped)
        e.suite = temps + (e.donne and 1.8 or 0.4)
    elseif e.n == 2 then
        if e.milieu ~= nil and e.milieu() then
            echange = nil
            return
        end
        e.recu = remettre(e.ped, moi)
        e.suite = temps + (e.recu and 1.8 or 0.4)
    else
        echange = nil
        journal("échange : tu donnes " .. (e.donne and "oui" or "refusé") .. ", tu reçois " .. (e.recu and "oui" or "refusé"))
        if e.fin ~= nil then
            e.fin()
        end
    end
end

-- ---- Camionnette -------------------------------------------------------------------------------
local function liberer_modele(v)
    if v.demande then
        v.demande = false
        appel("STREAMING::SET_MODEL_AS_NO_LONGER_NEEDED", "u64->", v.modele)
    end
end

local function ranger_camionnette(v)
    if v == nil then
        return
    end
    liberer_modele(v)
    if v.h ~= nil and existe(v.h) then
        appel("VEHICLE::SET_VEHICLE_DOORS_SHUT", "h,b->", v.h, false)
        local b = buffer.create(16)
        buffer.writestring(b, 0, v.h)
        appel("ENTITY::SET_ENTITY_AS_NO_LONGER_NEEDED", "buf->", b)
    end
    v.h, v.etape = nil, "fini"
end

local function pas_camionnette(v, dt)
    if v == nil or v.etape == "fini" or v.etape == "garee" then
        return
    end
    v.t = v.t + dt
    if v.etape == "modele" then
        if not v.demande then
            if appel("STREAMING::IS_MODEL_VALID", "u64->b", v.modele) ~= true then
                journal("camionnette : modèle inconnu")
                v.etape = "fini"
                return
            end
            v.demande = true
            appel("STREAMING::REQUEST_MODEL", "u64->", v.modele)
        elseif appel("STREAMING::HAS_MODEL_LOADED", "u64->b", v.modele) == true then
            if vehicule_proche(v.x, v.y, v.z, 4, "0x0000000000000000") ~= nil then
                journal("camionnette : place déjà prise")
                ranger_camionnette(v)
                return
            end
            local b = buffer.create(16)
            v.sol = v.z
            if appel("MISC::GET_GROUND_Z_AND_NORMAL_FOR_3D_COORD", "v3,buf,buf->b", v.x, v.y, v.z + 2, b, buffer.create(16)) == true
                and math.abs(buffer.readf32(b, 0) - v.z) < 3 then
                v.sol = buffer.readf32(b, 0)
            end
            local pris = appel("VISE::_CREATE_VEHICLE", "u64,v3,f32->i32", v.modele, v.x, v.y, v.sol + 0.5, v.cap)
            if pris == 1 then
                v.etape, v.t = "attente", 0
            elseif pris ~= 0 then
                journal("camionnette : refusée par le jeu")
                ranger_camionnette(v)
                return
            end
        end
        if v.etape == "modele" and v.t > 12 then
            journal("camionnette : trop longue à charger")
            ranger_camionnette(v)
        end
        return
    end
    -- creee : on la retrouve a sa place, puis on ouvre l'arriere
    local h = v.h or vehicule_proche(v.x, v.y, v.sol, 4, v.modele)
    if h == nil then
        if v.t > 8 then
            journal("camionnette : introuvable après sa création")
            ranger_camionnette(v)
        end
        return
    end
    if v.h == nil then
        v.h, v.t = h, 0
        liberer_modele(v)
        appel("ENTITY::SET_ENTITY_AS_MISSION_ENTITY", "h,b,b->", h, true, true)
        appel("VEHICLE::SET_VEHICLE_ON_GROUND_PROPERLY", "h,b,i32,b->b", h, true, 0, true)
    elseif v.t > 0.7 then
        for _, porte_arriere in ipairs({ 2, 3, 5 }) do
            if appel("VEHICLE::_DOES_VEHICLE_HAVE_DOOR", "h,i32->b", h, porte_arriere) == true then
                appel("VEHICLE::SET_VEHICLE_DOOR_OPEN", "h,i32,b,b->", h, porte_arriere, false, false)
            end
        end
        v.etape = "garee"
        journal("camionnette : garée, portes ouvertes")
    end
end

-- ---- Ton vehicule et son coffre ---------------------------------------------------------------
local RIEN = "0x0000000000000000"

local function a_porte(h, i)
    return appel("VEHICLE::_DOES_VEHICLE_HAVE_DOOR", "h,i32->b", h, i) == true
end

-- Un coffre (5), ou les portes arriere d'une camionnette (2 et 3) : pas les motos ni les velos
function Outils.a_un_coffre(h)
    return a_porte(h, 5) or a_porte(h, 2)
end

local function bouger_coffre(h, ouvrir)
    if h == nil or not existe(h) then
        return
    end
    for _, i in ipairs(a_porte(h, 5) and { 5 } or { 2, 3 }) do
        if a_porte(h, i) then
            if ouvrir then
                appel("VEHICLE::SET_VEHICLE_DOOR_OPEN", "h,i32,b,b->", h, i, false, false)
            else
                appel("VEHICLE::SET_VEHICLE_DOOR_SHUT", "h,i32,b->", h, i, false)
            end
        end
    end
end

-- Ton vehicule s'il est la, sinon le plus proche de toi ; sauf = la camionnette de l'autre
local function vehicule_coffre(x, y, z, rayon, sauf)
    for k = 1, 2 do
        local h = vehicule_joueur
        if k == 2 then
            h = vehicule_proche(px, py, pz, math.min(rayon, 8), RIEN)
        end
        if h ~= nil and h ~= sauf and existe(h) and Outils.a_un_coffre(h) then
            local vx, vy, vz = appel("ENTITY::GET_ENTITY_COORDS", "h,b->v3", h, false)
            if type(vx) == "number" and (vx - x) * (vx - x) + (vy - y) * (vy - y) < rayon * rayon and math.abs(vz - z) < 8 then
                return h
            end
        end
    end
    return nil
end

-- Largeur, longueur et centre d'un modele, ou nil
function Outils.mesurer(modele)
    local bas, haut = buffer.create(16), buffer.create(16)
    appel("MISC::GET_MODEL_DIMENSIONS", "u64,buf,buf->", modele, bas, haut)
    local a = { buffer.readf32(bas, 0), buffer.readf32(bas, 4), buffer.readf32(bas, 8) }
    local b = { buffer.readf32(haut, 0), buffer.readf32(haut, 4), buffer.readf32(haut, 8) }
    for i = 1, 3 do
        if not (b[i] - a[i] > 0.02 and b[i] - a[i] < 30) then
            return nil
        end
    end
    return { l = b[1] - a[1], p = b[2] - a[2], x = (a[1] + b[1]) / 2, y = (a[2] + b[2]) / 2, z = (a[3] + b[3]) / 2, arriere = a[2] }
end

-- Le point derriere le vehicule, ou l'on se tient pour charger
function Outils.derriere(h)
    local modele = appel("ENTITY::GET_ENTITY_MODEL", "h->u64", h)
    local m = modele ~= nil and Outils.mesurer(modele) or nil
    local x, y, z = appel("ENTITY::GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS", "h,v3->v3", h, 0, (m and m.arriere or -2.5) - 0.3, 0)
    if type(x) == "number" then
        return x, y, z
    end
    return nil
end

-- ---- La caisse d'armes -------------------------------------------------------------------------
-- La caisse des missions du jeu, avec la prise en main faite pour elle. VISE 0.5.0 ne sait pas creer un
-- objet : on le demande au plugin de ViceHustling (drug-inv.asi, par sylvester, CC BY-NC 4.0).
local MODELES_CAISSE = { "prop_am_military_crate_carry_02a", "prop_am_military_crate_carry_02a_small", "prop_am_flightcase_01a" }
local PRISE = vise.joaat("gameplay@interaction_prop@common@grip@custom@military_crate_02a")
local GRIP, HAUT_DU_CORPS = vise.joaat("grip"), vise.joaat("upperbody_filter")
local PLACE = 31               -- le dernier emplacement d'objet du plugin ; ViceHustling va jusqu'a 21
local MONTER = { vise.joaat("INPUT_ENTER"), vise.joaat("INPUT_VEH_ENTER") }

-- Boucle, sur le haut du corps, dans l'emplacement secondaire : on peut marcher avec.
-- Reglages : phase 10, vitesse 14, poids 18, filtre 1C, fondus 20 et 24, duree 28, boucle 38, secondaire 40.
local function jouer_geste(qui, dossier, geste, boucle, vitesse)
    local p = buffer.create(0x90)
    buffer.writeu32(p, 0x08, dossier)
    buffer.writeu32(p, 0x0C, geste)
    buffer.writef32(p, 0x14, vitesse)
    buffer.writef32(p, 0x18, 1)
    buffer.writeu32(p, 0x1C, HAUT_DU_CORPS)
    buffer.writef32(p, 0x20, 0.25)
    buffer.writef32(p, 0x24, 0.25)
    buffer.writei32(p, 0x28, -1)
    buffer.writeu32(p, 0x38, boucle and 1 or 0)
    buffer.writeu32(p, 0x40, 1)
    appel("TASK::PLAY_ENTITY_SCRIPTED_ANIM", "h,buf->", qui, p)
end

local function jouer_prise()
    jouer_geste(moi, PRISE, GRIP, true, 1)
end

-- Le milieu de tes deux mains, devant toi : distance en avant et hauteur
function Outils.milieu_mains(fx, fy)
    local cotes = { {}, {} }
    local vides = 0
    for i = 0, 399 do
        local x, y, z = appel("ENTITY::GET_WORLD_POSITION_OF_ENTITY_BONE", "h,i32->v3", moi, i)
        if type(x) ~= "number" or (x == 0 and y == 0 and z == 0) then
            vides = vides + 1
            if vides >= 8 then
                break
            end
        else
            vides = 0
            local dx, dy, dz = x - px, y - py, z - pz
            local avant, cote = dx * fx + dy * fy, dx * fy - dy * fx
            if avant > 0.15 and math.abs(cote) > 0.08 and math.abs(cote) < 0.7 and dz > -0.5 and dz < 0.6 then
                table.insert(cotes[cote > 0 and 1 or 2], { avant, dz })
            end
        end
    end
    local avant, haut = 0, 0
    for k = 1, 2 do
        local c = cotes[k]
        if #c < 3 then
            return 0.42, 0.05, false
        end
        table.sort(c, function(a, b) return a[1] > b[1] end)
        local n = math.min(#c, 10)
        for i = 1, n do
            avant, haut = avant + c[i][1] / n / 2, haut + c[i][2] / n / 2
        end
    end
    return math.max(0.25, math.min(0.65, avant)), math.max(-0.3, math.min(0.4, haut)), true
end

-- Accroche la caisse devant toi, entre tes mains
local function accrocher(c, quart)
    local m = c.mesure or { l = 1, p = 0.5, x = 0, y = 0, z = 0 }
    local tourne = m.p > m.l * 1.15                -- plus longue que large : un quart de tour
    local x, y = -m.x, c.avant - m.y
    if tourne then
        x, y = m.y, c.avant - m.x
    end
    appel("ENTITY::ATTACH_ENTITY_TO_ENTITY", "h,h,i32,v3,v3,b,b,b,b,i32->", c.h, moi, -1, x, y, c.haut - m.z,
        0, 0, tourne and quart or 0, false, false, false, false, 2)
    c.tourne = tourne
end

local function lacher_objet(c)
    appel("TASK::STOP_ANIM_TASK", "h,u32,u32,f32->", moi, PRISE, GRIP, -4)
    if c.anim then
        appel("STREAMING::REMOVE_ANIM_DICT", "u32->", PRISE)
    end
    if c.h ~= nil and existe(c.h) then
        appel("ENTITY::DETACH_ENTITY", "h,b,b->", c.h, false, false)
        appel("ENTITY::SET_ENTITY_VISIBLE", "h,b->", c.h, false)
    end
    if c.demande then
        vise.log("drug_dealer: PROP D " .. PLACE)
    end
    oter_prompt(c)
end

-- Les armes de la caisse vont dans ton stock
local function ranger_armes()
    local s = sauve.caisse
    sauve.caisse = nil
    if s ~= nil then
        sauve.stock[s.id] = sauve.stock[s.id] + s.n
        vide_dit = false
    end
    a_enregistrer()
end

local function prendre_caisse(arme, n)
    sauve.caisse = { id = arme.id, n = n }
    caisse = { etape = "attente", t = 0, quoi = n .. " x " .. arme.nom }
    a_enregistrer()
end

local function perdre_caisse()
    compter("perdues", sauve.caisse ~= nil and sauve.caisse.n or 0)
    lacher_objet(caisse)
    bouger_coffre(caisse.veh, false)
    caisse, sauve.caisse = nil, nil
    a_enregistrer()
end

-- Demande un objet au plugin, juste devant toi. Faux si aucun des modeles n'existe.
local function demander_objet(c, modeles, place)
    for _, nom in ipairs(modeles) do
        local h = vise.mm3_64(nom)
        if appel("STREAMING::IS_MODEL_VALID", "u64->b", h) == true then
            c.modele = h
            break
        end
    end
    local fx, fy = appel("ENTITY::GET_ENTITY_FORWARD_VECTOR", "h->v3", moi)
    if c.modele == nil or type(fx) ~= "number" then
        return false
    end
    c.x, c.y, c.z = px + fx * 0.8, py + fy * 0.8, pz - 0.9
    local hex = string.lower(string.gsub(tostring(c.modele), "^0[xX]", ""))
    hex = string.rep("0", 16 - #hex) .. hex
    vise.log(string.format("drug_dealer: PROP S %d %s %.2f %.2f %.2f %.1f", place, hex, c.x, c.y, c.z, 0))
    c.demande, c.t = true, 0
    return true
end

-- L'objet demande est-il arrive ?
local function trouver_objet(c)
    local h = appel("OBJECT::GET_CLOSEST_OBJECT_OF_TYPE", "v3,f32,u64,b,b,b->h", c.x, c.y, c.z, 1.5, c.modele, false, false, false)
    if vise.native.handle_valid(h) and existe(h) then
        c.h, c.t, c.mesure = h, 0, Outils.mesurer(c.modele)
        return true
    end
    return false
end

local function caisse_creer(c)
    if not demander_objet(c, MODELES_CAISSE, PLACE) then
        return false
    end
    appel("STREAMING::REQUEST_ANIM_DICT", "u32->", PRISE)
    c.anim, c.etape = true, "creation"
    return true
end

local function caisse_directe(c, pourquoi)
    journal("caisse : " .. pourquoi .. ", armes rangées directement")
    lacher_objet(c)
    caisse = nil
    ranger_armes()
    dire(nil, "Armes rangées dans ton stock.", "+" .. c.quoi)
end

local function pas_caisse(appuie, dt)
    local c = caisse
    if c == nil then
        return
    end
    c.t = c.t + dt
    if c.etape == "attente" then
        if echange == nil and not caisse_creer(c) then       -- apres la poignee de main
            caisse_directe(c, "modèle inconnu")
        end
        return
    elseif c.etape == "creation" then
        if temps >= (c.regard or 0) then
            c.regard = temps + 0.25
            if trouver_objet(c) then
                c.etape = "prise"
                return
            end
        end
        if c.t > 15 then
            caisse_directe(c, "le plugin ne l'a pas créée")
        end
        return
    elseif c.etape == "fermer" then
        if c.t > 1.2 then
            bouger_coffre(c.veh, false)
            caisse = nil
        end
        return
    end
    if not existe(c.h) then
        caisse_directe(c, "le jeu l'a retirée")
        return
    end
    for i = 1, #MONTER do
        appel("PAD::DISABLE_CONTROL_ACTION", "i32,u32,b->", 0, MONTER[i], false)
    end
    if c.etape == "prise" then
        local prete = appel("STREAMING::HAS_ANIM_DICT_LOADED", "u32->b", PRISE) == true
        if not c.joue and c.t > 0.5 and (prete or c.t > 4) then
            c.joue, c.joue_a = prete and "oui" or "non", c.t
            appel("ENTITY::FREEZE_ENTITY_POSITION", "h,b->", c.h, false)
            appel("ENTITY::SET_ENTITY_COLLISION", "h,b,b->", c.h, false, false)
            if prete then
                jouer_prise()
            end
        elseif c.joue and c.t > c.joue_a + 0.6 then
            local fx, fy = appel("ENTITY::GET_ENTITY_FORWARD_VECTOR", "h->v3", moi)
            local vu
            c.avant, c.haut, vu = Outils.milieu_mains(fx or 0, fy or 1)
            accrocher(c, math.pi / 2)
            c.etape, c.t, c.regard = "portee", 0, temps + 1
            journal(string.format("caisse : dans tes mains, animation %s, mains %s (%.2f, %.2f), modèle %s", c.joue,
                vu and "vues" or "non vues", c.avant, c.haut, tostring(c.modele)))
        end
        return
    end
    -- portee : de temps en temps, on verifie qu'elle tient et que tes bras aussi
    if temps >= c.regard then
        c.regard = temps + 1
        if c.tourne and not c.quart_vu then
            c.quart_vu = true
            local a, b = appel("ENTITY::GET_ENTITY_HEADING", "h->f32", c.h), appel("ENTITY::GET_ENTITY_HEADING", "h->f32", moi)
            if type(a) == "number" and type(b) == "number" and math.abs(math.sin(a - b)) < 0.8 then
                accrocher(c, 90)           -- le jeu comptait en degres
            end
        elseif appel("ENTITY::IS_ENTITY_ATTACHED_TO_ENTITY", "h,h->b", c.h, moi) == false then
            accrocher(c, math.pi / 2)
            c.quart_vu = false
        end
        if c.joue == "oui" and appel("ENTITY::IS_ENTITY_PLAYING_ANIM", "h,u32,u32,i32->b", moi, PRISE, GRIP, 1) == false then
            jouer_prise()
        end
        local veh = vehicule_coffre(px, py, pz, 9, contact ~= nil and contact.van ~= nil and contact.van.h or nil)
        if veh ~= c.veh then
            bouger_coffre(c.veh, false)
            bouger_coffre(veh, true)
            c.veh = veh
            oter_prompt(c)
        end
        if veh ~= nil then
            c.vx, c.vy, c.vz = Outils.derriere(veh)
        end
    end
    local pose = false
    if not a_pied then
        pose = true                        -- monte malgre tout : elle part avec toi
    elseif c.veh ~= nil and c.vx ~= nil then
        local d = distance(c.vx, c.vy, pz)
        if d > 4 then
            oter_prompt(c)
        elseif c.prompt == nil and temps >= (c.prompt_apres or 0) then
            c.prompt = Prompt.at(c.vx, c.vy, c.vz + 0.3, Lang.t("Ranger la caisse"))
            c.prompt_apres = temps + 3
        end
        pose = c.prompt ~= nil and Prompt.pressed(c.prompt) or (appuie and d < 2.2)
    end
    if pose then
        lacher_objet(c)
        ranger_armes()
        son("ok")
        dire(nil, "Caisse rangée dans le coffre.", "+" .. c.quoi)
        c.etape, c.t = "fermer", 0
    end
end

-- ---- Le sac sur ton dos ------------------------------------------------------------------------
-- Le jeu ajoute bien le sac a ton inventaire, mais ne le montre pas. On accroche donc le sac de sport
-- "armes" du jeu a ta colonne. Les axes d'un os ne sont ecrits nulle part : on les lit, puis on essaie les
-- facons de compter les angles jusqu'a ce que le sac soit droit (idee et calcul : body_prop, VISE, MIT).
local Dos = { place = 30, o = nil, reglage = nil,
    modeles = { "prop_am_con_bag_player_duffle_01a", "prop_am_con_bag_player_duffle_01b" },
    axes = { { 2, 1, 3 }, { 1, 2, 3 }, { 3, 1, 2 }, { 1, 3, 2 }, { 2, 3, 1 }, { 3, 2, 1 } } }

-- Une matrice : m[ligne][colonne], une colonne par axe
function Dos.mul(a, b)
    local m = {}
    for l = 1, 3 do
        m[l] = {}
        for c = 1, 3 do
            m[l][c] = a[l][1] * b[1][c] + a[l][2] * b[2][c] + a[l][3] * b[3][c]
        end
    end
    return m
end

function Dos.inverse(a)
    return { { a[1][1], a[2][1], a[3][1] }, { a[1][2], a[2][2], a[3][2] }, { a[1][3], a[2][3], a[3][3] } }
end

function Dos.fois(m, x, y, z)
    return m[1][1] * x + m[1][2] * y + m[1][3] * z, m[2][1] * x + m[2][2] * y + m[2][3] * z, m[3][1] * x + m[3][2] * y + m[3][3] * z
end

-- La position et les axes d'une entite dans le monde
function Dos.cadre(e)
    local p = {}
    for i, v in ipairs({ { 0, 0, 0 }, { 1, 0, 0 }, { 0, 1, 0 }, { 0, 0, 1 } }) do
        local x, y, z = appel("ENTITY::GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS", "h,v3->v3", e, v[1], v[2], v[3])
        if type(x) ~= "number" or type(y) ~= "number" or type(z) ~= "number" then
            return nil
        end
        p[i] = { x, y, z }
    end
    local m = {}
    for l = 1, 3 do
        m[l] = { p[2][l] - p[1][l], p[3][l] - p[1][l], p[4][l] - p[1][l] }
    end
    return { o = p[1], m = m }
end

-- Les trois angles d'une rotation, pour un ordre d'axes donne
function Dos.angles(q, m)
    local i, j, k = q[1], q[2], q[3]
    local s = (j - i) % 3 == 1 and 1 or -1
    local a = { 0, 0, 0 }
    a[j] = math.asin(math.max(-1, math.min(1, -s * m[k][i])))
    a[i] = math.atan2(s * m[k][j], m[k][k])
    a[k] = math.atan2(s * m[j][i], m[i][i])
    return a
end

-- L'os de la colonne le plus proche du haut du dos
function Dos.trouver_os(corps)
    local inv, vides, avant, choix, dmin = Dos.inverse(corps.m), 0, nil, nil, 9
    for i = 0, 399 do
        local x, y, z = appel("ENTITY::GET_WORLD_POSITION_OF_ENTITY_BONE", "h,i32->v3", moi, i)
        local ici = nil
        if type(x) ~= "number" or (x == 0 and y == 0 and z == 0) then
            vides = vides + 1
            if vides >= 8 then
                break
            end
        else
            vides = 0
            local a, b, c = Dos.fois(inv, x - corps.o[1], y - corps.o[2], z - corps.o[3])
            if math.abs(a) < 0.06 and math.abs(b) < 0.16 then
                ici = c
                local d = math.abs(c - 0.3)
                if avant ~= nil and c - avant > 0.03 and c - avant < 0.22 and d < dmin then
                    choix, dmin = i, d
                end
            end
        end
        avant = ici
    end
    return choix
end

-- La pose du jeu, mesuree sur Jason pendant un vol du jeu (le meme sac) : l'origine du sac et ses trois axes,
-- dans le repere du corps (x a droite, y devant, z en haut). m[ligne][colonne], une colonne par axe du sac.
Dos.jeu = { o = { -0.10, -0.267, 0.054 },
    m = { { -0.833, -0.542, 0.109 }, { 0.514, -0.686, 0.516 }, { -0.205, 0.486, 0.85 } } }

-- Ou le sac doit etre maintenant : comme le jeu le porte, plus tes reglages
function Dos.cible(c)
    local corps = Dos.cadre(moi)
    if corps == nil then
        return nil
    end
    local s, g = sauve.sac, math.pi / 180
    local function tour(v, k)                  -- rotation de v degres autour de l'axe k
        local a, b = math.cos(v * g), math.sin(v * g)
        return k == 1 and { { 1, 0, 0 }, { 0, a, -b }, { 0, b, a } } or k == 2 and { { a, 0, b }, { 0, 1, 0 }, { -b, 0, a } }
            or { { a, -b, 0 }, { b, a, 0 }, { 0, 0, 1 } }
    end
    local j = Dos.jeu
    local axes = Dos.mul(corps.m, Dos.mul(tour(s.penche, 2), Dos.mul(tour(s.bascule, 1), Dos.mul(tour(s.tourne, 3), j.m))))
    local x, y, z = Dos.fois(corps.m, j.o[1] + s.cote / 100, j.o[2] - s.recul / 100, j.o[3] + s.haut / 100)
    return { o = { corps.o[1] + x, corps.o[2] + y, corps.o[3] + z }, m = axes }
end

function Dos.attacher(c, x, y, z, a)
    c.pose = { x, y, z, a[1], a[2], a[3] }
    appel("ENTITY::ATTACH_ENTITY_TO_ENTITY", "h,h,i32,v3,v3,b,b,b,b,i32->", c.h, moi, c.os, x, y, z, a[1], a[2], a[3],
        false, false, false, false, 2)
end

-- Essaie la facon numero n (1 a 12) : six ordres d'axes, en degres puis en radians
function Dos.essayer(c, n)
    local but = Dos.cible(c)
    if but == nil then
        return
    end
    local inv = Dos.inverse(c.base.m)
    local x, y, z = Dos.fois(inv, but.o[1] - c.base.o[1], but.o[2] - c.base.o[2], but.o[3] - c.base.o[3])
    local a = Dos.angles(Dos.axes[(n - 1) % 6 + 1], Dos.mul(inv, but.m))
    local k = n <= 6 and 180 / math.pi or 1
    Dos.attacher(c, x, y, z, { a[1] * k, a[2] * k, a[3] * k })
end

function Dos.droit(c)
    local but, ici = Dos.cible(c), Dos.cadre(c.h)
    if but == nil or ici == nil then
        return false
    end
    local ecart, loin = 0, 0
    for l = 1, 3 do
        loin = loin + (but.o[l] - ici.o[l]) * (but.o[l] - ici.o[l])
        for k = 1, 3 do
            ecart = math.max(ecart, math.abs(but.m[l][k] - ici.m[l][k]))
        end
    end
    -- au plus 6 cm de la place voulue : un sac a cote du dos n'est pas accepte
    return ecart < 0.2 and loin < 0.06 * 0.06, math.sqrt(loin) + ecart * 0.3
end

function Dos.mettre()
    if REGLAGES.braquage_sac and Dos.o == nil then
        Dos.o = { etape = "debut", t = 0 }
    end
end

-- Pendant que tu vises, le buste tourne et les mesures seraient fausses
function Dos.calme()
    return a_pied and appel("PLAYER::IS_PLAYER_FREE_AIMING", "i32->b", 0) ~= true and (braquage == nil or braquage.fouille == nil)
end

-- La pose trouvee est gardee : elle ne depend que du personnage
function Dos.qui()
    return appel("PED::IS_PED_MALE", "h->b", moi) == false and "femme" or "homme"
end

function Dos.regler_page()
    return menu.ouvert and menu.page == "sac"
end

function Dos.montrer(c, oui)
    appel("ENTITY::SET_ENTITY_VISIBLE", "h,b->", c.h, oui)
end

function Dos.enlever()
    local c = Dos.o
    Dos.o = nil
    if c == nil or not c.demande then
        return
    end
    if c.h ~= nil and existe(c.h) then
        appel("ENTITY::DETACH_ENTITY", "h,b,b->", c.h, false, false)
        Dos.montrer(c, false)
    end
    vise.log("drug_dealer: PROP D " .. Dos.place)
end

-- Le sac est arrive : on cherche la colonne et on l'y pose a zero, invisible, pour lire les axes de l'os
function Dos.lire(c)
    local corps = Dos.cadre(moi)
    if corps == nil then
        return
    end
    appel("ENTITY::FREEZE_ENTITY_POSITION", "h,b->", c.h, false)
    appel("ENTITY::SET_ENTITY_COLLISION", "h,b,b->", c.h, false, false)
    c.os = Dos.trouver_os(corps)
    if c.os == nil then
        -- pas de colonne : accroche au corps entier, un peu raide
        c.os, c.etape = -1, "porte"
        local but = Dos.cible(c)
        local x, y, z = Dos.fois(Dos.inverse(corps.m), but.o[1] - corps.o[1], but.o[2] - corps.o[2], but.o[3] - corps.o[3])
        Dos.attacher(c, x, y, z, { 0, 0, 0 })
        journal("sac visible : colonne non trouvée")
        return
    end
    Dos.montrer(c, false)
    c.calme = Dos.calme()
    Dos.attacher(c, 0, 0, 0, { 0, 0, 0 })
    c.etape, c.t, c.k, c.zero = "essai", 0, 0, true
end

-- Un essai sur deux : le sac est remis a zero sur l'os pour lire ses axes, puis tourne comme il faut
function Dos.chercher(c)
    c.t = 0
    if not c.zero then
        local bon, ecart = Dos.droit(c)
        if ecart ~= nil and (c.meilleur == nil or ecart < c.meilleur.ecart) then
            local p = c.pose
            c.meilleur = { ecart = ecart, n = c.n, pose = { p[1], p[2], p[3], p[4], p[5], p[6] } }
        end
        if bon then
            Dos.reglage, c.etape = c.n, "porte"
            local p = c.pose
            c.provisoire = not (Dos.calme() and c.calme)
            if c.provisoire then
                journal("sac visible : mesuré en bougeant, à refaire au calme")
            else
                sauve.sac.poses[Dos.qui()] = { os = c.os, x = p[1], y = p[2], z = p[3], a = p[4], b = p[5], c = p[6] }
                a_enregistrer()
            end
            Dos.montrer(c, true)
            journal(string.format("sac visible : sur ton dos, os %d, réglage %d, écart %.2f", c.os, c.n, ecart))
        else
            c.zero = true
            Dos.attacher(c, 0, 0, 0, { 0, 0, 0 })
        end
        return
    end
    c.base, c.k, c.zero = Dos.cadre(c.h), c.k + 1, false
    if c.base == nil or c.k > 13 then
        c.etape = "porte"
        local m = c.meilleur
        if m ~= nil then
            local p = m.pose
            Dos.attacher(c, p[1], p[2], p[3], { p[4], p[5], p[6] })
        end
        Dos.montrer(c, true)
        journal(string.format("sac visible : aucun réglage ne convient, le plus proche à %.2f (réglage %s)", m and m.ecart or -1,
            m and m.n or "-"))
        return
    end
    c.n = c.k == 1 and (Dos.reglage or 1) or c.k - 1       -- le reglage qui a deja marche d'abord
    Dos.essayer(c, c.n)
end

function Dos.pas(dt)
    local c = Dos.o
    if c == nil then
        return
    elseif braquage == nil and not Dos.regler_page() then
        Dos.enlever()
        return
    end
    c.t = c.t + dt
    if c.etape == "debut" then
        c.etape = demander_objet(c, Dos.modeles, Dos.place) and "creation" or "rien"
    elseif c.etape == "creation" then
        if temps >= (c.regard or 0) then
            c.regard = temps + 0.25
            if trouver_objet(c) then
                c.etape = "lire"
                journal("sac : modèle " .. tostring(c.modele) .. string.format(", %.2f x %.2f", c.mesure and c.mesure.l or 0, c.mesure and c.mesure.p or 0))
            elseif c.t > 15 then
                journal("sac visible : le plugin ne l'a pas créé")
                c.etape = "rien"
            end
        end
    elseif c.etape == "rien" then
        return
    elseif not existe(c.h) then
        journal("sac visible : le jeu l'a retiré")
        c.etape = "rien"
    elseif c.etape == "lire" then
        local pose = sauve.sac.poses[Dos.qui()]
        if c.t > 0.5 and pose ~= nil then
            appel("ENTITY::FREEZE_ENTITY_POSITION", "h,b->", c.h, false)
            appel("ENTITY::SET_ENTITY_COLLISION", "h,b,b->", c.h, false, false)
            c.os, c.etape = pose.os, "porte"
            Dos.attacher(c, pose.x, pose.y, pose.z, { pose.a, pose.b, pose.c })
            Dos.montrer(c, true)
        elseif c.t > 0.5 then
            Dos.lire(c)
        end
    elseif c.etape == "essai" then
        if c.t > 0.12 then
            Dos.chercher(c)
        end
    elseif temps >= (c.regard or 0) then
        c.regard = temps + 0.3
        if a_pied ~= c.montre then
            c.montre = a_pied
            Dos.montrer(c, a_pied)             -- en voiture, il traverserait le siege
        end
        c.tranquille = Dos.calme() and (c.tranquille or temps) or nil
        if appel("ENTITY::IS_ENTITY_ATTACHED_TO_ENTITY", "h,h->b", c.h, moi) == false
            or (c.provisoire and c.tranquille ~= nil and temps - c.tranquille > 1) then
            c.etape, c.t = "lire", 0
        end
    end
end

-- ---- Rendez-vous fixes ------------------------------------------------------------------------
-- Un repaire parmi les trois plus proches, jamais deux fois de suite le meme
local dernier_repaire = nil
local function choisir_repaire()
    local liste = {}
    for i = 1, #REPAIRES do
        if i ~= dernier_repaire then
            liste[#liste + 1] = { i = i, d = distance(REPAIRES[i][1], REPAIRES[i][2], REPAIRES[i][3]) }
        end
    end
    table.sort(liste, function(a, b) return a.d < b.d end)
    dernier_repaire = liste[math.random(math.min(3, #liste))].i
    return REPAIRES[dernier_repaire]
end

-- Tu approches du repaire : on cherche la place exacte, avec assez d'espace pour la camionnette
local function s_installer(o, rate)
    if temps < o.suivant then
        return
    end
    o.essais = o.essais + 1
    o.suivant = temps + 0.15
    local a, d = math.random() * 2 * math.pi, math.random() * (o.essais < 5 and 5 or 45)
    local ax, ay, az = o.lieu[1] + math.sin(a) * d, o.lieu[2] + math.cos(a) * d, o.lieu[3]
    local x, y, z, van = nil, nil, nil, nil
    if REGLAGES.camionnette then
        x, y, z, van = place_au_bord(ax, ay, az)
    end
    if van == nil then
        if o.garde == nil then
            local gx, gy, gz, bon = sol_proche(ax, ay, az, 20)
            local interieur = bon and appel("INTERIOR::GET_INTERIOR_AT_COORDS", "v3->i32", gx, gy, gz) or 0
            if bon and interieur == 0 then
                o.garde = { gx, gy, gz }
            end
        end
        if REGLAGES.camionnette and o.essais < 30 then
            return
        elseif o.garde == nil then
            if o.essais >= 60 then
                journal("repaire : aucune place à " .. o.lieu.nom)
                rate()
            end
            return
        end
        x, y, z = o.garde[1], o.garde[2], o.garde[3]
    end
    journal(string.format("%s à %s, %.1f %.1f %.1f, %s, %d essais", o.nom, o.lieu.nom, x, y, z,
        van and "avec camionnette" or "sans camionnette", o.essais))
    if o.repere ~= nil then
        reperes:remove_blip(o.repere)
    end
    if van ~= nil and o.modele_van ~= nil then
        van.modele = o.modele_van
    end
    o.x, o.y, o.z, o.van, o.etape = x, y, z, van, "route"
    o.a_garer = REGLAGES.camionnette and van == nil
    marquer(o)
end

-- ---- Commandes ------------------------------------------------------------------------------
local function attendre()
    prochaine = temps + math.random(REGLAGES.attente_min, REGLAGES.attente_max)
end

local function finir_livraison(qui, texte, detail, garder)
    if livraison ~= nil then
        ranger_camionnette(livraison.van)
        bouger_coffre(livraison.veh, false)
        ranger(livraison, garder)
        livraison = nil
    end
    attendre()
    if texte ~= nil then
        dire(qui, texte, detail)
    end
end

-- %s = les armes, puis le prix
local DEMANDES = {
    "Il me faut %s. Je paie %s.",
    "T'as %s ? J'ai %s en liquide.",
    "Besoin de %s, vite. %s cash.",
    "On m'a donné ton numéro. %s pour %s ?",
}

local DEMANDES_GANG = {
    "On veut %d armes, peu importe lesquelles. %s cash.",
    "On part en guerre. Il nous faut %d armes. %s cash.",
    "Amène %d armes, n'importe lesquelles. %s sur la table.",
}

-- Tire q armes au hasard dans le stock : { { arme, qte }, ... }
function Outils.repartir(q)
    local reste, pris = stock_total(), {}
    for _ = 1, q do
        local de, i = math.random(reste), 0
        repeat
            i = i + 1
            de = de - (sauve.stock[ARMES[i].id] - (pris[i] or 0))
        until de <= 0
        pris[i] = (pris[i] or 0) + 1
        reste = reste - 1
    end
    local lots = {}
    for i = 1, #ARMES do
        if pris[i] then
            lots[#lots + 1] = { arme = ARMES[i], qte = pris[i] }
        end
    end
    return lots
end

local function proposer(o, n, texte)
    local somme = 0
    o.qte = 0
    for _, lot in ipairs(o.lots) do
        somme = somme + lot.arme.vente * lot.qte
        o.qte = o.qte + lot.qte
    end
    o.prix = somme * (1 + REGLAGES.bonus_par_niveau * (n - 1)) * (0.9 + math.random() * 0.25)
    o.prix = math.floor(o.prix / 10 + 0.5) * 10
    o.quoi = o.gang and o.qte .. " armes" or o.qte .. " x " .. o.lots[1].arme.nom
    local de = math.random(100)
    o.genre = "client"
    if o.essai then
        o.genre = "client"
    elseif REGLAGES.essai_indic and sauve.stats.indics == 0 and not o.gang then
        o.genre = "indic"
        journal("essai : ce client est un indic")
    elseif de <= NIVEAUX[n].indic then
        o.genre = "indic"
    elseif de <= NIVEAUX[n].indic + NIVEAUX[n].vol then
        o.genre = "voleur"
    end
    o.texte = string.format(texte, o.gang and o.qte or o.quoi, argent(o.prix))
    o.gros = o.qte >= REGLAGES.gros
    o.fin = temps + REGLAGES.offre_duree
    offre = o
    dire(o.nom, o.texte, Manette.nom("menu") .. " : répondre" .. (o.gros and "   Véhicule obligatoire" or ""))
end

local function nouvelle_offre()
    local n = niveau()
    local nv, total = NIVEAUX[n], stock_total()
    if total == 0 then
        if not vide_dit then
            vide_dit = true
            dire(nil, Planque.en_tout() > 0 and "Tu n'as rien sur toi. Passe à ta planque." or "Stock vide. Appelle le fournisseur.", Manette.nom("menu") .. " : menu")
        end
        attendre()
        return
    end
    vide_dit = false
    if REGLAGES.essai_gang and sauve.stats.gangs == 0 and total >= 20 then
        local gang = GANGS[math.random(#GANGS)]
        proposer({ gang = gang, nom = gang.nom, modele = gang.modeles[1], essai = true,
            lots = Outils.repartir(math.random(20, math.min(25, total))) }, n, DEMANDES_GANG[math.random(#DEMANDES_GANG)])
        return
    end
    -- un gang n'appelle que si ton stock peut suivre
    if nv.gang and total >= nv.gang_mini and math.random(100) <= nv.gang then
        local gang = GANGS[math.random(#GANGS)]
        proposer({ gang = gang, nom = gang.nom, modele = gang.modeles[1],
            lots = Outils.repartir(math.random(nv.gang_mini, math.min(nv.gang_maxi, total))) },
            n, DEMANDES_GANG[math.random(#DEMANDES_GANG)])
        return
    end
    -- une arme dont il reste assez pour une commande normale, sinon n'importe laquelle
    local assez, toutes = {}, {}
    for i = 1, #ARMES do
        local s = sauve.stock[ARMES[i].id]
        if s > 0 then
            toutes[#toutes + 1] = ARMES[i]
        end
        if s >= nv.mini then
            assez[#assez + 1] = ARMES[i]
        end
    end
    local choix = #assez > 0 and assez or toutes
    local arme = choix[math.random(#choix)]
    local s = sauve.stock[arme.id]
    local client = CLIENTS[math.random(#CLIENTS)]
    proposer({ nom = client.nom, modele = client.modele,
        lots = { { arme = arme, qte = math.random(math.min(nv.mini, s), math.min(nv.maxi, s)) } } },
        n, DEMANDES[math.random(#DEMANDES)])
end

local function accepter()
    local o = offre
    if o == nil or recherche ~= nil then
        return
    end
    offre = nil
    if o.gros then
        -- une grosse commande se charge dans un endroit avec de la place
        local lieu = choisir_repaire()
        o.x, o.y, o.z, o.lieu = lieu[1], lieu[2], lieu[3], lieu
        o.etape, o.essais, o.suivant, o.fin = "approche", 0, 0, temps + REGLAGES.livraison_duree
        livraison = o
        marquer(o)
        dire(o.nom, "Rendez-vous ici : " .. lieu.nom .. ". Viens avec un véhicule.", math.floor(distance(o.x, o.y, o.z)) .. " m")
        return
    end
    lancer_recherche(function(x, y, z)
        o.x, o.y, o.z, o.etape, o.fin = x, y, z, "route", temps + REGLAGES.livraison_duree
        livraison = o
        marquer(o)
        dire(o.nom, "Je t'attends au point. Viens seul.")
    end, function()
        attendre()
        dire(o.nom, "Pas d'endroit discret par ici. Change de quartier.")
    end)
end

function Outils.retirer_stock(o)
    for _, lot in ipairs(o.lots) do
        sauve.stock[lot.arme.id] = math.max(0, sauve.stock[lot.arme.id] - lot.qte)
    end
    a_enregistrer()
end

local function butin(o, somme, texte, detail)
    oter_prompt(o)
    o.etape, o.butin, o.fin = "butin", somme, temps + 180
    dire(nil, texte, detail)
end

function Outils.butin_voleur(o)
    local f = REGLAGES.butin_facteur_min + math.random() * (REGLAGES.butin_facteur_max - REGLAGES.butin_facteur_min)
    return math.floor(math.min(REGLAGES.butin_max, math.max(REGLAGES.butin_min, o.prix * f)) / 10 + 0.5) * 10
end

-- Le chef du gang ne vient pas seul : des passants du coin, un a la fois. S'il n'y a personne, il vient avec
-- moins de monde ; creer des personnages figeait le jeu.
local function faire_venir_gang(o)
    o.membres = o.membres or {}
    if #o.membres >= REGLAGES.gang_gardes or (o.appels or 0) >= 20 or temps < (o.garde_a or 0) then
        return
    end
    o.garde_a, o.appels = temps + 0.7, (o.appels or 0) + 1
    local h = Arrivee.passant(o)
    if h == nil then
        if o.appels == 20 then
            journal("gang : " .. #o.membres .. " gardes seulement, " .. tostring(o.refus))
        end
        return
    end
    local k = #o.membres + 1
    local a = k * 2 * math.pi / REGLAGES.gang_gardes + 0.5
    if o.van ~= nil then                   -- en demi-cercle, du cote oppose a la camionnette
        a = math.atan2(o.van.x - o.x, o.van.y - o.y) + math.pi + (k - (REGLAGES.gang_gardes + 1) / 2) * 1.1
    end
    local gx, gy, gz, bon = sol_proche(o.x + math.sin(a) * 2.2, o.y + math.cos(a) * 2.2, o.z, 2)
    if not bon then
        gx, gy, gz = o.x + math.sin(a), o.y + math.cos(a), o.z      -- sol inconnu : tout pres du chef
    end
    appel("ENTITY::SET_ENTITY_AS_MISSION_ENTITY", "h,b,b->", h, true, true)
    appel("PED::SET_BLOCKING_OF_NON_TEMPORARY_EVENTS", "h,b->", h, true)
    Npc.clear_tasks(h)
    appel("TASK::TASK_STAND_STILL", "h,i32->", h, -1)
    equipe:track(h)
    appel("ENTITY::SET_ENTITY_COORDS", "h,v3,b,b,b,b,f32->", h, gx, gy, gz + 1, false, false, false, false, 0)
    appel("ENTITY::SET_ENTITY_HEADING", "h,f32->", h, WorldNav.heading_between(gx, gy, px, py))
    table.insert(o.membres, h)
    journal("gang : garde " .. k .. " en place")
end

-- Le chef et ses gardes te regardent : on ne les tourne que s'ils regardent vraiment ailleurs
function Outils.face_a_toi(o)
    o.caps = o.caps or {}
    local groupe = { o.ped }
    for _, h in ipairs(o.membres or {}) do
        groupe[#groupe + 1] = h
    end
    for _, h in ipairs(groupe) do
        local x, y = appel("ENTITY::GET_ENTITY_COORDS", "h,b->v3", h, false)
        if existe(h) and not est_mort(h) and type(x) == "number" then
            local cap = math.atan2(px - x, py - y)
            local avant = o.caps[h]
            if avant == nil or math.cos(cap - avant) < 0.85 then       -- plus de 30 degres
                o.caps[h] = cap
                appel("ENTITY::SET_ENTITY_HEADING", "h,f32->", h, WorldNav.heading_between(x, y, px, py))
            end
        end
    end
end

-- Le client et ceux qui l'accompagnent sortent leurs armes
local function attaquer(o)
    o.hostile = true
    local groupe = { o.ped }
    for _, h in ipairs(o.membres or {}) do
        groupe[#groupe + 1] = h
    end
    for _, h in ipairs(groupe) do
        if not est_mort(h) then
            appel("PED::SET_BLOCKING_OF_NON_TEMPORARY_EVENTS", "h,b->", h, false)
            Npc.give_loadout(h, Npc.LOADOUTS.POLICE_OFFICER)
            Npc.set_combat_target(h, moi)
        end
    end
end

local function un_membre_mort(o)
    for _, h in ipairs(o.membres or {}) do
        if existe(h) and est_mort(h) then
            return true
        end
    end
    return false
end

local function conclure(o)
    oter_prompt(o)
    if o.genre == "voleur" then
        o.etape = "combat"
        o.fin = temps + 300
        attaquer(o)
        Voix.dire(o.ped, Voix.fache)
        dire(o.nom, o.gang and "On paie pas les types comme toi. Descendez-le !" or "T'aurais pas dû venir seul. Donne tout !")
        return
    end
    Outils.retirer_stock(o)
    if o.genre == "indic" then
        compter("indics")
        compter("perdues", o.qte)
        etoiles(REGLAGES.etoiles_police)
        Voix.dire(o.ped, Voix.moqueur, Voix.fache)
        finir_livraison(o.nom, "Merci pour les preuves. Bouge plus, police !", "C'était un indic, marchandise perdue")
        return
    end
    local vu = o.vu or police_proche(REGLAGES.distance_police)
    local range = encaisser(o.prix)
    sauve.ventes = sauve.ventes + 1
    sauve.gains = sauve.gains + o.prix
    compter("vendues", o.qte)
    sauve.stats.meilleure = math.max(sauve.stats.meilleure, o.prix)
    if o.gang then
        compter("gangs")
    end
    local bonus = ajouter_points(o.qte)
    if vu then
        etoiles(REGLAGES.etoiles_police)
        Voix.dire(o.ped, Voix.surpris, Voix.fache)
        finir_livraison(o.nom, "Merde, un flic nous a vus !", "+" .. argent(o.prix) .. range .. (bonus ~= "" and "   " .. bonus or ""))
    else
        Voix.dire(o.ped, Voix.content)
        finir_livraison(o.nom, "Nickel. Je te rappelle.", "+" .. argent(o.prix) .. range .. (bonus ~= "" and "   " .. bonus or ""))
    end
end

-- Le gang voit un des siens mourir : tout le monde tire
function Outils.gang_trahi(o)
    if not o.gang or o.membres == nil or not un_membre_mort(o) then
        return false
    end
    oter_prompt(o)
    o.etape, o.fin = "combat", temps + 300
    attaquer(o)
    dire(o.nom, "T'as signé ton arrêt de mort !", o.genre ~= "voleur" and ajouter_points(-REGLAGES.gang_penalite) or nil)
    return true
end

-- Dix secondes pour dix armes, vingt-cinq pour cinquante
function Outils.duree_chargement(n)
    return 10 + math.max(0, math.min(n, 50) - 10) * 0.375
end

local function commencer_chargement(o)
    local veh = vehicule_coffre(o.x, o.y, o.z, 15, o.van ~= nil and o.van.h or nil)
    if veh == nil then
        dire(o.nom, "Approche ton véhicule, on charge pas ça à la main.")
        o.prompt_apres = temps + 2
        return
    end
    oter_prompt(o)
    bouger_coffre(veh, true)
    o.veh, o.etape, o.charge, o.geste, o.tour, o.regard = veh, "chargement", 0, temps, 0, temps
end

local function pas_chargement(o, d, dt)
    if Outils.gang_trahi(o) then
        return
    elseif d > 150 then
        finir_livraison(o.nom, "Tu te fous de moi ? Laisse tomber.", ajouter_points(-1))
        return
    end
    local vx, vy, vz = nil, nil, nil
    if existe(o.veh) then
        vx, vy, vz = appel("ENTITY::GET_ENTITY_COORDS", "h,b->v3", o.veh, false)
    end
    o.pause = d > 12 or not a_pied or caisse ~= nil or type(vx) ~= "number"
        or (vx - o.x) * (vx - o.x) + (vy - o.y) * (vy - o.y) > 20 * 20
    if temps >= o.regard then
        o.regard = temps + 2
        if not o.vu and police_proche(REGLAGES.distance_police) then
            o.vu = true
            etoiles(REGLAGES.etoiles_police)
            dire(o.nom, "Les flics ! Grouille, finis de charger !")
        end
        if o.pause and not existe(o.veh) then
            o.etape = "attente"            -- plus de vehicule : il en faut un autre
            return
        end
    end
    if o.pause then
        return
    end
    o.charge = math.min(o.qte, o.charge + dt * o.qte / Outils.duree_chargement(o.qte))
    if temps >= o.geste and REGLAGES.echange_anime then
        o.geste, o.tour = temps + 3.4, o.tour + 1
        if o.tour % 2 == 1 then
            remettre(moi, o.ped)
        else
            remettre(o.ped, moi)
        end
    end
    if o.charge >= o.qte then
        conclure(o)
    end
end

local function pas_livraison(appuie, dt)
    local o = livraison
    if o == nil then
        return
    end
    local d = distance(o.x, o.y, o.z)
    if o.etape == "approche" then
        if d < 700 then
            Arrivee.charger(o)
        end
        if temps > o.fin then
            finir_livraison(o.nom, "Trop long. Je suis parti.", ajouter_points(-1))
        elseif d < 170 then
            s_installer(o, function()
                finir_livraison(o.nom, "Trop de monde ici. On laisse tomber.")
            end)
        end
        return
    end
    if d < Arrivee.van and Arrivee.sol(o, d) and Arrivee.garer(o) then
        pas_camionnette(o.van, dt)
    end
    if o.etape == "route" then
        if temps > o.fin then
            finir_livraison(o.nom, "Trop long. Je suis parti.", ajouter_points(-1))
        elseif o.ped ~= nil then
            o.etape = "attente"
            Arrivee.rendre(o)
        elseif d < Arrivee.ped and Arrivee.sol(o, d) and Arrivee.pret(o) and not faire_venir(o) then
            finir_livraison(o.nom, "Y a personne dans ce quartier. On remet ça.")
        end
        return
    end
    if not existe(o.ped) then
        oter_prompt(o)
        if o.etape == "attente" or o.etape == "echange" or o.etape == "chargement" then
            o.ped, o.etape = nil, "route"           -- le jeu l'a enleve : il revient quand tu approches
        else
            finir_livraison(nil, "Le corps a disparu avec l'argent.", nil, true)
        end
        return
    end
    if o.etape ~= "butin" and est_mort(o.ped) then
        if o.genre == "voleur" then
            butin(o, Outils.butin_voleur(o), o.gang and "Leur chef est à terre. Fouille-le." or "Voleur à terre. Fouille-le.",
                Manette.nom("agir") .. " : fouiller")
        elseif o.gang then
            local detail = nil
            if not o.hostile then
                attaquer(o)
                detail = ajouter_points(-REGLAGES.gang_penalite)
            end
            butin(o, o.prix, "Leur chef est mort. Il a l'argent sur lui.", detail)
        else
            butin(o, o.prix, "Client mort. Il a encore l'argent sur lui.", ajouter_points(-4))
        end
    elseif o.etape == "attente" then
        if Outils.gang_trahi(o) then
            return
        elseif o.gang then
            faire_venir_gang(o)
        end
        if temps > o.fin then
            finir_livraison(o.nom, "Trop long. Je suis parti.", ajouter_points(-1))
            return
        end
        if d < 12 and not o.tourne then
            o.tourne = true
            appel("ENTITY::SET_ENTITY_HEADING", "h,f32->", o.ped, WorldNav.heading_between(o.x, o.y, px, py))
        end
        if o.gang and d < 15 and temps >= (o.tour_a or 0) then
            o.tour_a = temps + 1.5
            Outils.face_a_toi(o)
        end
        if d < 30 and temps >= (o.regard or 0) then
            o.regard = temps + 2
            local vu = police_proche(REGLAGES.distance_police)
            if vu and not o.prevenu then
                dire(o.nom, "Y a un flic tout près. Attends qu'il parte.")
            end
            o.prevenu = vu
        end
        if action(o, (o.gros and "Charger " or "Vendre ") .. o.quoi, appuie) then
            if o.genre ~= "voleur" and o.gros then
                commencer_chargement(o)
            elseif o.genre == "voleur" or not REGLAGES.echange_anime then
                conclure(o)
            else
                oter_prompt(o)
                o.etape = "echange"
                lancer_echange(o.ped, function()
                    if o.genre == "indic" then
                        conclure(o)        -- il a la marchandise en main : il se devoile
                        return true
                    end
                    return false
                end, function()
                    conclure(o)
                end)
            end
        end
    elseif o.etape == "chargement" then
        pas_chargement(o, d, dt)
    elseif o.etape == "echange" then
        if echange == nil then
            o.etape = "attente"            -- interrompu : on peut recommencer
        end
    elseif o.etape == "combat" then
        if d > 150 or temps > o.fin then
            finir_livraison(nil, o.gang and "Gang semé. Tu gardes ta marchandise." or "Voleur semé. Tu gardes ta marchandise.")
        end
    elseif o.etape == "butin" then
        if d > 150 or temps > o.fin then
            finir_livraison(nil, "Tu as laissé l'argent derrière toi.")
        elseif action(o, "Fouiller", appuie) then
            local detail = "+" .. argent(o.butin) .. encaisser(o.butin)
            compter("pris", o.butin)
            if o.genre == "voleur" then
                compter("voleurs")
                local bonus = ajouter_points(1)
                detail = detail .. (bonus ~= "" and "   " .. bonus or "")
            end
            finir_livraison(nil, "Poches vidées.", detail)
        end
    end
end

-- ---- Le sac ---------------------------------------------------------------------------------
-- Le vrai sac du jeu (Stash Bag), celui que Jason et Lucia portent en bandouliere, avec dedans la caisse
-- du magasin en billets marques : le jeu retire un sac vide, et seul son contenu a une valeur.
-- Un script VISE ne peut pas ajouter un objet d'inventaire lui-meme : on le demande au plugin de
-- ViceHustling, qui lit ces lignes dans vise.log (drug-inv.asi, par sylvester, CC BY-NC 4.0).
-- Codes et prix des objets : shyncf-source/gta6-runtime-hashes, pour la version 1.0.2.1.
local SAC = 0x8C703474                      -- CONTAINER_CARRIABLE_REPACKED_BAG_001 (le jeu refuse LOOT_BAG)
local BILLETS = 0x38AA25DF                  -- COMMODITY_CASH_STACK_001, prix de base 10 000 $
local BILLETS_GRAND = 0x20B875FC            -- COMMODITY_CASH_STACK_002, prix de base 20 000 $
local ESSAIS = { 0, 3, 1, 4, 2, 5 }         -- les facons d'ajouter que connait le plugin
local demande = nil                         -- l'objet demande : code, avant, n, suivant, ensuite

-- Combien le personnage porte de cet objet, ou nil si le jeu ne repond pas
Outils.file = {}

local function porte(code)
    local inventaire = appel("INVENTORY::_INVENTORY_GET_INVENTORY_ID_FROM_PED", "h->i32", moi)
    if type(inventaire) ~= "number" or inventaire == 0 or inventaire == -1 then
        return nil
    end
    local n = appel("INVENTORY::_INVENTORY_GET_ITEM_QUANTITY_WITH_ITEMID", "i32,u32,b->i32", inventaire, code, false)
    if type(n) ~= "number" or n < 0 or n > 1000000 then
        return nil
    end
    return n
end

local function demander(code, ensuite)
    if demande ~= nil then                 -- une chose a la fois : la suivante attend son tour
        table.insert(Outils.file, { code, ensuite })
        return
    end
    local n = porte(code)
    if n == nil then
        journal("sac : inventaire illisible")
        return
    end
    demande = { code = code, avant = n, n = 0, suivant = temps, ensuite = ensuite }
end

local function remplir_sac(b)
    demander(MAGASINS[b.magasin].grand and BILLETS_GRAND or BILLETS, function()
        b.billets = true
        journal("sac : billets marqués dedans")
    end)
end

-- Un seul sac : si tu en portes deja un, les billets vont dedans.
local function prendre_sac(b)
    if not REGLAGES.braquage_sac then
        return
    end
    local n = porte(SAC)
    if n ~= nil and n > 0 then
        journal("sac : déjà un sac sur toi")
        remplir_sac(b)
    else
        demander(SAC, function()
            journal("sac : sur ton épaule")
            remplir_sac(b)
        end)
    end
end

local function pas_sac()
    local d = demande
    if mort_depuis ~= nil then
        demande, Outils.file = nil, {}
        return
    end
    if d == nil and #Outils.file > 0 then
        local p = table.remove(Outils.file, 1)
        demander(p[1], p[2])
        return
    end
    if d == nil or temps < d.suivant then
        return
    end
    if braquage == nil then
        demande = nil
        return
    end
    local n = porte(d.code)
    if n ~= nil and n > d.avant then
        demande = nil
        d.ensuite()
        return
    end
    d.n = d.n + 1
    if d.n > #ESSAIS then
        demande = nil
        journal(string.format("sac : le jeu a refusé l'objet %08x", d.code))
        return
    end
    d.suivant = temps + 1.2
    local qui = ""
    for i = 1, 16 do
        qui = qui .. string.format("%02x", string.byte(moi, i))
    end
    vise.log(string.format("drug_dealer: INV A %08x 1 %s %d", d.code, qui, ESSAIS[d.n]))
end

-- ---- Braquage des Ammu-Nation ---------------------------------------------------------------
function Outils.distance_magasin(m)
    local d = distance(m[1], m[2], m[3])
    if m[4] ~= nil then
        d = math.min(d, distance(m[4], m[5], m[6]))
    end
    return d
end

function Outils.repos(i)
    return math.max(0, (sauve.braques["m" .. i] or 0) - sauve.horloge)
end

-- Le magasin le plus proche et sa distance ; pret = seulement ceux qu'on peut braquer
local function magasin_proche(pret)
    local meilleur, dm = nil, 1e9
    for i = 1, #MAGASINS do
        local d = Outils.distance_magasin(MAGASINS[i])
        if d < dm and not (pret and Outils.repos(i) > 0) then
            meilleur, dm = i, d
        end
    end
    return meilleur, dm
end

-- Dans le magasin : tout pres d'un point connu, ou un peu plus loin mais dans un interieur
local function dans_magasin(m)
    local d = Outils.distance_magasin(m)
    if d < 7 then
        return true
    end
    local interieur = appel("INTERIOR::GET_INTERIOR_FROM_ENTITY", "h->i32", moi)
    return d < 18 and type(interieur) == "number" and interieur ~= 0
end

local function braquer(i)
    local m = MAGASINS[i]
    if caisse ~= nil then
        dire(nil, "Range d'abord ta caisse dans un coffre.")
        return
    end
    if not a_pied or not dans_magasin(m) then
        dire(nil, "Entre à pied dans le magasin pour le braquer.")
        return
    end
    local q = m.grand and REGLAGES.braquage_grand or REGLAGES.braquage_petit
    local prevu = math.min(math.random(q[1], q[2]), capacite() - stock_total())
    if prevu <= 0 then
        dire(nil, "Stock plein. Vends des armes, ou dépose-les dans une planque.")
        return
    end
    offre = nil
    braquage = { magasin = i, etape = "sac", prevu = prevu, n = 0, sac = {}, debut = temps, alerte = 0, vides = {} }
    -- des maintenant : recharger le script ou mourir ne remet pas le magasin a neuf
    sauve.braques["m" .. i] = sauve.horloge + REGLAGES.braquage_repos
    prendre_sac(braquage)
    Dos.mettre()
    a_enregistrer()
    journal(string.format("braquage de %s a %.1f %.1f %.1f", m.nom, px, py, pz))
end

function Outils.arme_au_hasard()
    local somme = 0
    for i = 1, #ARMES do
        somme = somme + ARMES[i].part
    end
    local de = math.random() * somme
    for i = 1, #ARMES do
        de = de - ARMES[i].part
        if de < 0 then
            return ARMES[i]
        end
    end
    return ARMES[1]
end

local function alerte(b, n, texte)
    if b.alerte < n then
        b.alerte = n
        b.alarme_a = b.alarme_a or temps
        etoiles(REGLAGES.braquage_etoiles + n - 1)
        dire("Radio de police", texte or n == 1 and "Alarme dans une armurerie, envoyez une patrouille."
            or "Le suspect est encore sur place. On envoie des renforts.")
    end
end

function Outils.detail_sac(sac)
    local t = {}
    for i = 1, #ARMES do
        local n = sac[ARMES[i].id]
        if n ~= nil then
            t[#t + 1] = n .. " x " .. ARMES[i].nom
        end
    end
    return table.concat(t, ", ")
end

-- ---- Dans le magasin : le vendeur et les vitrines -------------------------------------------------
-- Les animations sont celles des braquages du jeu. "arme" = une main tient l'arme, l'autre remplit le sac.
local Vol = { apres = 0, regard = 0, depuis = nil, joueur = 0,
    arme = vise.joaat("gameplay@interaction_prop@pickup@sml_item_robbery@partial@stand@shortarm@aim_2hr@lh@duffle@mid"),
    libre = vise.joaat("gameplay@interaction_prop@pickup@sml_item_robbery@partial@stand@unarmed@rw@rh@duffle@mid"),
    bouton = vise.joaat("gameplay@interaction_prop@ambient@button_press_clerk_shutter@indirect"),
    mains = vise.joaat("gameplay@locomotion@male_type@arrest@handsup@unarmed@normal"),
    prendre = vise.joaat("front_0"), base = vise.joaat("base"), boucle = vise.joaat("loop"),
    -- les meubles des Ammu-Nation, releves dans le jeu ; verre = ceux que le jeu sait casser
    verre = {
        "prop_am_counter_gun_display_01a", "prop_am_counter_gun_display_01c", "prop_am_counter_gun_display_01d",
        "prop_am_counter_gun_display_02a", "prop_am_counter_gun_display_03a", "prop_am_counter_retail_06a",
        "prop_am_counter_retail_07a", "prop_am_counter_retail_08a", "prop_am_counter_retail_08b",
        "prop_am_counter_retail_10a", "prop_am_counter_retail_12a", "prop_am_counter_retail_12b",
        "prop_am_counter_retail_18a", "prop_am_counter_retail_18b", "prop_am_counter_retail_18c",
        "prop_am_counter_retail_18d", "prop_am_counter_retail_19a", "prop_am_display_gun_acc_03a",
        "prop_am_display_gun_acc_05a", "mint_gun_vault_02a", "prop_am_ld_gunlocker_01a" },
    autres = {
        "mint_gun_vault_01a", "mint_gun_vault_02b", "mint_gun_vault_03a", "mint_gun_vault_04a", "mint_gun_vault_07a",
        "mint_gun_counter_ammo_01a", "mint_gun_counter_ammo_01b", "mint_gun_counter_ammo_02a", "mint_counter_retail_13a",
        "mint_counter_retail_16a", "mint_gun_display_01a", "mint_gun_drawer_01a", "mint_display_gun_acc_01a",
        "mint_display_gun_acc_02a", "mint_display_gun_acc_02b", "mint_display_gun_acc_15a", "mint_display_gun_acc_20a",
        "prop_am_display_gun_rack_01a", "prop_am_gun_rack_05a", "prop_am_gun_rack_10a", "prop_am_gun_rack_11a",
        "prop_am_gunstore_wall_mixed_01a", "prop_am_gunstore_wall_mixed_02a", "prop_am_gunstore_wall_mixed_03a",
        "prop_am_gunstore_wall_mixed_04a", "prop_am_gunstore_wall_mixed_05a", "prop_am_gunstore_wall_mixed_06a",
        "prop_am_gunstore_wall_parts_01a", "prop_am_guncase_01a", "prop_am_guncase_02a", "prop_am_guncase_03a",
        "prop_am_guncase_04a", "prop_am_guncase_05a", "prop_am_guncase_06a", "prop_am_guncase_07a", "prop_am_gun_boxed_02a",
        "prop_am_gun_boxed_02b", "prop_am_gun_boxed_04a", "prop_am_weapon_bracket_01a", "prop_am_weapon_bracket_02a",
        "prop_am_weapon_bracket_02b", "prop_am_ammo_boxes_01a", "prop_am_ammo_crate_01a", "prop_am_ammo_crate_02a" } }

-- Un bruit du magasin : il ne depend pas du volume du telephone
function Vol.bruit(nom)
    if type(vise.audio) == "table" then
        pcall(vise.audio.play, "vente_armes/" .. nom .. ".wav")
    end
end

function Vol.modeles()
    if Vol.meubles == nil then
        Vol.meubles = {}
        for k, liste in ipairs({ Vol.verre, Vol.autres }) do
            for _, nom in ipairs(liste) do
                local h = vise.mm3_64(nom)
                if appel("STREAMING::IS_MODEL_VALID", "u64->b", h) == true then
                    table.insert(Vol.meubles, { h = h, nom = nom, verre = k == 1 })
                end
            end
        end
    end
    return Vol.meubles
end

function Vol.personne(h)
    return vise.native.handle_valid(h) and h ~= moi and existe(h) and not est_mort(h)
        and appel("ENTITY::IS_ENTITY_A_PED", "h->b", h) == true and appel("PED::IS_PED_HUMAN", "h->b", h) == true and appel("PED::_IS_PED_A_COP", "h->b", h) ~= true
end

-- La personne que tu tiens en joue avec une arme a feu, ou nil
function Vol.cible()
    if appel("PLAYER::IS_PLAYER_FREE_AIMING", "i32->b", Vol.joueur) ~= true
        or appel("WEAPON::IS_PED_ARMED", "h,i32->b", moi, 4) ~= true then
        return nil
    end
    local h, comment = Vol.vise()
    if not Vol.note_visee or (h ~= nil and Vol.note_visee ~= comment) then
        Vol.note_visee = comment
        journal("visée : " .. comment)
    end
    return h
end

-- Un rayon depuis toi jusqu'a ce point : touche quelque chose ? et quoi (ou nil)
function Vol.rayon(x, y, z, haut)
    return Arrivee.rayon(px, py, pz + haut, x, y, z)
end

function Vol.vise()
    local sortie = buffer.create(16)
    if appel("PLAYER::GET_ENTITY_PLAYER_IS_FREE_AIMING_AT", "i32,buf->b", Vol.joueur, sortie) == true then
        local h = buffer.readstring(sortie, 0, 16)
        if Vol.personne(h) then
            return h, "le viseur du jeu voit quelqu'un"
        end
    end
    -- un comptoir peut gener le viseur : sinon, celui qui est juste devant toi
    local fx, fy = appel("ENTITY::GET_ENTITY_FORWARD_VECTOR", "h->v3", moi)
    if type(fx) ~= "number" then
        return nil, "pas de direction"
    end
    sortie = buffer.create(16)
    if appel("PED::GET_CLOSEST_PED", "v3,f32,b,b,buf,b,b,b,b->b", px + fx * 3, py + fy * 3, pz, 2.6, true, true, sortie,
        false, true, true, true) == true then
        local h = buffer.readstring(sortie, 0, 16)
        if Vol.personne(h) then
            local x, y = appel("ENTITY::GET_ENTITY_COORDS", "h,b->v3", h, false)
            if type(x) == "number" then
                local dx, dy = x - px, y - py
                if dx * fx + dy * fy > 0.93 * math.sqrt(dx * dx + dy * dy) then
                    return h, "quelqu'un juste devant toi"
                end
            end
        end
    end
    -- dernier recours : un rayon droit devant, qui s'arrete sur la premiere personne
    local touche_, qui = Vol.rayon(px + fx * 9, py + fy * 9, pz + 0.35, 0.35)
    if touche_ and Vol.personne(qui) then
        return qui, "un rayon touche quelqu'un"
    end
    return nil, "personne trouvé"
end

-- Combien de points de ses bras sont au-dessus des epaules
function Vol.bras_leves(h)
    local x, y, z = appel("ENTITY::GET_ENTITY_COORDS", "h,b->v3", h, false)
    local n, vides = 0, 0
    if type(x) ~= "number" then
        return 0
    end
    for i = 0, 399 do
        local a, b, c = appel("ENTITY::GET_WORLD_POSITION_OF_ENTITY_BONE", "h,i32->v3", h, i)
        if type(a) ~= "number" or (a == 0 and b == 0 and c == 0) then
            vides = vides + 1
            if vides >= 8 then
                break
            end
        else
            vides = 0
            if c - z > 0.5 and (a - x) * (a - x) + (b - y) * (b - y) > 0.04 then
                n = n + 1
            end
        end
    end
    return n
end

function Vol.menacer(b, h)
    b.vendeur, b.vise, b.bouton, b.leve_a = h, temps, nil, temps
    Voix.dire(h, Voix.peur)
    appel("PED::SET_BLOCKING_OF_NON_TEMPORARY_EVENTS", "h,b->", h, true)
    appel("TASK::TASK_HANDS_UP", "h,i32,h,i32,i32->", h, -1, moi, -1, 0)
end

-- Il a appuye, il est mort ou il s'est sauve : plus personne a surveiller
function Vol.perdre(b, texte)
    b.vendeur, b.perdu = nil, true
    journal("vendeur : " .. texte)
    alerte(b, 1, texte)
end

function Vol.vendeur(b)
    if temps < Vol.regard then
        return
    end
    Vol.regard = temps + 0.2
    local h = b.vendeur
    if h == nil then
        local c = b.alerte == 0 and not b.perdu and Vol.cible() or nil
        if c then
            Vol.menacer(b, c)
            journal("vendeur : mains en l'air")
            dire("Vendeur", "Ok, ok ! Tire pas ! Prends ce que tu veux.", "Garde-le à l'œil")
        end
        return
    end
    if not existe(h) then
        Vol.perdre(b, "Un vendeur s'est enfui. Braquage dans une armurerie.")
        return
    elseif est_mort(h) then
        Vol.perdre(b, "Coups de feu dans une armurerie, envoyez une patrouille.")
        return
    end
    local x, y, z = appel("ENTITY::GET_ENTITY_COORDS", "h,b->v3", h, false)
    if type(x) == "number" and distance(x, y, z) > 30 then
        Vol.perdre(b, "Un vendeur s'est enfui. Braquage dans une armurerie.")
        return
    end
    if b.alerte > 0 and not b.bouton then
        return
    end
    if Vol.cible() == h then
        if b.bouton then                   -- juste a temps : il releve les mains
            appel("TASK::STOP_ANIM_TASK", "h,u32,u32,f32->", h, Vol.bouton, Vol.base, -4)
            Vol.menacer(b, h)
            dire("Vendeur", "Non, non, je touche à rien !")
        end
        b.vise = temps
    end
    if b.bouton then
        if temps - b.bouton > 1.6 then
            b.bouton = nil
            appel("TASK::TASK_COWER", "h,i32,h,i32->", h, -1, moi, 0)
            journal("vendeur : il a appuyé sur l'alarme")
            alerte(b, 1, "Alarme déclenchée par un vendeur. Patrouille en route.")
        end
    elseif temps - b.vise > REGLAGES.braquage_peur then
        b.bouton = temps
        appel("TASK::STOP_ANIM_TASK", "h,u32,u32,f32->", h, Vol.mains, Vol.boucle, -4)
        appel("TASK::CLEAR_PED_TASKS", "h,b->", h, false)
        jouer_geste(h, Vol.bouton, Vol.base, false, 1)
    elseif b.leve_a and temps - b.leve_a > 2.5 then
        b.leve_a = nil
        local n = Vol.bras_leves(h)
        if n < 4 then                      -- l'ordre du jeu n'a rien fait : on joue l'animation nous-memes
            jouer_geste(h, Vol.mains, Vol.boucle, true, 1)
        end
        journal("vendeur : bras levés " .. n .. (n < 4 and ", animation de secours" or ""))
    end
end

-- Sans braquage en cours : viser quelqu'un dans un Ammu-Nation le commence
function Vol.guetter()
    if temps < Vol.regard then
        return
    end
    Vol.regard = temps + 0.15
    if not a_pied or menu.ouvert or livraison ~= nil or caisse ~= nil or mort_depuis ~= nil or temps < Vol.apres then
        Vol.depuis = nil
        return
    end
    local i, d = magasin_proche(false)
    local h = i ~= nil and d < 18 and dans_magasin(MAGASINS[i]) and Vol.cible() or nil
    if not h then
        Vol.depuis = nil
        return
    end
    Vol.depuis = Vol.depuis or temps
    if temps - Vol.depuis < 0.6 then
        return
    end
    Vol.depuis = nil
    if Outils.repos(i) > 0 then
        Vol.apres = temps + 30
        dire(nil, "Ce magasin vient d'être braqué.", "Encore " .. math.ceil(Outils.repos(i) / 60) .. " min")
        return
    end
    braquer(i)
    if braquage == nil then
        Vol.apres = temps + 30             -- stock plein : deja dit
        return
    end
    Vol.menacer(braquage, h)
    journal("vendeur : menacé, mains en l'air")
    dire("Vendeur", "Ok, ok ! Tire pas ! Prends ce que tu veux.", Manette.nom("agir") .. " devant les vitrines. Garde-le à l'œil")
end

-- Un endroit deja vide ? Les meubles se comptent un par un, le reste par pas de 1,6 m.
function Vol.deja(b, x, y, meuble)
    for _, v in ipairs(b.vides) do
        local vx, vy, r = v.x, v.y, 0.5
        if not meuble then
            vx, vy, r = v.px, v.py, 1.6
        end
        if (vx - x) * (vx - x) + (vy - y) * (vy - y) < r * r then
            return true
        end
    end
    return false
end

-- Ce que tu peux vider devant toi : un meuble d'armurerie, sinon un rayon ou un comptoir
function Vol.lieu(b)
    local fx, fy = appel("ENTITY::GET_ENTITY_FORWARD_VECTOR", "h->v3", moi)
    if type(fx) ~= "number" then
        return nil
    end
    local ax, ay = px + fx * 0.7, py + fy * 0.7
    local choix, dmin = nil, 9
    for _, m in ipairs(Vol.modeles()) do
        local h = appel("OBJECT::GET_CLOSEST_OBJECT_OF_TYPE", "v3,f32,u64,b,b,b->h", ax, ay, pz, 1.5, m.h, false, false, false)
        if vise.native.handle_valid(h) and existe(h) then
            b.vu = true
            local x, y, z = appel("ENTITY::GET_ENTITY_COORDS", "h,b->v3", h, false)
            if type(x) == "number" and not Vol.deja(b, x, y, true) then
                local d = math.sqrt((x - ax) * (x - ax) + (y - ay) * (y - ay))
                if d < dmin then
                    choix, dmin = { x = x, y = y, z = z, h = h, verre = m.verre, nom = m.nom }, d
                end
            end
        end
    end
    if choix ~= nil then
        return choix
    end
    local touche_, h = Vol.rayon(px + fx * 1.2, py + fy * 1.2, pz - 0.1, 0.1)
    if touche_ and not (h ~= nil and appel("ENTITY::IS_ENTITY_A_PED", "h->b", h) == true) then
        b.vu = true
        if not Vol.deja(b, px, py, false) then
            return { x = ax, y = ay, z = pz, nom = "rayon" }
        end
        return nil
    end
    -- rien de rien depuis un moment : le jeu ne nous dit pas ou sont les meubles, on fouille partout
    if not b.vu and temps - b.debut > 10 and not Vol.deja(b, px, py, false) then
        return { x = ax, y = ay, z = pz, nom = "au jugé" }
    end
    return nil
end

function Vol.fouiller(b)
    local l = b.lieu
    b.lieu = nil
    local arme = appel("WEAPON::IS_PED_ARMED", "h,i32->b", moi, 4) == true
    local dossier, vitesse = arme and Vol.arme or Vol.libre, arme and 1 or 1.35
    local reste = b.prevu - b.n
    local n = math.min(reste, math.random(3, 6))
    if reste - n <= 2 then
        n = reste
    end
    if l.h ~= nil then
        appel("ENTITY::SET_ENTITY_HEADING", "h,f32->", moi, WorldNav.heading_between(px, py, l.x, l.y))
    end
    local prete = appel("STREAMING::HAS_ANIM_DICT_LOADED", "u32->b", dossier) == true
    if prete then
        jouer_geste(moi, dossier, Vol.prendre, false, vitesse)
    end
    local fx, fy = appel("ENTITY::GET_ENTITY_FORWARD_VECTOR", "h->v3", moi)
    l.fx, l.fy = fx or 0, fy or 1
    table.insert(b.vides, { x = l.x, y = l.y, px = px, py = py })
    b.fouille = { debut = temps, duree = arme and 3 or 3.4, x = px, y = py, n = n, pris = 0, sac = {}, dossier = dossier, lieu = l, prete = prete }
end

function Vol.finir_fouille(b)
    local f = b.fouille
    b.fouille = nil
    if f ~= nil and f.prete then
        appel("TASK::STOP_ANIM_TASK", "h,u32,u32,f32->", moi, f.dossier, Vol.prendre, -4)
    end
end

function Vol.pas_fouille(b)
    local f = b.fouille
    local fait = (temps - f.debut) / f.duree
    if not a_pied or mort_depuis ~= nil or arrete_depuis ~= nil or (px - f.x) * (px - f.x) + (py - f.y) * (py - f.y) > 2.25 then
        Vol.finir_fouille(b)               -- tu t'en vas : tu gardes ce qui est deja dans le sac
        return
    end
    if not f.casse and fait > 0.15 then
        f.casse = true
        local l = f.lieu
        if l.verre and existe(l.h) then
            appel("PHYSICS::BREAK_ENTITY_GLASS", "h,v3,f32,v3,f32,i32,b->", l.h,
                px + l.fx * 0.7, py + l.fy * 0.7, pz - 0.15, 0.8, l.fx * 0.6, l.fy * 0.6, -0.8, 100, 0, false)
        end
        Vol.bruit(l.verre and "verre" or "fouille")
        if b.dit ~= l.nom then
            b.dit = l.nom
            journal("fouille : " .. l.nom .. ", animation " .. (not f.prete and "pas chargée"
                or appel("ENTITY::IS_ENTITY_PLAYING_ANIM", "h,u32,u32,i32->b", moi, f.dossier, Vol.prendre, 1) == false and "refusée" or "jouée"))
        end
    end
    local voulu = math.min(f.n, math.floor(f.n * (fait - 0.25) / 0.6 + 0.001))
    while f.pris < voulu do
        f.pris = f.pris + 1
        local arme = Outils.arme_au_hasard()
        b.sac[arme.id] = (b.sac[arme.id] or 0) + 1
        b.n = b.n + 1
        f.sac[arme.id] = (f.sac[arme.id] or 0) + 1
        local t = {}
        for i = 1, #ARMES do
            if f.sac[ARMES[i].id] then
                t[#t + 1] = "+" .. f.sac[ARMES[i].id] .. " " .. ARMES[i].nom
            end
        end
        Vol.gain, Vol.gain_fin = table.concat(t, "   "), temps + 4
    end
    if fait >= 1 then
        Vol.finir_fouille(b)
    end
end

-- Tout rendre au jeu : le vendeur, ton animation et les fichiers demandes
function Vol.liberer(b)
    Vol.finir_fouille(b)
    b.lieu = nil
    local h = b.vendeur
    b.vendeur = nil
    if h ~= nil and existe(h) and not est_mort(h) then
        appel("TASK::STOP_ANIM_TASK", "h,u32,u32,f32->", h, Vol.mains, Vol.boucle, -4)
        appel("TASK::CLEAR_PED_TASKS", "h,b->", h, false)
        appel("PED::SET_BLOCKING_OF_NON_TEMPORARY_EVENTS", "h,b->", h, false)
    end
    if b.charge then
        b.charge = false
        for _, d in ipairs({ Vol.arme, Vol.libre, Vol.bouton, Vol.mains }) do
            appel("STREAMING::REMOVE_ANIM_DICT", "u32->", d)
        end
    end
end

local function pas_braquage(appuie)
    local b = braquage
    if b == nil then
        Vol.guetter()
        return
    end
    local m = MAGASINS[b.magasin]
    local duree = temps - b.debut
    if b.etape == "sac" then
        if not b.charge then
            b.charge = true
            for _, d in ipairs({ Vol.arme, Vol.libre, Vol.bouton, Vol.mains }) do
                appel("STREAMING::REQUEST_ANIM_DICT", "u32->", d)
            end
        end
        Vol.vendeur(b)
        if duree >= (b.vendeur ~= nil and REGLAGES.braquage_alarme_vise or REGLAGES.braquage_alarme) then
            alerte(b, 1)
        end
        if b.alarme_a ~= nil and temps - b.alarme_a >= REGLAGES.braquage_renforts then
            alerte(b, 2)
        end
        if Outils.distance_magasin(m) > 28 then
            Vol.liberer(b)
            if b.n == 0 and not b.billets then
                braquage = nil
                dire(nil, "Tu pars les mains vides.")
                return
            end
            alerte(b, 1)
            b.etape, b.depart, b.calme = "fuite", temps, nil
        elseif b.fouille ~= nil then
            Vol.pas_fouille(b)
        elseif b.n < b.prevu and a_pied and mort_depuis == nil then
            if temps >= (b.cherche or 0) then
                b.cherche = temps + 0.25
                b.lieu = dans_magasin(m) and Vol.lieu(b) or nil
            end
            if appuie and b.lieu ~= nil then
                Vol.fouiller(b)
            end
        else
            b.lieu = nil
        end
        return
    end
    -- La fuite : le butin est a toi quand tu n'as plus d'etoile depuis 3 secondes
    if (appel("PLAYER::GET_PLAYER_WANTED_LEVEL", "h->i32", moi) or 1) > 0 or mort_depuis ~= nil or arrete_depuis ~= nil then
        b.calme = nil
    else
        b.calme = b.calme or temps
        if temps - b.depart > 10 and temps - b.calme > 3 then
            for id, n in pairs(b.sac) do
                sauve.stock[id] = sauve.stock[id] + n
            end
            vide_dit = false
            braquage = nil
            attendre()
            journal("butin : " .. Outils.detail_sac(b.sac))
            if b.n > 0 then
                sauve.dernier = { nom = MAGASINS[b.magasin].nom, sac = b.sac }
            end
            compter("braquages")
            compter("volees", b.n)
            local bonus = b.n > 0 and ajouter_points(REGLAGES.braquage_points) or ""
            dire(nil, "Plus personne derrière. Butin à l'abri.", (b.n > 0 and "+" .. b.n .. " armes" or "Aucune arme") .. (bonus ~= "" and "   " .. bonus or "")
                .. (b.billets and "   Billets marqués : receleur" or ""))
        end
    end
end

-- Tue ou arrete pendant une livraison ou un braquage : la marchandise est perdue.
local function pas_malheur()
    if est_mort(moi) then
        mort_depuis = mort_depuis or temps
    else
        mort_depuis = nil
    end
    if appel("PLAYER::IS_PLAYER_BEING_ARRESTED", "h,b->b", moi, true) == true then
        if arrete_depuis == nil then
            journal("arrestation : début")
        end
        arrete_depuis = arrete_depuis or temps
    else
        if arrete_depuis ~= nil then
            journal(string.format("arrestation : fin après %.1f s", temps - arrete_depuis))
        end
        arrete_depuis = nil
    end
    local mort = mort_depuis ~= nil and temps - mort_depuis > 2
    local arrete = arrete_depuis ~= nil and temps - arrete_depuis > 2
    local avant = stock_total()
    if caisse ~= nil and caisse.etape ~= "fermer" and (mort or arrete) then
        perdre_caisse()
        dire(nil, arrete and "La police a saisi ta caisse d'armes." or "Ta caisse d'armes est perdue.")
    end
    if braquage ~= nil and (mort or arrete) then
        compter("perdues", braquage.n)
        a_enregistrer()
        Vol.liberer(braquage)
        braquage = nil
        attendre()
        dire(nil, arrete and "La police a repris les armes volées." or "Les armes volées sont perdues.")
    end
    if livraison ~= nil and (mort or arrete) then
        local vole = livraison.etape == "combat"
        if livraison.etape ~= "butin" then
            compter("perdues", livraison.qte)
            Outils.retirer_stock(livraison)
        end
        finir_livraison(nil, vole and mort and (livraison.nom .. " t'a volé la marchandise.")
            or (arrete and "La police a saisi la marchandise." or "Tu as perdu la marchandise de la livraison."))
    end
    if mort_depuis == nil and arrete_depuis == nil then
        Outils.malheur_compte = nil
    elseif (mort or arrete) and not Outils.malheur_compte then
        Outils.malheur_compte = true            -- une seule fois par arrestation ou par mort
        if arrete and sauve.telephone and REGLAGES.telephone_a_acheter then
            sauve.telephone, menu.ouvert, offre = false, false, nil
            a_enregistrer()
            journal("arrestation : téléphone saisi")
            Outils.boutique.saisi_a = temps + 7     -- apres le message des armes
        end
        if REGLAGES.pertes then
            Planque.perdre(avant, arrete)
        end
    end
end

-- ---- Fournisseur ----------------------------------------------------------------------------
local function fermer_menu()
    menu.ouvert = false
end

local function renvoyer(texte, qui, detail)
    if contact ~= nil then
        ranger_camionnette(contact.van)
        ranger(contact)
        contact = nil
    end
    if menu.page == "achat" then
        menu.page, menu.choix = "accueil", 1
        fermer_menu()
    end
    if texte ~= nil then
        dire(qui or FOURNISSEUR.nom, texte, detail)
    end
end

local function appeler_fournisseur()
    if contact ~= nil then
        return
    end
    local reste, heures = reserve()
    if reste == 0 then
        dire(FOURNISSEUR.nom, "J'ai plus rien en stock. Rappelle dans " .. heures .. " h.")
        return
    end
    local lieu = choisir_repaire()
    contact = { x = lieu[1], y = lieu[2], z = lieu[3], lieu = lieu, nom = FOURNISSEUR.nom, modele = FOURNISSEUR.modele,
        etape = "approche", essais = 0, suivant = 0, fin = temps + REGLAGES.livraison_duree }
    marquer(contact)
    dire(FOURNISSEUR.nom, "J'ai du bon matos. Rejoins-moi ici : " .. lieu.nom .. ".", math.floor(distance(lieu[1], lieu[2], lieu[3])) .. " m")
end

local function pas_fournisseur(appuie, dt)
    local o = contact
    if o == nil then
        return
    end
    local d = distance(o.x, o.y, o.z)
    if o.etape == "approche" then
        if d < 700 then
            Arrivee.charger(o)
        end
        if temps > o.fin then
            renvoyer("Je bouge. Rappelle-moi.")
        elseif d < 170 then
            s_installer(o, function()
                renvoyer("Trop de monde ici. Rappelle-moi, on change d'endroit.")
            end)
        end
        return
    end
    if d < Arrivee.van and Arrivee.sol(o, d) and Arrivee.garer(o) then
        pas_camionnette(o.van, dt)
    end
    if o.etape == "route" then
        if temps > o.fin then
            renvoyer("Je bouge. Rappelle-moi.")
        elseif o.ped ~= nil then
            o.etape = "attente"
            Arrivee.rendre(o)
        elseif d < Arrivee.ped and Arrivee.sol(o, d) and Arrivee.pret(o) and not faire_venir(o) then
            renvoyer("J'ai pas pu venir. Rappelle plus tard.")
        end
        return
    end
    if not existe(o.ped) then
        oter_prompt(o)
        o.ped, o.etape = nil, "route"
        return
    end
    if est_mort(o.ped) then
        renvoyer("T'as tué mon associé ? Fais gaffe à toi.", "Numéro inconnu", ajouter_points(-5))
        return
    end
    if temps > o.fin or (o.vu and d > 120) then
        renvoyer("Je bouge. Rappelle-moi.")
        return
    end
    if d < 12 and not o.vu then
        o.vu = true
        appel("ENTITY::SET_ENTITY_HEADING", "h,f32->", o.ped, WorldNav.heading_between(o.x, o.y, px, py))
    end
    if menu.ouvert and menu.page == "achat" then
        if d > 8 then
            fermer_menu()
        end
    elseif not menu.ouvert and action(o, "Acheter des armes", appuie) then
        oter_prompt(o)
        menu.ouvert, menu.page, menu.choix, menu.msg = true, "achat", 1, ""
    end
end

-- ---- Menu -----------------------------------------------------------------------------------
local function dire_menu(texte)
    menu.msg, menu.msg_fin = texte, temps + 4
end

-- Quantites proposees avec gauche / droite ; 0 = le maximum possible
local QUANTITES = { 1, 5, 10, 25, 0 }

local function acheter(arme)
    local reste, heures = reserve()
    local place = capacite() - stock_total()
    if caisse ~= nil then
        dire_menu("Range d'abord ta caisse.")
        return
    elseif niveau() < arme.niveau then
        dire_menu("Il te faut le niveau " .. NIVEAUX[arme.niveau].nom .. ".")
        return
    elseif reste == 0 then
        dire_menu("Plus rien. Reviens dans " .. heures .. " h.")
        return
    elseif place <= 0 then
        dire_menu("Ton stock est plein.")
        return
    end
    local n = QUANTITES[menu.qte]
    if n == 0 then
        n = math.max(1, math.floor((total() or 0) / arme.achat))
    end
    n = math.min(n, reste, place)
    local en_caisse = REGLAGES.caisse and n >= REGLAGES.gros
    if en_caisse and contact ~= nil
        and vehicule_coffre(contact.x, contact.y, contact.z, 50, contact.van ~= nil and contact.van.h or nil) == nil then
        dire_menu("Caisse : viens en véhicule.")
        return
    end
    if not payer(arme.achat * n) then
        dire_menu("Pas assez d'argent.")
        return
    end
    if not en_caisse then
        sauve.stock[arme.id] = sauve.stock[arme.id] + n
    end
    if sauve.fourn.n == 0 then
        sauve.fourn.debut = minute_jeu()
    end
    sauve.fourn.n = sauve.fourn.n + n
    compter("achetees", n)
    compter("depense", arme.achat * n)
    vide_dit = false
    a_enregistrer()
    journal("acheté " .. n .. " x " .. arme.nom .. " pour " .. arme.achat * n)
    Voix.dire(contact ~= nil and contact.ped or nil, Voix.accord)
    dire_menu("Acheté : " .. n .. " x " .. arme.nom .. ".")
    if REGLAGES.echange_anime and echange == nil and contact ~= nil and contact.ped ~= nil then
        lancer_echange(contact.ped)
    end
    if en_caisse then
        prendre_caisse(arme, n)
        fermer_menu()
        dire(FOURNISSEUR.nom, "Prends la caisse, et mets-la vite dans ton coffre.", n .. " x " .. arme.nom)
    end
end

local function lignes_achat()
    local t = {}
    local q = QUANTITES[menu.qte]
    local reste = reserve()
    local libre = math.min(reste, capacite() - stock_total())
    local fonds = q == 0 and total() or 0
    for i = 1, #ARMES do
        local arme = ARMES[i]
        local permis = niveau() >= arme.niveau
        local n = math.max(1, math.min(q == 0 and math.floor((fonds or 0) / arme.achat) or q, libre))
        t[#t + 1] = {
            texte = arme.nom .. (sauve.stock[arme.id] > 0 and " (" .. sauve.stock[arme.id] .. ")" or ""),
            droite = permis and argent(arme.achat * n) or "Niveau " .. arme.niveau,
            gris = not permis or reste == 0,
            faire = function() acheter(arme) end,
        }
    end
    t[#t + 1] = { texte = "Fermer", faire = fermer_menu }
    return t
end

local function lignes_parametres()
    local tel = sauve.tel
    local max = NIVEAUX[#NIVEAUX]
    -- sens = 1 ou -1 ; Entree avance comme la fleche droite. La coque en or est sautee tant qu'elle est fermee.
    local function tourner(nom, liste)
        return function(sens)
            local i, saute = tel[nom], false
            i = (i - 1 + sens) % #liste + 1
            if liste[i].dore and not sauve.dore then
                i, saute = (i - 1 + sens) % #liste + 1, true
            end
            if saute then
                dire_menu("Or : atteins " .. max.nom .. ".")
            end
            tel[nom] = i
            a_enregistrer()
        end
    end
    local t = {
        { texte = "Volume", droite = "< " .. (tel.volume == 0 and "Muet" or tel.volume .. " %") .. " >", regler = function(sens)
            local suite = sens == 1 and { [100] = 50, [50] = 0, [0] = 100 } or { [100] = 0, [0] = 50, [50] = 100 }
            tel.volume = suite[tel.volume] or 100
            a_enregistrer()
            son("sms")
        end },
        { texte = "Couleur", droite = "< " .. Tel.coques[tel.coque].nom .. " >", regler = tourner("coque", Tel.coques) },
        { texte = "Fond", droite = "< " .. Tel.fonds[tel.fond].nom .. " >", regler = tourner("fond", Tel.fonds) },
        { texte = "Placer le sac", faire = function()
            menu.page, menu.choix = "sac", 1
            Dos.mettre()
        end },
        { texte = "Téléphone en or", droite = sauve.dore and "débloqué" or math.min(sauve.points, max.points) .. "/" .. max.points,
            gris = not sauve.dore, faire = function()
                if sauve.dore then
                    tel.coque = #Tel.coques
                    a_enregistrer()
                else
                    dire_menu("Atteins " .. max.nom .. ".")
                end
            end },
        { texte = "Langue", droite = "< " .. Lang.noms[tel.langue] .. " >", regler = function(sens)
            local k = 1
            for n, code in ipairs(Lang.liste) do
                k = code == tel.langue and n or k
            end
            tel.langue = Lang.liste[(k - 1 + sens) % #Lang.liste + 1]
            Lang.choisir()
            a_enregistrer()
        end },
        { texte = "Manette", droite = "< " .. Manette.montrer(tel.manette or REGLAGES.manette_bouton) .. " >", regler = function(sens)
            local actuel, k = tel.manette or REGLAGES.manette_bouton, 1
            for n, b in ipairs(Manette.choix) do
                k = b == actuel and n or k
            end
            tel.manette = Manette.choix[(k - 1 + sens) % #Manette.choix + 1]
            Manette.regler(tel.manette)
            a_enregistrer()
        end },
        { texte = "Retour", faire = function() menu.page, menu.choix = "accueil", 1 end },
    }
    for _, i in ipairs({ 1, 2, 3, #t - 2, #t - 1 }) do
        t[i].faire = function() t[i].regler(1) end
    end
    return t
end

local function lignes_stats()
    local s = sauve.stats
    local gagne = sauve.gains + s.pris
    local minutes = math.floor(sauve.horloge / 60)
    local t = {
        { "Réputation", sauve.points .. "/" .. REGLAGES.points_max },
        { "Ventes", tostring(sauve.ventes) },
        { "Armes vendues", tostring(s.vendues) },
        { "Gains", argent(sauve.gains) },
        { "Meilleure vente", argent(s.meilleure) },
        { "Ventes aux gangs", tostring(s.gangs) },
        { "Armes achetées", tostring(s.achetees) },
        { "Dépenses", argent(s.depense) },
        { "Bilan", (gagne < s.depense and "-" or "+") .. argent(math.abs(gagne - s.depense)) },
        { "Braquages", tostring(s.braquages) },
        { "Armes volées", tostring(s.volees) },
        { "Voleurs abattus", tostring(s.voleurs) },
        { "Pris sur les corps", argent(s.pris) },
        { "Indics croisés", tostring(s.indics) },
        { "Armes perdues", tostring(s.perdues) },
        { "Temps de jeu", minutes >= 60 and math.floor(minutes / 60) .. " h " .. minutes % 60 .. " min" or minutes .. " min" },
    }
    for i = 1, #t do
        t[i] = { texte = t[i][1], droite = t[i][2], faire = function() end }
    end
    t[#t + 1] = { texte = "Retour", faire = function() menu.page, menu.choix = "accueil", 1 end }
    return t
end

local LIGNES = { achat = lignes_achat, parametres = lignes_parametres, stats = lignes_stats }
local TITRES = { achat = "Fournisseur", parametres = "Paramètres", stats = "Statistiques", stock = "Stock", sac = "Placer le sac", coffre = "Coffre",
    planques = "Planques", achat_planque = "Acheter ici", accueil = "Répertoire" }

function LIGNES.sac()
    local s, t = sauve.sac, {}
    local function refaire()
        sauve.sac.poses = {}
        a_enregistrer()
        if Dos.o ~= nil and Dos.o.h ~= nil then
            Dos.o.etape, Dos.o.t = "lire", 0.5
        else
            Dos.mettre()
        end
    end
    for _, l in ipairs({ { "Gauche / droite", "cote", 3, " cm" }, { "Plus loin", "recul", 3, " cm" }, { "Hauteur", "haut", 3, " cm" },
        { "Tourner", "tourne", 15, "°" }, { "Basculer", "bascule", 15, "°" }, { "Pencher", "penche", 15, "°" } }) do
        local ligne = { texte = l[1], droite = "< " .. s[l[2]] .. l[4] .. " >", regler = function(sens)
            local v = s[l[2]] + sens * l[3]
            if l[4] == "°" then
                v = (v + 180) % 360 - 180
            end
            s[l[2]] = math.max(-180, math.min(180, v))
            refaire()
        end }
        ligne.faire = function() ligne.regler(1) end
        t[#t + 1] = ligne
    end
    t[#t + 1] = { texte = "Remettre à zéro", faire = function()
        s.cote, s.recul, s.haut, s.tourne, s.bascule, s.penche = 0, 0, 0, 0, 0, 0
        refaire()
    end }
    t[#t + 1] = { texte = "Retour", faire = function() menu.page, menu.choix = "parametres", 1 end }
    return t
end

function LIGNES.coffre()
    return {
        { texte = "Au coffre", droite = argent(sauve.coffre), faire = function() end },
        { texte = "Sur toi", droite = argent(math.max(solde(PORTEFEUILLE) or 0, 0)), faire = function() end },
        { texte = "Remplir mes poches", gris = sauve.coffre <= 0, faire = function()
            local n = Coffre.prendre()
            dire_menu(n > 0 and argent(n) .. " pris." or sauve.coffre > 0 and "Tes poches sont pleines." or "Le coffre est vide.")
        end },
        { texte = "Envoyer à la banque", droite = Coffre.envoi ~= nil and "..." or nil, gris = sauve.coffre <= 0, faire = function()
            local fait = Coffre.envoyer()
            dire_menu(fait == "fait" and "Déposé à la banque." or fait and "Envoi en cours..." or Coffre.envoi ~= nil and "Déjà en cours." or "Le coffre est vide.")
        end },
        { texte = "Retour", faire = function() menu.page, menu.choix = "accueil", 1 end },
    }
end

function LIGNES.planques()
    local t = {}
    for _, p in ipairs(sauve.planques) do
        t[#t + 1] = { texte = Planque.nom(p), droite = Planque.total(p) .. "/" .. Outils.planques[p.genre].place, faire = function()
            reperes:set_waypoint(p.x, p.y, p.z)
            fermer_menu()
            dire(nil, Planque.nom(p) .. " : " .. math.floor(distance(p.x, p.y, p.z)) .. " m", "Sur ta carte")
        end }
    end
    t[#t + 1] = { texte = "Acheter ici", gris = Planque.refus() ~= nil, faire = function()
        local non = Planque.refus()
        if non ~= nil then
            dire_menu(non)
        else
            menu.page, menu.choix = "achat_planque", 1
        end
    end }
    t[#t + 1] = { texte = "Retour", faire = function() menu.page, menu.choix = "accueil", 1 end }
    return t
end

function LIGNES.achat_planque()
    local t, fonds = {}, total() or 0
    for _, genre in ipairs(Outils.genres) do
        local g = Outils.planques[genre]
        t[#t + 1] = { texte = g.nom .. " (" .. g.place .. ")", droite = argent(g.prix), gris = fonds < g.prix,
            faire = function() dire_menu(Planque.acheter(genre)) end }
    end
    t[#t + 1] = { texte = "Retour", faire = function() menu.page, menu.choix = "planques", 1 end }
    return t
end

-- Sur place : fleche droite = deposer une arme, gauche = en reprendre une, Entree = toutes
function LIGNES.planque()
    local p, t = Planque.ici, {}
    if p == nil then
        return { { texte = "Fermer", faire = fermer_menu } }
    end
    t[1] = { texte = "Tout déposer", gris = stock_total() == 0, faire = function() dire_menu(Planque.tout(p, 1)) end }
    t[2] = { texte = "Tout reprendre", gris = Planque.total(p) == 0, faire = function() dire_menu(Planque.tout(p, -1)) end }
    for i = 1, #ARMES do
        local id = ARMES[i].id
        local sur_toi, dedans = sauve.stock[id], p.stock[id]
        local function bouger(n)
            local fait, pourquoi = Planque.bouger(p, id, n)
            dire_menu(fait > 0 and fait .. (n > 0 and " en planque." or " sur toi.")
                or pourquoi or (n > 0 and "Tu n'en as pas sur toi." or "Il n'y en a pas ici."))
        end
        t[#t + 1] = { texte = ARMES[i].nom, droite = sur_toi .. " > " .. dedans, gris = sur_toi + dedans == 0, regler = bouger,
            faire = function() bouger(sauve.stock[id] > 0 and sauve.stock[id] or -math.max(1, p.stock[id])) end }
    end
    t[#t + 1] = { texte = "Revendre", droite = argent(Outils.planques[p.genre].prix / 2), gris = Planque.total(p) > 0,
        faire = function() dire_menu(Planque.vendre(p)) end }
    t[#t + 1] = { texte = "Fermer", faire = fermer_menu }
    return t
end

function LIGNES.stock()
    local t = {}
    local function ligne(texte, droite, gris)
        t[#t + 1] = { texte = texte, droite = droite, gris = gris, faire = function() end }
    end
    local function contenu(titre, sac)
        local total = 0
        for _, n in pairs(sac) do
            total = total + n
        end
        ligne(titre, "+" .. total)
        for i = 1, #ARMES do
            local n = sac[ARMES[i].id]
            if n ~= nil then
                ligne("- " .. ARMES[i].nom, "+" .. n)
            end
        end
    end
    for i = 1, #ARMES do
        local n = sauve.stock[ARMES[i].id]
        ligne(ARMES[i].nom, tostring(n), n == 0)
    end
    ligne("Total", stock_total() .. "/" .. capacite())
    if #sauve.planques > 0 then
        ligne("En planque", tostring(Planque.en_tout()))
    end
    if braquage ~= nil and braquage.n > 0 then
        contenu("Dans ton sac", braquage.sac)
    end
    if sauve.dernier ~= nil then
        ligne("Dernier braquage")
        contenu(sauve.dernier.nom, sauve.dernier.sac)
    end
    t[#t + 1] = { texte = "Retour", faire = function() menu.page, menu.choix = "accueil", 1 end }
    return t
end

local function lignes_accueil()
    local t = {}
    if offre ~= nil then
        t[#t + 1] = { texte = "Accepter", droite = argent(offre.prix),
            faire = function() accepter() fermer_menu() end }
        t[#t + 1] = { texte = "Refuser", faire = function() offre = nil attendre() end }
    end
    if livraison ~= nil then
        t[#t + 1] = { texte = "Annuler la livraison", faire = function()
            local e = livraison.etape
            local client_attend = e == "approche" or e == "route" or e == "attente" or e == "echange" or e == "chargement"
            finir_livraison(nil, "Livraison annulée.", client_attend and ajouter_points(-1) or nil)
            fermer_menu()
        end }
    end
    local cherche = Flic.etoiles()
    if cherche > 0 and Flic.paye == nil then
        local prix = Flic.prix(cherche)
        t[#t + 1] = { texte = "Flic corrompu", droite = prix ~= nil and argent(prix) or "refuse", gris = prix == nil, faire = function()
            local non = Flic.payer()
            if non ~= nil then
                dire_menu(non)
            else
                fermer_menu()
                dire("Agent Doyle", "Bien reçu. Je passe un coup de fil.")
            end
        end }
    end
    if braquage == nil and livraison == nil then
        local i, d = magasin_proche(false)
        if d < 28 then
            local attente = Outils.repos(i)
            t[#t + 1] = { texte = "Braquer le magasin", gris = attente > 0,
                droite = attente > 0 and math.ceil(attente / 60) .. " min" or nil,
                faire = function()
                    if Outils.repos(i) > 0 then
                        dire_menu("Ce magasin vient d'être braqué.")
                    else
                        fermer_menu()
                        braquer(i)
                    end
                end }
        else
            t[#t + 1] = { texte = "Trouver un Ammu-Nation", faire = function()
                local j, dj = magasin_proche(true)
                fermer_menu()
                if j == nil then
                    dire(nil, "Tous les magasins ont été braqués. Attends un peu.")
                    return
                end
                local m = MAGASINS[j]
                reperes:set_waypoint(m[1], m[2], m[3])
                dire(nil, m.nom .. (m.grand and " (grand magasin)" or ""), math.floor(dj) .. " m, sur ta carte")
            end }
        end
    end
    if caisse ~= nil and caisse.etape == "portee" then
        t[#t + 1] = { texte = "Abandonner la caisse", faire = function()
            perdre_caisse()
            dire(nil, "Caisse abandonnée. Les armes sont perdues.")
            fermer_menu()
        end }
    end
    if contact == nil then
        t[#t + 1] = { texte = "Appeler le fournisseur", faire = function() appeler_fournisseur() fermer_menu() end }
    else
        t[#t + 1] = { texte = "Renvoyer le fournisseur", faire = function() renvoyer("Ok, je repars.") fermer_menu() end }
    end
    t[#t + 1] = { texte = "Commandes", droite = sauve.ouvert and "ouvertes" or "fermées", faire = function()
        sauve.ouvert = not sauve.ouvert
        if sauve.ouvert then
            prochaine = temps + 10
        else
            offre = nil
        end
        a_enregistrer()
    end }
    t[#t + 1] = { texte = "Stock", droite = tostring(stock_total()), faire = function() menu.page, menu.choix = "stock", 1 end }
    t[#t + 1] = { texte = "Planques", droite = #sauve.planques > 0 and tostring(Planque.en_tout()) or nil,
        faire = function() menu.page, menu.choix = "planques", 1 end }
    if sauve.coffre > 0 then
        t[#t + 1] = { texte = "Coffre", droite = argent(sauve.coffre), faire = function() menu.page, menu.choix = "coffre", 1 end }
    end
    t[#t + 1] = { texte = "Statistiques", faire = function() menu.page, menu.choix = "stats", 1 end }
    t[#t + 1] = { texte = "Paramètres", faire = function() menu.page, menu.choix = "parametres", 1 end }
    t[#t + 1] = { texte = "Fermer", faire = fermer_menu }
    return t
end
LIGNES.accueil = lignes_accueil

local function pas_menu()
    Manette.lire()
    local m = REGLAGES.manette_menu
    -- tant que le bouton tenu des combinaisons est enfonce, la croix ne sert pas a naviguer
    local combine = Manette.tenu[m[1]] == true or Manette.tenu[REGLAGES.manette_agir[1]] == true
    local sortir = touche(REGLAGES.touche_menu) or Manette.combo(m)
    if sortir and not menu.ouvert and not Outils.a_telephone() then
        Outils.sans_telephone()
        son("bip")
    elseif sortir then
        menu.ouvert = not menu.ouvert
        menu.page, menu.choix, menu.msg = "accueil", 1, ""
        note = nil          -- le telephone montre deja le SMS du client
        son(menu.ouvert and "ok" or "bip")
    end
    local haut, bas, ok, retour, echap = touche("UP"), touche("DOWN"), touche("ENTER"), touche("BACKSPACE"), touche("ESC")
    local gauche, droite = touche("LEFT"), touche("RIGHT")
    if menu.ouvert and not combine then
        local f = Manette.frais
        haut, bas, gauche, droite = haut or f.DPAD_UP, bas or f.DPAD_DOWN, gauche or f.DPAD_LEFT, droite or f.DPAD_RIGHT
        ok, retour = ok or f.A, retour or f.B
    end
    retour = retour or echap
    if menu.ouvert or note ~= nil then
        for i = 1, #PAUSE do
            appel("PAD::DISABLE_CONTROL_ACTION", "i32,u32,b->", 0, PAUSE[i], false)
        end
    end
    if menu.ouvert then
        local appui = haut and "haut" or bas and "bas" or ok and "ok" or retour and "retour" or nil
        if menu.page == "achat" and (gauche or droite) then
            menu.qte = (menu.qte - 1 + (droite and 1 or -1)) % #QUANTITES + 1
            appui = droite and "droite" or "gauche"
        elseif (menu.page == "parametres" or menu.page == "sac" or menu.page == "planque") and (gauche or droite) then
            local l = menu.lignes[menu.choix]
            if l ~= nil and l.regler ~= nil then
                l.regler(droite and 1 or -1)
            end
            appui = droite and "droite" or "gauche"
        end
        if appui ~= nil then
            menu.appui, menu.appui_fin = appui, temps + 0.18
            son(ok and "ok" or "bip")
        end
        if temps >= menu.heure_a then
            menu.heure_a = temps + 1
            local h, m = appel("CLOCK::GET_CLOCK_HOURS", "->i32"), appel("CLOCK::GET_CLOCK_MINUTES", "->i32")
            if type(h) == "number" and type(m) == "number" then
                menu.heure = string.format("%02d:%02d", h, m)
            end
        end
    end
    if retour then
        note = nil          -- un seul appui ferme le SMS, et le menu s'il est ouvert
    end
    if not menu.ouvert then
        return
    end
    for i = 1, #BLOQUER do
        appel("PAD::DISABLE_CONTROL_ACTION", "i32,u32,b->", 0, BLOQUER[i], false)
    end
    if Manette.vu then
        for i = 1, #BLOQUER_MANETTE do
            appel("PAD::DISABLE_CONTROL_ACTION", "i32,u32,b->", 0, BLOQUER_MANETTE[i], false)
        end
    end
    if menu.msg ~= "" and temps > menu.msg_fin then
        menu.msg = ""
    end
    menu.lignes = LIGNES[menu.page]()
    local n = #menu.lignes
    if haut then
        menu.choix = (menu.choix - 2) % n + 1
    elseif bas then
        menu.choix = menu.choix % n + 1
    end
    menu.choix = math.min(menu.choix, n)
    if retour then
        if menu.page == "parametres" or menu.page == "stats" or menu.page == "stock" or menu.page == "sac" or menu.page == "coffre"
            or menu.page == "planques" or menu.page == "achat_planque" then
            menu.page, menu.choix = "accueil", 1
        else
            fermer_menu()
        end
    elseif ok then
        menu.lignes[menu.choix].faire()
        if menu.ouvert then
            menu.lignes = LIGNES[menu.page]()
            menu.choix = math.min(menu.choix, #menu.lignes)
        end
    end
end

-- ---- Dessin ---------------------------------------------------------------------------------
local BLANC = { 240, 242, 246, 1 }
local FOND = { 14, 16, 22, 0.92 }
-- Les couleurs du telephone suivent ses parametres : encre, encre pale, ecran, coque
local ENCRE, PALE, LCD, COQUE = nil, nil, nil, nil

local function prendre_couleurs()
    local f = Tel.fonds[sauve.tel.fond]
    ENCRE, PALE = { f.encre[1], f.encre[2], f.encre[3], 1 }, { f.encre[1], f.encre[2], f.encre[3], 0.5 }
    LCD, COQUE = f.clair, Tel.coques[sauve.tel.coque].teinte
end

-- L'image fait 330 x 640 ; son ecran commence a 36, 84 et fait 258 x 262.
local TL, TH, EX, EY, EL, EH = 330, 640, 36, 84, 258, 262
local APPUIS = { haut = { 165, 386 }, bas = { 165, 438 }, ok = { 165, 412 }, retour = { 258, 431 },
    gauche = { 138, 412 }, droite = { 192, 412 } }

local function dessiner_ecran(x, y)
    local droite = x + EL - 12
    -- reseau, heure, batterie
    for i = 1, 4 do
        D.rect(x + 8 + i * 6, y + 20 - i * 3, 4, i * 3, ENCRE)
    end
    D.text(menu.heure, x + EL / 2, y + 4, { size = 17, color = ENCRE, align = "center" })
    D.frame(droite - 24, y + 8, 22, 12, 2, ENCRE)
    D.rect(droite - 2, y + 11, 2, 6, ENCRE)
    D.rect(droite - 20, y + 11, 11, 6, ENCRE)
    D.rect(x + 10, y + 26, EL - 20, 2, ENCRE)

    -- le SMS du client, ou le titre
    local haut = 60
    if offre ~= nil and menu.page == "accueil" then
        D.text(offre.nom, x + 12, y + 31, { size = 21, color = ENCRE, bold = true })
        local _, h = D.text(offre.texte, x + 12, y + 54, { size = 18, color = ENCRE, wrap = EL - 24 })
        haut = 54 + h + 6
    else
        D.text(TITRES[menu.page] or Planque.ici ~= nil and Planque.nom(Planque.ici) or "Planque", x + 12, y + 31, { size = 21, color = ENCRE, bold = true })
        if menu.page == "achat" then
            local q = QUANTITES[menu.qte]
            D.text("< " .. (q == 0 and "Max" or "x " .. q) .. " >", droite, y + 33, { size = 19, color = ENCRE, align = "right" })
        elseif menu.page == "planque" then
            D.text("toi > ici", droite - 6, y + 34, { size = 18, color = ENCRE, align = "right" })
        end
    end

    -- les lignes, en suivant le choix
    local n = #menu.lignes
    local places = math.max(1, math.floor((232 - haut) / 28))
    if menu.choix < menu.premiere then
        menu.premiere = menu.choix
    elseif menu.choix >= menu.premiere + places then
        menu.premiere = menu.choix - places + 1
    end
    menu.premiere = math.max(1, math.min(menu.premiere, n - places + 1))
    for k = 0, math.min(places, n) - 1 do
        local i = menu.premiere + k
        local ligne, yy = menu.lignes[i], y + haut + k * 28
        local couleur = ligne.gris and PALE or ENCRE
        if i == menu.choix then
            D.rect(x + 6, yy, EL - 18, 27, ENCRE)
            couleur = LCD
        end
        local pris = 0
        if ligne.droite ~= nil then
            pris = D.measure(ligne.droite, 18) + 8
            D.text(ligne.droite, droite - 6, yy + 3, { size = 18, color = couleur, align = "right" })
        end
        D.text(ligne.texte, x + 12, yy + 3, { size = 18, color = couleur, max_width = EL - 36 - pris })
    end
    if n > places then
        local rail = places * 28 - 2
        D.rect(x + EL - 9, y + haut, 2, rail, PALE)
        D.rect(x + EL - 10, y + haut + rail * (menu.premiere - 1) / n, 4, rail * places / n, ENCRE)
    end

    -- le bas : un message, sinon ton niveau et ton stock
    D.rect(x + 10, y + 235, EL - 20, 2, ENCRE)
    if menu.msg ~= "" then
        D.text(menu.msg, x + 12, y + 239, { size = 16, color = ENCRE, max_width = EL - 24 })
    elseif menu.page == "achat" then
        local reste, heures = reserve()
        D.text("En vente " .. reste .. "/" .. NIVEAUX[niveau()].fourn .. (heures > 0 and "  (" .. heures .. " h)" or ""),
            x + 12, y + 239, { size = 16, color = ENCRE })
        D.text(stock_total() .. "/" .. capacite(), droite, y + 239, { size = 16, color = ENCRE, align = "right" })
    elseif menu.page == "planque" and Planque.ici ~= nil then
        D.text("Toi " .. stock_total() .. "/" .. capacite(), x + 12, y + 239, { size = 16, color = ENCRE })
        D.text("Ici " .. Planque.total(Planque.ici) .. "/" .. Outils.planques[Planque.ici.genre].place, droite, y + 239,
            { size = 16, color = ENCRE, align = "right" })
    else
        local niv = niveau()
        local gauche = NIVEAUX[niv].nom .. " " .. sauve.points .. "/" .. (NIVEAUX[niv + 1] and NIVEAUX[niv + 1].points or REGLAGES.points_max)
        local stock = stock_total() .. "/" .. capacite()
        if D.measure(gauche .. "Stock " .. stock, 16) < EL - 40 then
            stock = "Stock " .. stock
        end
        local taille = 16
        while taille > 11 and D.measure(gauche, taille) + D.measure(stock, taille) > EL - 36 do
            taille = taille - 1
        end
        D.text(gauche, x + 12, y + 239 + (16 - taille) / 2, { size = taille, color = ENCRE })
        D.text(stock, droite, y + 239 + (16 - taille) / 2, { size = taille, color = ENCRE, align = "right" })
    end
end

-- Le telephone jetable : il monte du bas de l'ecran, a droite
local function dessiner_menu()
    local e = 1 - (1 - menu.pos) ^ 3
    local x, y = D.width() - TL - 60, 1080 - TH - 28 + (1 - e) * (TH + 60)
    local coque, fond = Tel.coques[sauve.tel.coque].image, Tel.fonds[sauve.tel.fond].image
    local image = D.picture("vente_armes/" .. coque .. ".png", "vente_armes_" .. coque)
    if image ~= nil then
        D.image(image, x, y, TL, TH)
    else
        D.round_rect(x, y, TL, TH, 46, COQUE)
        D.rect(x + EX, y + EY, EL, EH, LCD)
    end
    if fond ~= nil then
        local papier = D.picture("vente_armes/" .. fond .. ".png", "vente_armes_" .. fond)
        if papier ~= nil then
            D.image(papier, x + EX, y + EY, EL, EH)
        else
            D.rect(x + EX, y + EY, EL, EH, LCD)
        end
    end
    dessiner_ecran(x + EX, y + EY)
    if e < 1 then
        D.rect(x + EX, y + EY, EL, EH, { 12, 18, 8, 0.8 * (1 - e) })     -- l'ecran s'allume
    end
    if menu.appui ~= nil and temps < menu.appui_fin then
        local a = APPUIS[menu.appui]
        D.shape("soft", x + a[1] - 30, y + a[2] - 30, 60, 60, { 235, 245, 220, 0.45 })
    end
end

-- Un rappel discret en haut de l'ecran, tant qu'il y a quelque chose a faire
local function dessiner_rappel()
    local o, texte, b, haut = livraison, nil, braquage, REGLAGES.aide_hauteur
    if caisse ~= nil and caisse.etape ~= "fermer" then
        texte = caisse.etape ~= "portee" and "On te prépare la caisse"
            or caisse.veh ~= nil and "Caisse : passe derrière le véhicule" or "Caisse : trouve le coffre d'un véhicule"
    elseif b ~= nil and b.etape == "fuite" then
        texte = "Sème la police : " .. b.n .. " armes"
    elseif b ~= nil then
        local sac = b.n .. "/" .. b.prevu
        texte = b.n >= b.prevu and "Sac plein, file !" or b.fouille ~= nil and "Tu remplis le sac : " .. sac
            or b.lieu ~= nil and Manette.nom("agir") .. " : vider   Sac : " .. sac or "Cherche une vitrine ou un rayon   Sac : " .. sac
        local peur = b.vendeur ~= nil and b.alerte == 0 and REGLAGES.braquage_peur - (temps - b.vise) or 9
        local reste = b.alerte == 0 and (b.vendeur ~= nil and REGLAGES.braquage_alarme_vise or REGLAGES.braquage_alarme) - (temps - b.debut)
            or b.alerte == 1 and REGLAGES.braquage_renforts - (temps - b.alarme_a) or 0
        if b.bouton ~= nil then
            texte = "Le vendeur va appuyer sur l'alarme : vise-le !"
        elseif peur <= 4 then
            texte = texte .. "   Vise le vendeur : " .. math.max(1, math.ceil(peur)) .. " s"
        elseif reste > 0 then
            texte = texte .. (b.alerte == 0 and "   Police : " or "   Renforts : ") .. math.ceil(reste) .. " s"
        end
    elseif o ~= nil then
        local d = math.floor(distance(o.x, o.y, o.z))
        if o.etape == "combat" then
            texte = o.gang and "Abats leur chef" or "Abats le voleur"
        elseif o.etape == "echange" then
            texte = "Vente en cours"
        elseif o.etape == "chargement" then
            texte = "Chargement : " .. math.floor(o.charge) .. "/" .. o.qte .. (o.pause and "   En pause, reviens" or "")
        elseif o.etape == "butin" then
            texte = "Fouille le corps"
        else
            texte = (o.gang and o.nom .. ", " or "") .. o.quoi .. " : " .. d .. " m"
        end
    elseif contact ~= nil then
        texte = "Fournisseur : " .. math.floor(distance(contact.x, contact.y, contact.z)) .. " m"
    elseif offre ~= nil and not menu.ouvert then
        texte = "Commande de " .. offre.nom .. "   " .. Manette.nom("menu") .. " : répondre"
    elseif Planque.ici ~= nil and not menu.ouvert then
        texte = Manette.nom("agir") .. " : ouvrir la planque"
    elseif Outils.boutique.ici and not menu.ouvert then
        texte = Manette.nom("agir") .. " : acheter un téléphone jetable   " .. argent(REGLAGES.prix_telephone)
    end
    if texte ~= nil then
        local l = D.measure(texte, 20) + 28
        D.round_rect((D.width() - l) / 2, haut, l, 32, 10, FOND)
        D.text(texte, D.width() / 2, haut + 5, { size = 20, color = BLANC, align = "center" })
    end
    if Vol.gain ~= nil and b ~= nil and temps < Vol.gain_fin then
        local l = D.measure(Vol.gain, 20) + 28
        D.round_rect((D.width() - l) / 2, haut + 38, l, 32, 10, FOND)
        D.text(Vol.gain, D.width() / 2, haut + 43, { size = 20, color = { 255, 206, 92, 1 }, align = "center" })
    end
end

-- Le SMS : en bas a gauche, au-dessus de la mini-carte
local function dessiner_note()
    local n = note
    if n == nil then
        return
    end
    if temps >= n.fin then
        note = nil
        return
    end
    local fondu = math.max(0, math.min(1, (temps - n.debut) / 0.2, (n.fin - temps) / 0.3))
    local l, marge = 370, 16
    local _, h_texte = D.text(n.texte, 0, 0, { size = 21, wrap = l - marge * 2, measure = true })
    local h = 12 + (n.qui and 24 or 0) + h_texte + (n.detail and 24 or 0) + 12
    local x, y = 36 - 24 * (1 - fondu), 780 - h
    D.set_alpha(fondu)
    D.round_rect(x - 6, y - 6, l + 12, h + 12, 12, COQUE)
    D.rect(x, y, l, h, LCD)
    local yy = y + 12
    if n.qui then
        D.text(n.qui, x + marge, yy, { size = 19, color = ENCRE, bold = true })
        yy = yy + 24
    end
    D.text(n.texte, x + marge, yy, { size = 21, color = ENCRE, wrap = l - marge * 2 })
    if n.detail then
        D.text(n.detail, x + marge, yy + h_texte + 3, { size = 18, color = ENCRE })
    end
    D.set_alpha(1)
end

-- ---- Garde-fou --------------------------------------------------------------------------------
-- Si le jeu tombe sous 4 images par seconde pendant plusieurs secondes pres d'un rendez-vous, quelqu'un est
-- surement apparu dans un mur : on enleve les personnages et la camionnette, et on annule sans rien perdre.
local lent = 0
local function surveiller(reel)
    lent = reel > 0.25 and lent + math.min(reel, 0.6) or math.max(0, lent - reel * 3)
    local o = contact or livraison
    if lent < 4 or o == nil or (o.ped == nil and (o.van == nil or o.van.h == nil)) then
        return
    end
    lent = 0
    journal(string.format("garde-fou : le jeu rame, j'enlève %s (%s, %.1f %.1f %.1f, à %.0f m)", o.nom, o.etape, o.x, o.y, o.z,
        distance(o.x, o.y, o.z)))
    for _, h in ipairs(o.membres or {}) do
        equipe:delete(h)
    end
    if o.ped ~= nil then
        equipe:delete(o.ped)
    end
    if o.van ~= nil and o.van.h ~= nil and existe(o.van.h) then
        local b = buffer.create(16)
        buffer.writestring(b, 0, o.van.h)
        appel("ENTITY::DELETE_ENTITY", "buf->", b)
        o.van.h = nil
    end
    o.ped, o.membres = nil, nil
    if o == contact then
        renvoyer("Mauvais endroit. Rappelle-moi, on change de place.")
    else
        finir_livraison(o.nom, "Mauvais endroit, on annule. Rien de perdu.")
    end
end

-- ---- Boucle ---------------------------------------------------------------------------------
charger()
local erreurs = 0
local horloge_a = 60

local function tour(dt, reel)
    temps = temps + dt
    sauve.horloge = sauve.horloge + dt
    if temps >= horloge_a then
        horloge_a = temps + 60
        if next(sauve.braques) ~= nil then
            a_enregistrer()
        end
    end
    moi = appel("PLAYER::PLAYER_PED_ID", "->h")
    if not vise.native.handle_valid(moi) then
        return
    end
    local ok, x, y, z = WorldNav.player_coords()
    if not ok then
        return
    end
    px, py, pz = x, y, z
    a_pied = appel("PED::IS_PED_IN_ANY_VEHICLE", "h,b->b", moi, false) ~= true

    if not a_pied then
        local v = appel("PED::GET_VEHICLE_PED_IS_USING", "h,b->h", moi, false)
        if vise.native.handle_valid(v) then
            vehicule_joueur = v
        end
    end

    if temps >= (Lang.regard or 0) then
        Lang.regard = temps + 5
        Lang.choisir()
    end
    surveiller(reel)
    equipe:tick(dt)
    reperes:tick()
    pas_menu()
    local appuie = (touche(REGLAGES.touche_agir) or Manette.combo(REGLAGES.manette_agir)) and not menu.ouvert
    pas_recherche()
    pas_malheur()
    pas_echange()
    pas_braquage(appuie)
    pas_sac()
    Coffre.pas()
    Voix.pas()
    Dos.pas(dt)
    pas_caisse(appuie, dt)
    pas_livraison(appuie, dt)
    pas_fournisseur(appuie, dt)
    Planque.pas(appuie)
    Outils.pas_boutique(appuie)
    Flic.pas()
    if Outils.boutique.saisi_a ~= nil and temps >= Outils.boutique.saisi_a and (note == nil or temps > note.debut + 4) then
        Outils.boutique.saisi_a = nil
        dire(nil, "La police a saisi ton téléphone jetable.", "Rachètes-en un dans une boutique d'électronique")
    end

    if succes and (note == nil or temps > note.debut + 4) then
        succes = false
        dire("Leonida Prestige", "Succès débloqué : le téléphone en or ! Bienvenue parmi les grands.", Manette.nom("menu") .. " : Paramètres, Couleur")
    end
    if offre ~= nil and temps > offre.fin then
        local nom = offre.nom
        offre = nil
        attendre()
        dire(nom, "Laisse tomber, j'ai trouvé ailleurs.")
    end
    if sauve.ouvert and Outils.a_telephone() and offre == nil and livraison == nil and recherche == nil and contact == nil and braquage == nil
        and not (menu.ouvert and menu.page == "planque") and temps >= prochaine and mort_depuis == nil
        and (appel("PLAYER::GET_PLAYER_WANTED_LEVEL", "h->i32", moi) or 0) == 0 then
        nouvelle_offre()
    end
    if a_sauver and temps >= sauver_a then
        a_sauver = false
        local bien, pourquoi = pcall(vise.storage.set, "etat", sauve)
        if not bien then
            journal("sauvegarde impossible : " .. tostring(pourquoi))
        end
    end

    menu.pos = math.max(0, math.min(1, menu.pos + (menu.ouvert and dt or -dt) / 0.25))
    if menu.pos > 0 or livraison ~= nil or contact ~= nil or braquage ~= nil or offre ~= nil or note ~= nil or caisse ~= nil
        or Planque.ici ~= nil or Outils.boutique.ici then
        D.begin_frame(dt)
        prendre_couleurs()
        dessiner_rappel()
        dessiner_note()
        if menu.pos > 0 then
            dessiner_menu()
        end
        D.end_frame()
    elseif D.backend() == "overlay" then
        D.begin_frame(dt)       -- vide ce qui etait affiche
        D.end_frame()
    end
end

vise.on_tick(function(dt)
    if erreurs >= 20 or not vise.native.available() then
        return
    end
    if (dt or 0) > 0.12 and Mesure.etat ~= nil and Mesure.n < 40 then
        Mesure.n = Mesure.n + 1
        journal(string.format("mesure : image de %.0f ms, dont %.0f pour le mod (%s)", dt * 1000, Mesure.cout, Mesure.etat))
    end
    local debut = Mesure.ms()
    local ok, pourquoi = pcall(tour, math.min(math.max(dt or 0, 0), 0.25), dt or 0)
    Mesure.cout = Mesure.ms() - debut
    local o = contact or livraison
    Mesure.etat = o ~= nil and o.x ~= nil and px ~= nil and string.format("%s, %s, camionnette %s, personnage %s, à %.0f m", o.nom, o.etape,
        o.van and o.van.etape or "-", o.ped and "là" or o.demande and "demandé" or "-", distance(o.x, o.y, o.z))
        or braquage ~= nil and "braquage" or nil
    if not ok then
        erreurs = erreurs + 1
        journal("erreur " .. erreurs .. " : " .. tostring(pourquoi))
        if erreurs == 20 then
            journal("trop d'erreurs, le mod s'arrête jusqu'au prochain chargement")
        end
    end
end)

-- Rechargement du script : la camionnette est rendue au jeu
if type(vise.on_unload) == "function" then
    pcall(vise.on_unload, function(raison)
        if raison == "shutdown" then
            return
        end
        if contact ~= nil then
            ranger_camionnette(contact.van)
        end
        if livraison ~= nil then
            ranger_camionnette(livraison.van)
        end
        if caisse ~= nil then
            lacher_objet(caisse)
        end
        if braquage ~= nil then
            Vol.liberer(braquage)
        end
        Dos.enlever()
    end)
end

prochaine = 20
journal("prêt, menu sur " .. REGLAGES.touche_menu)
