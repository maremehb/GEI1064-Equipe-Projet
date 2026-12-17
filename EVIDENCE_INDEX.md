# EVIDENCE_INDEX

Chaque resultat important du rapport, avec son CSV et sa preuve brute.

| Resultat | Rapport | CSV | Preuve brute / script |
| --- | --- | --- | --- |
| Equivalence A0 vs MATLAB (Emax = 0) | partie 3.3 | 01_CSV/A0_FIR_signals.csv | 02_MATLAB_VALIDATION/A0_check.m ; compute_project_metrics.m |
| Timing et ressources A0 | partie 3.5 | 01_CSV/timing_comparison.csv ; resource_comparison.csv | 03_TIMING_RESOURCES/A0_timing_summary.rpt ; A0_utilization.rpt |
| Validation A1 (Emax 1.70e-7, MSE_ss 0.0226) | partie 4.3 | 01_CSV/A1_LMS_signals.csv ; A1_LMS_weights.csv | 02_MATLAB_VALIDATION/A1_LMS_reference.m ; A1_check.m |
| Chemin critique A1 (14.081 ns, WNS -4.089 ns) | partie 4.5 | 01_CSV/timing_comparison.csv | 03_TIMING_RESOURCES/A1_timing_summary.rpt |
| Choix LA = 3 | partie 5.3 | 05_TEAM_BCAPG/team_design_candidates.csv | 02_MATLAB_VALIDATION/A2_RLA_reference.m |
| Validation A2 (Emax 1.62e-7, MSE_ss 0.0233) | partie 5.5 | 01_CSV/A2_RLA_D1_5_D2_3_signals.csv ; _weights.csv | 02_MATLAB_VALIDATION/A2_check.m |
| Timing et ressources A2 | partie 5.7 | 01_CSV/timing_comparison.csv ; resource_comparison.csv | 03_TIMING_RESOURCES/A2_timing_summary.rpt ; A2_utilization.rpt |
| Equivalence A2 vs A3 (0 ecart) | partie 6.4 | 01_CSV/A3_RLA_Retimed_signals.csv ; _weights.csv | 02_MATLAB_VALIDATION/A3_check.m ; compute_project_metrics.m |
| Chemin critique A3 (3.333 ns, D2 vers FIR Mult1) | partie 6.5 | 01_CSV/timing_comparison.csv | 03_TIMING_RESOURCES/A3_timing_summary.rpt |
| Gains G_CP et Gf | partie 6.5 | 01_CSV/timing_comparison.csv | compute_project_metrics.m |
| Tableau A0 a A3 | partie 7 | 01_CSV/A0_A3_comparison.csv ; architecture_summary.csv | 03_TIMING_RESOURCES |
| Comparaison HLS / VHDL / MC | partie 8 | 01_CSV/cross_flow_comparison.csv | 04_CROSS_FLOW (SOURCE_MAP.md et rapports) |
| Statistiques et covariance | parties 9.1 et 9.2 | 01_CSV/chapter11_statistics.csv ; chapter11_covariance.csv | 02_MATLAB_VALIDATION/chapter11_analysis.m |
| Nombre de bits entiers | partie 9.3 | 01_CSV/chapter11_wordlength_decision.csv ; chapter11_signal_ranges.csv | chapter11_analysis.m |
| Precision P0 a P2 (SNRq, depassement) | partie 9.5 | 01_CSV/chapter11_precision.csv ; chapter11_signal_formats.csv | chapter11_precision.m |
| Synthese P0 a P2 | partie 9.8 | 01_CSV/timing_comparison.csv ; resource_comparison.csv | 03_TIMING_RESOURCES/Chapter11_* ; chapter11_config.m ; check_P.m |
| Decision finale A3_FINAL et P_FINAL | partie 10 | 01_CSV/final_decision.csv | 00_MODELS/A3_RLA_Retimed_P0.slx |
| Travail d'equipe | partie 11 | 05_TEAM_BCAPG/*.csv | 05_TEAM_BCAPG/candidates ; shared_understanding_*.md |
| Statut, limitations, defauts | partie 13 | 06_PROFESSIONAL_BCAPG/engineering_limitations.csv ; DEFECT_REGISTER.csv | |
| Provenance et versions | partie 14 | 06_PROFESSIONAL_BCAPG/results_provenance.csv ; design_manifest.csv | PROVENANCE.md ; EXTERNAL_TOOL_USE.md |
| NRE R1 / R2, break-even | partie 15 | 07_ECONOMICS_RESEARCH/NRE_R1.csv ; NRE_R2.csv ; economic_analysis.csv | NRE_Workbook.xlsx |
| Recherche autonome | partie 16 et annexe A | 07_ECONOMICS_RESEARCH/autonomous_research_log.csv ; source_assessment.csv ; research_to_decision.csv | research_*.pdf |
