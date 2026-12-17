# PROVENANCE

| Element | Origine | Categorie | Fichier |
| --- | --- | --- | --- |
| Enonce du projet | M. Ahmed Ouameur, GEI1064 | fourni par l'enseignant | non remis |
| Script FIR-LMS EQUALIZER (lab A1) | M. Ahmed Ouameur | fourni par l'enseignant, modifie | 02_MATLAB_VALIDATION/generate_dataset.m (bruit corrige, voir DEFECT_REGISTER DF01) |
| Coefficients du canal (A0) | script du lab A1 | fourni par l'enseignant | 01_CSV/A0_FIR_coefficients.csv |
| Derivation du relaxed look-ahead | cours 8; Parhi 1999 ch. 10; Shanbhag et Parhi 1993 | source externe adaptee par l'equipe | rapport partie 5 |
| Methode du cut-set retiming | cours 9; Parhi 1999 ch. 4 | source externe appliquee par l'equipe | rapport partie 6 |
| Methode du chapitre 11 (scaling, bruit d'arrondi) | cours 9; Parhi 1999 ch. 11 | source externe appliquee par l'equipe | 02_MATLAB_VALIDATION/chapter11_*.m |
| Modeles A0 a A3 et P0 a P2 | equipe | developpe par l'equipe | 00_MODELS |
| Scripts de reference, verification, export, metriques | equipe | developpe par l'equipe | 02_MATLAB_VALIDATION |
| Code HLS (lab A3) | equipe | developpe par l'equipe (port ref renomme d_in) | conserve localement, rapports dans 04_CROSS_FLOW |
| Code VHDL (lab B3) | equipe | developpe par l'equipe, sans changement | conserve localement, rapports dans 04_CROSS_FLOW |
| Rapports Vivado et HLS | generes par les outils AMD | genere | 03_TIMING_RESOURCES, 04_CROSS_FLOW |
| Aide d'un assistant d'IA generative | Claude (Anthropic) | outil externe, verifie par l'equipe | 06_PROFESSIONAL_BCAPG/EXTERNAL_TOOL_USE.md |

Le jeu de donnees n'est pas duplique : il est recree par generate_dataset.m.
L'origine de chaque valeur du rapport est dans 06_PROFESSIONAL_BCAPG/results_provenance.csv.
