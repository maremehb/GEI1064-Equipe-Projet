# GEI1064 - Projet de session A2026 - Filtre FIR-LMS a 5 coefficients

Equipe : Mareme, Aoua, Khady, Emma (UQTR, GEI1064 Conception en VLSI)

Depot GitHub public : https://github.com/maremehb/GEI1064-Equipe-Projet

## Resultat principal
A3_FINAL = architecture A3 (relaxed look-ahead D1 = 5, D2 = 3, LA = 3, puis cut-set retiming) avec la precision P0 (16 bits, TRUNC, WRAP).
Post-synthese sur xc7k160tfbg676-3 a 10 ns : WNS +6.465 ns, Fmax 282.9 MHz, 529 LUT, 431 FF, 10 DSP, 0 BRAM, SNRq 60.26 dB.

## Versions des outils
| Outil | Version |
| --- | --- |
| MATLAB / Simulink | R2021a |
| Vitis Model Composer | 2022.2 |
| Vivado | 2022.2 |
| Vitis HLS | 2022.2 (partie 8) |
| GNU Octave | 8.4 (verification de compute_project_metrics.m) |

FPGA : xc7k160tfbg676-3. Contrainte : 10 ns. Ts = 50 ns. Synthese hors contexte (out-of-context).

## Modeles (00_MODELS)
| Architecture | Fichier |
| --- | --- |
| A0 FIR de reference | A0_FIR.slx |
| A1 FIR-LMS conventionnel | A1_LMS.slx |
| A2 relaxed look-ahead D1 = 5, D2 = 3 | A2_RLA_D1_5_D2_3.slx |
| A3 cut-set retiming | A3_RLA_Retimed.slx |
| A3_FINAL (P0) | A3_RLA_Retimed_P0.slx |
| P1 TRUNC, P1 ROUND, P2 | A3_RLA_Retimed_P1.slx, A3_RLA_Retimed_P1_ROUND.slx, A3_RLA_Retimed_P2.slx |
| Modele parametre par script | A3_RLA_Retimed_P.slx + 02_MATLAB_VALIDATION/chapter11_config.m |

Remarque : dans les rapports Vivado, le design interne de A2, A3 et P0 a P2 s'appelle A1_LMS_bd (nom herite de la copie du modele A1). Le contenu correspond bien a chaque modele.

## Organisation du ZIP
| Dossier | Contenu |
| --- | --- |
| 00_MODELS | modeles Model Composer |
| 01_CSV | signaux, poids, timing, ressources, chapitre 11, cross-flow, decision finale |
| 02_MATLAB_VALIDATION | references MATLAB, scripts de verification et d'export, compute_project_metrics.m |
| 03_TIMING_RESOURCES | rapports Vivado A0 a A3 et Chapter11 P0, P1_TRUNC, P1_ROUND, P2 |
| 04_CROSS_FLOW | rapports des labs A et B, reproductions HLS et VHDL, SOURCE_MAP.md |
| 05_TEAM_BCAPG | candidats, verifications croisees, decisions, fiches de comprehension |
| 06_PROFESSIONAL_BCAPG | limitations, registre des defauts, provenance des resultats, manifeste, outils externes |
| 07_ECONOMICS_RESEARCH | classeur NRE, analyse economique, recherche autonome |

## Recalculer les metriques
1. Ouvrir MATLAB R2021a (ou Octave) dans `02_MATLAB_VALIDATION`.
2. Lancer `compute_project_metrics`. Le script lit seulement les CSV de `01_CSV` et ecrit `01_CSV/project_metrics_recomputed.csv` (Emax, MSE, MSE_start, MSE_ss, Ge, ecart A2-A3, Fmax, gains G_CP et Gf, SNRq).

## Refaire les simulations (optionnel)
1. `generate_dataset` : cree dataset.mat (rng 1064, SNR 10 dB, Fix16,14). Ce fichier n'est pas dans le ZIP.
2. Pour chaque architecture : ouvrir le modele, simuler 2000 echantillons, puis `A?_check` et `A?_export`.
3. Chapitre 11 : `chapter11_analysis`, `chapter11_precision`, puis `chapter11_config('P0')` sur A3_RLA_Retimed_P.slx et `check_P`.

## Limitations connues
- Synthese hors contexte seulement : pas de placement-routage, pas de carte, pas de puissance.
- Un seul jeu de donnees (2000 echantillons, SNR 10 dB) et un seul mu (0.25).
- A0_FIR_signals.csv contient 1999 lignes (alignement de la latence de 1 cycle).
- Entrees valides dans [-2, 2[ avec WRAP.
Voir 06_PROFESSIONAL_BCAPG/engineering_limitations.csv.

## Fichiers racine
README.md, EVIDENCE_INDEX.md, EVALUATION_TRACEABILITY.csv, LICENSE (MIT), PROVENANCE.md.
