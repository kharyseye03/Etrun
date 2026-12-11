# Veille design — apps fitness / salle de sport, fin 2026

But : savoir quelle direction donner aux écrans d'Etrun après l'onboarding. Sources : articles de tendances, galeries d'écrans (Screens Design, Dribbble) et apps réelles. La plupart des articles « tendances » viennent d'agences ou de vendeurs d'outils : ils indiquent une direction, pas des chiffres fiables.

## 1. Les grandes tendances visuelles

1. **Sombre par défaut, photo plein cadre.** Les apps « premium » (LADDER, Gymshark Training, Future) posent l'athlète en grand, sous un voile sombre, jusque sur l'écran d'abonnement. Le clair reste pour les écrans de données (Nike Run Club : blanc + texte noir très gras).
   → [LADDER sur Screens Design](https://screensdesign.com/apps/ladder-strength-training-plans/?vs=133063) · [critique de Gymshark Training (Tom's Guide)](https://www.tomsguide.com/wellness/fitness/gymshark-training-app-review-effective-workouts-for-free)
2. **La typo devient l'image.** Titres énormes et serrés, un mot mis en avant, gros boutons, beaucoup de vide. Nike a construit tout un système autour de la typo expressive.
   → [Muzli, tendances UI 2025](https://muz.li/blog/ui-design-trends-in-2025/) · [Line25, 2026 : « le type est le contenu »](https://line25.com/articles/web-design-trends-2026/) · [Collins × Nike Run Club](https://wearecollins.com/case-studies/nike-run-club)
3. **Un seul accent fluo sur fond sombre.** Le schéma « fond noir/navy + un néon (vert, bleu, orange) » domine les shots Dribbble. L'accent marque l'action ou le chiffre, jamais le décor.
   → [Workout App (Dribbble)](https://www.dribbble.com/shots/18317303-Workout-App) · [Fitness App UI (Dribbble)](https://dribbble.com/shots/25239828-Fitness-App-UI-Design-for-Personalized-Workout)
4. **Grille « bento » au lieu de la liste.** Des tuiles de tailles différentes (une grande, deux petites) remplacent la pile de cartes identiques. À limiter à 2 colonnes sur mobile : au-delà, ça se lit mal.
   → [ABP, tendances 2026](https://abp.io/community/articles/ui-ux-trends-that-will-shape-2026-bx4c2kow) · [Netguru, à adopter / tester / éviter](https://www.netguru.com/blog/top-web-design-trends)
5. **Le chiffre en héros.** Une donnée par tuile (séances, jours restants, places libres) en 40-60 pt, avec une légende minuscule. Fitbod va plus loin avec une carte du corps qui montre les muscles reposés ou fatigués.
   → [Fitbod sur Screens Design](https://screensdesign.com/showcase/fitbod-gym-fitness-planner)
6. **Lisible en salle : gros, une main, sans bordure.** On utilise l'app debout, dans une salle sombre, entre deux séries : grandes zones tactiles et infos lisibles d'un coup d'œil. Les filets gris disparaissent au profit d'aplats et de photos.
   → [Muzli, mobile 2026](https://muz.li/blog/whats-changing-in-mobile-app-design-ui-patterns-that-matter-in-2026/) · [Fuselab, « minimalisme exagéré »](https://fuselabcreative.com/mobile-app-design-trends-for-2025)
7. **Moins d'onglets, un bouton central.** Strava est passé en 2025 à 5 onglets (Home, Maps, Record, Groups, You), avec l'action principale au centre et les stats perso dans « You ».
   → [BikeRadar sur la nouvelle navigation Strava](https://www.bikeradar.com/news/strava-beta-test-layout/) · [the5krunner](https://the5krunner.com/2025/07/16/strava-app-redesign/)

## 2. Quatre écrans clés chez les meilleures apps

| Écran | Ce qu'elles font |
|---|---|
| **Accueil** | Un bloc héros en haut, photo ou fond sombre, avec **la** prochaine action (« Ta séance de 18 h », « Reprends ton programme »). En dessous, 2-4 tuiles chiffrées, puis un carrousel horizontal de cours en photo. Strava a sorti les stats perso de l'accueil pour les mettre dans un onglet « You ». |
| **Planning de cours** | Bandeau de jours qui défile horizontalement (jour en cours en accent), puis cartes de cours **avec photo ou couleur de discipline**, heure en gros, coach, places restantes en jauge. On réserve d'un geste, sans quitter la liste. Penser à afficher le matériel obligatoire avant la réservation ([critique ClassPass, Pratt](https://ixd.prattsi.org/2024/09/design-critique-classpass-pass-or-fail/)). |
| **Carte / QR d'accès** | Une carte plein écran au format carte bancaire, avec nom, photo, formule et date de fin. QR très contrasté (noir sur blanc) et **luminosité forcée au maximum** pour les portiques. Ajout à Apple / Google Wallet. Carte grisée quand l'abonnement est expiré. Plainte fréquente : un QR qui met du temps à s'afficher à l'accueil. → [PassKit](https://passkit.com/gym-membership-platform/) · [Pushwoosh](https://www.pushwoosh.com/blog/digital-gym-membership-card/) |
| **Achat d'abonnement** | Photo sombre en fond, gros titre, 3 bénéfices en une ligne chacun. Formules en cartes empilées, dont une mise en avant (« Populaire », économie affichée). Un seul gros bouton collé en bas. Prix mensuel ramené à la séance ou au jour. → [Paywalls fitness 2025 (PaywallPro)](https://dev.to/paywallpro/best-paywall-examples-in-fitness-apps-2025-2cbj) · [galerie Screens Design](https://screensdesign.com/explore/screens/paywall/) · [Adapty, état des paywalls 2026](https://adapty.io/blog/how-to-design-ios-paywall/) |

## 3. Direction recommandée pour Etrun : « l'onboarding continue »

**Principe :** chaque écran s'ouvre sur un **bloc héros navy ou photo** dans l'esprit de l'onboarding (titre très gros, blanc, un mot en lime). Le contenu passe ensuite sur fond blanc, **sans bordures** : des aplats navy, `navyTint` ou photo. Le lime garde ses usages (CTA principal, état actif, chiffre clé), avec un seul mot lime par écran. Le mode sombre complet attendra, mais le haut de chaque écran devient sombre dès maintenant.

**Règles transverses**
- Supprimer `AppColors.border` sur les cartes de contenu. Utiliser plutôt un aplat `surfaceSunken`/`navyTint`, un rayon de 24 et aucune ombre. Garder le filet seulement sur les champs de saisie.
- Échelle de titres : 34-40 pt, graisse 800, interlignage ~1.0, mêmes réglages que l'onboarding. Les titres de section passent de « petit titre souligné lime » à un titre de 22 pt sans soulignement.
- Chiffres : une tuile, un chiffre de 44-56 pt, une légende de 12 pt.
- Photos : réutiliser `assets/images/gyms` et `onboarding` avec le même voile navy (dégradé du transparent vers navy 85 %).

**`lib/features/home`**
- `home_header.dart` + `welcome_gym_card.dart` → fusionner en un **héros photo** de la salle, d'environ 300 pt de haut, sous le voile navy. Contenu : « Salut Awa, prête pour **18 h** ? », avec le mot ou l'heure en lime, et un CTA lime « Voir mon cours ».
- `membership_card.dart` → carte navy façon carte bancaire : jours restants en très gros chiffre lime et petite barre de progression. Un tap ouvre la feuille d'accès.
- `week_card.dart` + `gym_live_card.dart` → **bento 2 colonnes** : « 3/4 séances » et « 12 personnes en salle », chacun en gros chiffre sur aplat `navyTint`.
- `today_timeline.dart` / `next_class_card.dart` → carrousel horizontal de cartes photo (180×220), heure en gros, discipline en dessous.
- `home_screen.dart` `_SectionTitle` → retirer la bordure lime de 3 px, garder un titre de 22 pt et un lien « Tout voir ».

**`lib/features/plans`**
- `plans_screen.dart` → en haut, photo sombre plein cadre (environ 40 % de l'écran) avec le titre « Choisis ta **formule** » et 3 bénéfices courts. Les cartes de formules se chevauchent légèrement avec la photo.
- `plan_tile.dart` → la sélection navy marche déjà, mais il faut retirer la bordure grise des tuiles non sélectionnées (aplat `surfaceSunken`). Mettre le prix en 32 pt+, ajouter « soit X FCFA / séance » et un badge lime « Populaire » sur une seule formule.
- Bas d'écran (lignes ~100-102) → retirer le filet supérieur. Mettre un CTA lime pleine largeur, puis les logos Wave / Orange Money visibles juste au-dessus.
- `plan_confirmed_screen.dart` → plein écran navy, coche lime animée, titre « Bienvenue chez **[salle]** ».

**`lib/shared/layout/main_shell.dart`**
- La barre flottante navy avec le QR central est déjà dans la tendance : la garder. Ajouter un léger flou (`BackdropFilter`) et passer le navy à environ 92 % d'opacité, pour que les photos se devinent dessous.
- Remplacer l'indicateur actif par une pastille lime derrière l'icône active (icône navy), plutôt qu'un point ou un trait.
- `_QrButton` → la feuille d'accès doit forcer la luminosité au max et afficher le QR en noir sur blanc pur, sur une carte navy. Wallet à prévoir plus tard.

**À ne pas faire :** plusieurs accents, dégradés colorés, glassmorphism partout, grilles à 3 colonnes ou plus, texte lime sur fond blanc.
